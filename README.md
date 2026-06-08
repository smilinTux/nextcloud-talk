# nextcloud-talk — Send messages to a Talk chat

Helper script to post a message into a **Nextcloud Talk** chat from the command line (e.g. bots, cron, or scripts).

## Prerequisites

- Nextcloud with **Talk** app enabled
- A Talk room and its **token** (see below)
- Credentials: username + password, or **app password** (recommended)

## Configuration (environment variables)

**Do not put credentials in the script.** Use environment variables:

| Variable   | Required | Description |
|-----------|----------|-------------|
| `NC_URL`  | Yes      | Nextcloud base URL (e.g. `https://cloud.example.com`) |
| `NC_USER` | Yes      | Nextcloud username |
| `NC_PASS` | Yes      | Nextcloud password or **app password** (Settings → Security → App passwords) |
| `NC_TOKEN`| Yes      | Talk room token (see below) |

## Getting the room token

- Open the Talk chat in the browser; the URL often looks like:  
  `https://your-nc.example.com/call/<token>`  
  The `<token>` part is what you set as `NC_TOKEN`.
- Or: open the conversation → conversation settings / info and look for “Token” or the room link.

## Usage

```bash
# One-off (replace with your values)
export NC_URL="https://your-nextcloud.example.com"
export NC_USER="myuser"
export NC_PASS="your-app-password"
export NC_TOKEN="the-talk-room-token"

./nc-send.sh "Hello from the command line"
```

Or inline (avoid in shared logs):

```bash
NC_URL=https://your-nc.example.com NC_USER=bot NC_PASS=xxx NC_TOKEN=roomid ./nc-send.sh "Done"
```

## Install

No install step. Run from the repo or copy `nc-send.sh` somewhere on your PATH and call it with the env vars set (e.g. from a cron job or systemd unit that sources a small env file).

## Security

- Prefer an **app password** over your main Nextcloud password.
- Do not commit `NC_PASS` or any file containing it; use env vars or a secrets manager.
- Restrict who can read the process environment if the script runs under a service account.

## See also

- [docs/NEXTCLOUD.md](../docs/NEXTCLOUD.md) — overview of all Nextcloud integrations in this repo
- [nextcloud-capauth/INSTALL.md](../nextcloud-capauth/INSTALL.md) — passwordless PGP login for Nextcloud
