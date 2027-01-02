# Setup and operation

This page is for the person who runs the server. Settings go in `.env`. After a change, run `docker compose up -d`.

## Forgotten educator password

In the deployment folder, run:

```sh
docker compose exec app bun /app/recover-educator.js
```

Enter a new username and password. Add `--generate` to get a strong password instead. It is shown once, so save it before you close the terminal.

Setun must be running. All educator sessions are signed out. Student sessions and work are untouched.

Without Docker, run `bun run recover:educator` in the repository, with the same environment as the server.

If `SETUN_EDUCATOR_SEED_USERNAME` and `SETUN_EDUCATOR_SEED_PASSWORD` are set, you can also change either one and run `docker compose up -d`. Restarting with the old pair does not undo a recovery.

## Access slips and QR codes

Create slips on the class's **Pupils** page, for one student or for everyone active. Print them or download the PDF, which is made in your browser.

> [!WARNING]
> Anyone with a copy of a slip can sign in as that student and read their conversations. Hand slips out in person, and don't leave copies or PDFs lying around.

- **Codes are shown once.** Setun can't show them again after you leave the page.
- **A new slip replaces the old one.** The old code stops working and the student is signed out.
- **Lost a slip?** Create a new one right away.

The QR code opens the sign-in page with the code after a `#`, a part of the address that browsers don't send to servers. The page removes it from the browser history.

## Models and provider accounts

Add provider accounts in `cpa/config.yaml`, the settings file of [CLIProxyAPI](https://github.com/router-for-me/CLIProxyAPI), which passes requests to the AI provider. Setun never stores those credentials.

> [!WARNING]
> Keep CLIProxyAPI's management API, control panel and plugins off and its port unpublished, as in the supplied files.

On the **Models** page, mark a model as covered by a data processing agreement only if you have one with its provider. Setun asks you to confirm before a class can use any other model.

## External tools

Tools are optional. To offer them, list [MCP](https://modelcontextprotocol.io) servers in `mcp.json`, restart, then choose tools on the **Tools** page and in the class settings. For none, use `{ "servers": {} }`.

Refer to a credential by the name of its environment variable, and pass that variable to `app` in `docker-compose.yml`. Never write the secret in `mcp.json`.

> [!WARNING]
> A tool server receives whatever the model sends it, which can include what a student wrote. Only add servers you trust.

## Backups

Copy the `backups` volume to another machine. Setun writes a snapshot every night after 03:00, Danish time, and keeps 14 days: the database as `setun-<date>.sqlite` and the files as `storage-<date>`.

Keep a copy of `.env` too, but not in the same place. Without the same `SETUN_STUDENT_CODE_PEPPER`, no access code works.

To restore, put the snapshot's date in place of `2027-01-31` and run:

```sh
docker compose stop app
docker compose run --rm --no-deps app sh -ec '
  cd /data && ls -d backups/setun-$0.sqlite backups/storage-$0
  rm -rf db/setun.sqlite* storage/*
  cp backups/setun-$0.sqlite db/setun.sqlite
  cp -r backups/storage-$0/. storage/' 2027-01-31
docker compose start app
```

> [!WARNING]
> This replaces everything Setun has now. If either part of the snapshot is missing, it stops without changing anything.

> [!NOTE]
> Work that was deleted stays in the snapshots until they expire.

## Database not found

If Setun says the database does not exist, check that the `db` volume is mounted.

> [!WARNING]
> Only create the file on a new installation. An empty database on an existing one reopens the first-time setup.

## Address and HTTPS

| Variable | Holds |
| --- | --- |
| `SETUN_APP_ORIGIN` | the full address people open, such as `https://setun.example.org`, without a path |
| `SETUN_SANDBOX_ORIGIN` | the full address for student creations |
| `SETUN_APP_HOSTNAME`, `SETUN_SANDBOX_HOSTNAME` | the same two hosts, without `https://` |

> [!WARNING]
> The two addresses must be on different hosts. That separation keeps code written by a student or the AI away from the app.

Caddy gets certificates by itself when the server can be reached from the internet. On a closed network, add `tls internal` to both site blocks in the `Caddyfile` and run `docker compose restart caddy`. Devices must then trust Caddy's certificate.

Setun refuses changes sent from any other address. A script that calls its API must send the app address as its `Origin` header.

## Running without Compose

Run `bun run build`, then start with `bun ./server.js`, never `bun ./build`. Serve `build-sandbox/` from the second host with the headers in the `Caddyfile`.

| Variable | Holds | Default |
| --- | --- | --- |
| `ORIGIN` | the app address; overrides `SETUN_APP_ORIGIN` | none |
| `ADDRESS_HEADER` | the header with the visitor's address, such as `x-forwarded-for` | none |
| `XFF_DEPTH` | the number of proxies in front of Setun | `1` |
| `BODY_SIZE_LIMIT` | the largest request body; keep it above 1 MB | `2M` |
| `SHUTDOWN_TIMEOUT` | seconds that open answers get to finish when stopping | `30` |

Behind a proxy, set `ADDRESS_HEADER`. Without it the whole school counts as one address and shares one limit on sign-in attempts.

> [!WARNING]
> With `ADDRESS_HEADER` set, make Setun reachable only through the proxy. Anyone who reaches it directly can fake their address and get around the sign-in limits.

In Compose, the proxy settings are already set, the body limit is `SETUN_BODY_SIZE_LIMIT`, and the image stops within 7 seconds because Docker waits only 10.
