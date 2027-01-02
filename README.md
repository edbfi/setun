<p align="center">
  <img src="static/setun-mark.svg" alt="setun logo" width="160" height="160">
</p>

<h1 align="center">setun</h1>

<p align="center">
  <strong>A privacy-first AI classroom that you host yourself</strong>
</p>

<p align="center">
  <a href="https://github.com/edbfi/setun/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://img.shields.io/github/actions/workflow/status/edbfi/setun/ci.yml?branch=main&amp;event=push&amp;label=CI&amp;style=flat" alt="CI"></a>
  <a href="https://github.com/oven-sh/bun" title="Bun source"><img src="https://img.shields.io/badge/Bun-000000?style=flat&amp;logo=bun&amp;logoColor=white" alt="Bun"></a>
  <a href="https://github.com/microsoft/TypeScript" title="TypeScript source"><img src="https://img.shields.io/badge/TypeScript-3178C6?style=flat&amp;logo=typescript&amp;logoColor=white" alt="TypeScript"></a>
  <a href="https://github.com/sveltejs/kit" title="SvelteKit source"><img src="https://img.shields.io/badge/SvelteKit-FF3E00?style=flat&amp;logo=svelte&amp;logoColor=white" alt="SvelteKit"></a>
  <a href="https://sqlite.org/src" title="SQLite source"><img src="https://img.shields.io/badge/SQLite-003B57?style=flat&amp;logo=sqlite&amp;logoColor=white" alt="SQLite"></a>
  <br>
  <a href="https://github.com/edbfi/setun/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-AGPL--3.0--or--later-blue?style=flat" alt="License: AGPL-3.0-or-later"></a>
</p>

Setun gives a school class its own place to learn with AI, in Danish or English. Students sign in with a printed card instead of a name or email, and the educator decides what the AI may do and when.

<p align="center">
  <img src="docs/images/student-chat.gif" alt="A student asks for a quiz about the planets, tries it beside the chat, then asks for the right answer to turn green" width="840">
</p>

- **Students** chat, attach files, and build web pages, small games and documents. What they build runs beside the chat, and they can change it and go back to earlier versions.
- **Educators** create classes and print the cards. They choose the models, tools, opening hours and daily limits, write instructions for the AI, and can lock a class at once.

<details>
<summary>The educator's view</summary>
<p align="center">
  <img src="docs/images/educator-roster.png" alt="The class list: each student's made-up name, tokens used today, when they were last seen and the end of their card's code" width="840">
</p>
</details>

## Student data

**Your server stores**

- a made-up name such as `curious-otter`, and a nickname if the student adds one
- conversations, attached files, creations and the student's own skills (instructions they write for the AI)
- instructions you write for a student
- AI usage, when the student was last seen, and the IP address of every sign-in attempt
- the access code as a keyed hash with its last four characters, never in full

Conversations are deleted after 30 days without use. Creations stay until they are deleted. You can change both for each class. An image the AI made keeps the request behind it. Deleting a student or a class removes their work, with these exceptions:

- Sign-in records, with IP addresses, stay until someone removes them from the server.
- So do files attached to a conversation that the student deleted.
- Nightly backups keep deleted work for up to 14 days.

**The AI provider receives**

- the conversation, its attached files, and the creations made in it
- your instructions for the class and the student
- the name and description of every skill the student can use, and the full text of those the AI opens
- a conversation's first message, to the model you choose for writing titles

It does not receive the student's made-up name, nickname, access code or IP address, unless someone writes them in one of these. Tool servers you connect receive what the AI sends them.

**The educator sees**

- each student's made-up name, nickname, status, usage and its cost, when they were last seen, and the end of their code
- every skill a student writes, in full

No page shows the educator a student's conversations, files or creations, only how many a class has.

> [!IMPORTANT]
> This is not a technical lock. Whoever creates a new card can sign in with it and read that student's work, and whoever runs the server can read the database, files and backups. Tell students this, and ask them not to write names or private things in the chat.

## Try it

You need [Bun](https://bun.com) 1.5, Git and Python 3.14 or newer.

```sh
git clone https://github.com/edbfi/setun
cd setun
bun install
./scripts/devsuite start
```

Sign in as the educator with the address and password it prints. This copy is for looking around on your own computer, and the AI does not answer in it. To use Setun with a model, set it up as below.

## Set it up for a class

You need a server with [Docker](https://docs.docker.com/get-docker/) Compose, Bun 1.5 and Git, an account with an AI provider, and two domain names that point to the server: one for Setun and one for what students build.

1. Get Setun and create its settings files:

   ```sh
   git clone https://github.com/edbfi/setun
   cd setun
   bun install
   cp .env.example .env
   cp cpa/config.example.yaml cpa/config.yaml
   echo '{ "servers": {} }' > mcp.json
   ```

2. Fill in `.env`:

   | Variable | What to set |
   | --- | --- |
   | `SETUN_STUDENT_CODE_PEPPER` | A secret from `openssl rand -hex 32`. |
   | `SETUN_CPA_LISTENER_KEY` | Another one. Put the same value under `api-keys` in `cpa/config.yaml`. |
   | `SETUN_APP_ORIGIN`, `SETUN_APP_HOSTNAME` | Your first domain name, with and without `https://`. |
   | `SETUN_SANDBOX_ORIGIN`, `SETUN_SANDBOX_HOSTNAME` | Your second domain name, the same way. |

3. Add your AI provider account to `cpa/config.yaml`, as [CLIProxyAPI](https://github.com/router-for-me/CLIProxyAPI) describes.

4. Create the database and start:

   ```sh
   bun run build:sandbox
   docker compose run --rm --no-deps app touch /data/db/setun.sqlite
   docker compose up -d --build
   ```

5. Open your first address, then run `docker compose logs app` and enter the setup token it shows within 15 minutes. If it expires, run `docker compose restart app`, reload the page and look again. The guide then creates your account, a model, a class and the first cards.

> [!WARNING]
> Keep a copy of `.env` somewhere safe and never change `SETUN_STUDENT_CODE_PEPPER`. With another value, every student card stops working.

[Setup and operation](docs/setup.md) covers a forgotten password, access cards, backups, tools and proxies.

## License

[AGPL-3.0-or-later](LICENSE). Third-party components keep their own licenses and notices.
