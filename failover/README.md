# cellular-failover

A NetworkManager dispatcher that makes a cellular connection a **failover-only
backup** for Wi-Fi:

| Wi-Fi state | Cellular |
| --- | --- |
| connected | **down** (kept off — no data used) |
| dropped / unavailable | **up** (failover) |
| reconnected | back **down** |

Handy when cellular data is metered/capped, or when your Wi-Fi is IPv4-only and
the SIM is IPv6-only (a connected cellular link would otherwise silently carry
all your IPv6 traffic).

## Why a dispatcher (and the gotchas)

- It lives in the **main** `dispatcher.d/` dir, not `no-wait.d/` — scripts in
  `no-wait.d` were observed *not* to be invoked for these events.
- The `nmcli` up/down calls are detached with `setsid -f` so the script returns
  instantly. A synchronous dispatcher script that calls `nmcli` (which waits on
  NM, which waits on the script) can **deadlock**; detaching avoids it.
- `flock` serializes near-simultaneous events (`down` + `connectivity-change`).
- It pairs with **`connection.autoconnect=no`** on the cellular profile — without
  that, NM immediately auto-reconnects the connection you just brought down.

## Install

```sh
sudo ./install-failover.sh
sudoedit /etc/cellular-failover.conf        # set CELL_UUID + WIFI_DEV
nmcli connection modify <CELL_UUID> connection.autoconnect no
```

Find your cellular connection UUID:

```sh
nmcli -f NAME,UUID,TYPE connection show | grep gsm
```

## Verify

```sh
journalctl -t cellular-failover -f          # watch events
nmcli radio wifi off                         # simulate a Wi-Fi drop
#   …cellular should come up within a few seconds…
nmcli radio wifi on                          # cellular goes back down
```

Until `CELL_UUID` is set in `/etc/cellular-failover.conf`, the dispatcher is a
harmless no-op.
