# Troubleshooting

Start with `sudo aster doctor`. It checks the server, the containers and the modems and says what to fix.

## Bad sound

Change these settings on the **Config** page:

| Problem | Setting | File |
| --- | --- | --- |
| The caller is too quiet or too loud | `rxgain` in `[defaults]` | `quectel.conf`, `dongle.conf` |
| The caller hears you too quiet or too loud | `txgain` in `[defaults]` | `quectel.conf`, `dongle.conf` |
| The caller sounds distorted on a Quectel EC25 | `qrxgain` in `[defaults]`, lower than the default `8192` | `quectel.conf` |
| The sound from a Wi-Fi phone is choppy | `PHONE_JITTERBUFFER` in `[globals]`, `adaptive` or `fixed` | `extensions.conf` |

Change the volume in small steps, because too much of it distorts the sound. On an EC25, try `qrxgain` first.

A wideband codec on the phone does not help. Calls through a modem always use 8 kHz audio.

## No sound on a Quectel modem

Since Linux 5.19 the USB audio driver has a low-latency mode, which can leave calls on an EC25 without sound. The
installer turns it off in `/etc/modprobe.d/aster-snd-usb-audio.conf`:

```
options snd_usb_audio lowlatency=0
```

If the driver was already loaded during the installation, reboot the server once. `sudo aster doctor` shows which mode is
active and counts the calls without sound.

## Sound stops after a few calls on a Raspberry Pi 3 or older

The USB controller of these models loses a channel when a call through a Quectel modem starts or ends. After a few calls
the sound stops, and later the network can stop too. A reboot helps only for a while.

The installer adds `dwc_otg.fiq_fsm_mask=0x3` to `cmdline.txt` to fix this and saves the old file as
`cmdline.txt.before-aster`. Reboot when it asks you to. Raspberry Pi 4 and 5 do not have this problem.

## SD card

Aster writes little to the disk, but the operating system can still wear out an SD card. The installer does not change
these system settings:

- Turn off swap on the card, or use zram.
- Keep the system log in memory with `Storage=volatile` in `/etc/systemd/journald.conf`.

`sudo aster doctor` checks both. `sudo aster doctor --write-seconds 20` also measures how much is written.

Phone registrations are kept in memory. After a restart of Asterisk, a phone rings again when it has registered again.
