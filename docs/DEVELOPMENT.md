# Development

## How it works

```mermaid
flowchart LR
  M["USB modems"] -- USB --> A["Asterisk 20"]
  A -- SIP --> P["SIP phones"]
  C["Controller<br/>web interface and API"] -- AMI --> A
  C --> T["Telegram"]
```

Aster runs in two containers:

- **asterisk** is Asterisk 20 with PJSIP, `chan_quectel` and `chan_dongle`.
- **controller** is a Node.js service with the web interface, built with Svelte. It controls Asterisk over AMI and runs
  no shell commands.

The controller saves modems, phones and settings in `aster.yaml` and generates the Asterisk configuration from it. After
a change it reloads only the affected part, so other calls continue.

Both drivers are built from fixed upstream commits with [our patches](../docker/asterisk/patches/README.md).

## Files on a server

```
/srv/aster/
  .env                         port and images
  data/
    config/aster.yaml          modems, phones and settings
    config/secrets.env         password hash, AMI secret, Telegram token
    config/asterisk/           Asterisk files you can edit
    config/asterisk/aster.d/   generated files, do not edit
    state/ spool/ logs/        database, events, logs
    backups/
```

Always install with `install.sh`. Running only `docker compose up` on a fresh clone does not work, because the installer
also creates the configuration, the secrets and the system settings for the modems.

## Run from the source code

You need Node.js 24.15 or newer and Docker.

```sh
npm ci
ASTER_ADMIN_PASSWORD='dev-password' install/install.sh --home "$PWD/.dev/srv" --build --non-interactive --skip-up
docker compose -f docker/compose.dev.yml up --build
```

Open http://127.0.0.1/. The first build compiles Asterisk and can take several minutes, or about an hour on a Raspberry
Pi.

### Without modems and Asterisk

Run the controller with a simulated Asterisk. It uses the `.dev/srv` folder from the step above:

```sh
ASTER_HOME="$PWD/.dev/srv" ASTER_AMI_MOCK=1 ASTER_HTTP_PORT=5099 node packages/controller/src/index.js
```

Then start the web interface in a second terminal:

```sh
VITE_API=http://127.0.0.1:5099 npm run dev -w packages/ui
```

To work only on the web interface with example data:

```sh
npm run dev:mock -w packages/ui
```

## Tests

| Command | What it tests |
| --- | --- |
| `npm run lint` | Types |
| `npm test` | Unit tests |
| `npm run test:responsive -w packages/ui` | Web interface on phone and desktop screens |
| `bash test/install/install.test.sh` | Installer |
| `docker/asterisk/smoke-test.sh aster/aster-asterisk:dev` | Asterisk image |
| `test/e2e/run.sh` | Everything together |

## Folders

| Folder | Content |
| --- | --- |
| `packages/controller` | Controller |
| `packages/ui` | Web interface |
| `docker` | Docker images, driver patches and the development compose file |
| `install` | Installer, `aster` command, configuration templates and Ansible role |
| `tools` | Migration tools, modem check and the update script for several servers |
| `test` | Installer, end-to-end and hardware tests |
