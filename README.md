<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="packages/ui/src/assets/brand/lockup-on-dark.svg">
    <img src="packages/ui/src/assets/brand/lockup.svg" alt="Aster" width="260">
  </picture>
</p>

<p align="center">
  Aster turns USB modems with SIM cards into phone lines for your SIP phones.
  <br />
  <a href="docs/SCREENSHOTS.md"><strong>Explore the screenshots »</strong></a>
  <br />
  <br />
  <a href="#getting-started">Getting Started</a>
  ·
  <a href="docs/TROUBLESHOOTING.md">Troubleshooting</a>
  ·
  <a href="https://github.com/Sheepsticked/aster/issues">Bug Report</a>
</p>

![Overview page with two modems](docs/screenshots/overview.png)

## About

Aster is a self-hosted GSM gateway with a web interface. It runs [Asterisk](https://www.asterisk.org) with the
[chan_quectel](https://github.com/IchthysMaranatha/asterisk-chan-quectel) and
[chan_dongle](https://github.com/wdoekes/asterisk-chan-dongle) drivers in Docker and writes the Asterisk configuration
for you.

- **Calls:** choose which phones ring for each SIM and which SIM each phone calls from.
- **SMS:** read and send messages in the browser, with delivery reports.
- **Telegram:** get incoming SMS and missed calls in your chats.
- **Modems:** see the signal and network, set up call forwarding and send USSD codes, for example to check the balance.
- **Hot-plug:** modems are recognized by IMEI, so you can unplug them or change the USB port.
- **Config editor:** edit the Asterisk files in the browser. Updates do not overwrite your changes.
- **Interface:** English and Russian, light and dark theme, works on a phone.

## Getting Started

### Prerequisites

- A 64-bit computer (amd64 or arm64) with Debian, Ubuntu or Raspberry Pi OS and 2 GB of free disk space
- [Docker](https://docs.docker.com/engine/install/) 25 or newer with Compose 2.20.2 or newer
- A USB modem and a SIM card with the PIN turned off. A powered USB hub is recommended
- A SIP phone or a softphone app
- Ports 80, 5038 and 5060 not used by other programs

| Tested modem | Network | Driver |
| --- | --- | --- |
| Quectel EC25 | 4G | `chan_quectel` |
| Huawei E173 | 3G | `chan_dongle` |

Other Quectel EC, SimCom and Huawei 3G modems supported by these drivers should work too, but they are not tested.

### Installation

1. Download Aster

```sh
sudo git clone https://github.com/Sheepsticked/aster.git /srv/aster
```

2. Optional: to change the port or other [settings](#settings) before the installation, copy the example file and edit it

```sh
cd /srv/aster
sudo cp install/env.example .env
sudo nano .env
```

3. Run the installer and choose an admin password. Add `--install-docker` if you do not have Docker yet

```sh
sudo /srv/aster/install/install.sh
```

4. Open `http://SERVER_IP/` and sign in. If you changed the port, add it to the address, for example
   `http://SERVER_IP:8080/`

If the installer asks for a reboot, reboot before the first call.

### First call

1. On the **Overview** page, click **Scan for devices**, then **Assign** next to your modem. Keep the suggested
   name, `gsm1` for the first modem and `gsm2` for the second.
2. Phones 504 to 508 now use `gsm1`, and phones 511 to 515 use `gsm2`. You can change this on the **Phones** page.
3. On the **Phones** page, open a phone, for example 504, and set a new SIP password.
4. In your SIP phone, enter the server IP, the phone number as the username and the new password.

> [!WARNING]
> The password of every new phone is its own number. Change the passwords of all phones, also the ones you do not use.

## Usage

Everyday work is done in the web interface. These commands are for the server:

| Command | Description |
| --- | --- |
| `sudo aster status` | Show if Aster is running |
| `sudo aster doctor` | Check for problems and explain them |
| `sudo aster logs` | Follow the logs |
| `sudo aster start` | Start Aster and apply changes in `.env` |
| `sudo aster stop` | Stop Aster |
| `sudo aster restart` | Restart Aster |
| `sudo aster passwd` | Change the admin password |

### Update

```sh
sudo aster update
```

This makes a backup first. Calls in progress can drop during the update.

The update replaces the containers. To also get the newest installer and `aster` commands, first run
`sudo git -C /srv/aster pull`.

To update several servers over SSH, see `tools/fleet-update.sh --help`.

### Backup

```sh
sudo aster backup
```

The backup is saved in `/srv/aster/data/backups`, and the last ten are kept. You can also download one on the
**Settings** page. It contains your passwords, so keep it in a safe place.

### Telegram

1. Create a bot with [@BotFather](https://t.me/BotFather).
2. Add the bot token and your chat ids on the **Settings** page.

To send messages from one sender to other chats, add a **Sender rule** on the page of the modem.

### Settings

The settings are in the file `/srv/aster/.env`. If you did not create it, the installer does. You can change it at any time
and apply the change with `sudo aster start`.

| Name | Default value | Description |
| --- | --- | --- |
| `ASTER_HTTP_PORT` | `80` | Port of the web interface |
| `ASTER_IMAGE_SOURCE` | `pull` | `pull` downloads the Docker images, `build` builds them from the source code |
| `ASTER_IMAGE_NS` | `sheepsticked` | Docker Hub account of the images |
| `ASTER_VERSION` | `latest` | Tag of the images |

To switch between `pull` and `build`, run the installer again with `--pull` or `--build`.

## Troubleshooting

Run `sudo aster doctor` first. For quiet, distorted or missing sound, see [Troubleshooting](docs/TROUBLESHOOTING.md).

If this does not help, [open an issue](https://github.com/Sheepsticked/aster/issues) and include the output of
`sudo aster doctor`. Remove phone numbers and other private data from it.

## Security

The web interface uses HTTP without encryption. Use Aster in your local network or over a VPN, and do not open its ports
to the internet.

## Development

See [Development](docs/DEVELOPMENT.md) for how Aster works, how to run it from the source code and how to test it.

The Asterisk image with both drivers also works without Aster. See
[asterisk-dongle-quectel](docker/asterisk/DOCKERHUB.md).

## License

GPL-2.0, the same as Asterisk and both drivers. See [LICENSE](LICENSE) for more information.
