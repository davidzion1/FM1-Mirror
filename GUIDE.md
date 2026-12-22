# FM-1 Display: Guide

FM-1 Display shows the screen of the M-VAVE FM-1 in large size on your iPhone or iPad, wirelessly over Bluetooth or with
a USB-C cable.

For this to work, the FM-1 has to send its screen out, and not every firmware can do that. There are two ways:

- **Way 1: a firmware that sends its screen by itself.** Install the firmware, connect the FM-1 by USB-C, done. No
  picture over Bluetooth with these.
- **Way 2: M-VAVE's Open firmware with the "Big Screen" add-on.** One more step, but the picture also comes over
  **Bluetooth**.

The app detects on its own which kind of screen is coming in.

## Install the app

Get FM-1 Display from the App Store on your iPhone or iPad. The app is free.

It also runs on Macs with Apple silicon (M1 or later). In the Mac App Store it is listed under "iPhone & iPad Apps" as
"Designed for iPad". Tested on an M2 Pro, over USB and over Bluetooth.

## Way 1: a firmware that sends its screen by itself (USB-C)

These firmwares send their screen without any add-on, over USB-C. Tested in December 2026:

| Firmware         | Version        |
|------------------|----------------|
| Arctic Scream    | 2.2.1          |
| Bass Something 2 | 0.9.6 (beta)   |
| DRONE            | 1.1            |
| DUELL            | 1.5.6          |
| ECHOFIELD        | 0.2.15 (beta)  |
| Faded Signal     | 3.7            |
| FOMAJAM          | 0.1.12 (beta)  |
| FRASIL           | 3.5            |
| JAMTRACK         | 0.2.3 (beta)   |
| LOAF BREAKER     | 0.9.130 (beta) |
| Mutable Dreams   | 2.5            |
| OberVave         | 3.8, 4.0       |
| OFFWORLD         | 0.7.0 (beta)   |
| Patchwerk        | 1.0.3          |
| Polly            | 0.6.5 (beta)   |
| Shine On         | 3.5.2          |
| Skiff Atlatl     | 1.2.5          |

1. Find the firmware at [The Firmware Hub](https://thefirmwarehub.com) and install it as described there (on a Mac or
   PC, in Chrome or Edge). Back up your own sounds first.
2. Connect the FM-1 to your iPhone or iPad by USB-C (see [Mirror over USB-C](#mirror-over-usb-c)).

Other firmwares may work too. Trying does no harm: if no picture comes, the app says "Nothing comes back from the
FM-1". Later versions of a firmware may behave differently from the ones tested.

**What does "mirror = true" mean?** Whether a firmware sends its screen is decided by its author when building it; for
firmwares built on fm1-base, with the line `mirror = true` in the file `fm1.toml`. It can't be switched on at the FM-1
or in the app. If a firmware sends no picture, the only options are another firmware, Way 2, or asking its author.
LOOM-8, for example, no longer sends its screen since version 0.19.

## Way 2: Open firmware with Big Screen (USB-C and Bluetooth)

### Install the Open firmware (on a Mac or PC, in Chrome or Edge)

If your FM-1 already runs M-VAVE's Open firmware, skip ahead to "Add Big Screen".

1. Charge the FM-1, switch it on and connect it directly to the computer with a USB **data** cable, not through a hub.
   Charge-only cables don't carry data.
2. Open the [FM1 Workbench](https://open.m-vave.com/fm1-workbench) and choose **Device update**.
3. Expand **Recovery & force update** and tick **Force flash (migrate from other firmware)**.
4. Click **Connect device**, tick **I have backed up…** and click **Force flash**. Allow access to MIDI devices if the
   browser asks.
5. Wait about two minutes. The FM-1 then restarts on its own.

This replaces the sounds on the FM-1 with M-VAVE's factory sounds. Back up your own sounds first, for example in the
Workbench's **Projects & sounds** tab. Some firmwares have their own backup method; see their instructions.

**Newer FM-1 units (with the M-VAVE logo):** they have a different memory chip. On these, the force flash often stops
with "Update incomplete" and the FM-1 starts up with its old firmware again. In that case, first install the official
M-VAVE firmware with **Back to official V15** at [The Firmware Hub](https://thefirmwarehub.com/#official) (also in the
browser, with Chrome or Edge). Then repeat the force flash in the Workbench. The Workbench will offer version V14; that
is correct, because the Open firmware has its own version numbers.

### Add Big Screen (the computer app "FM-1 Big Screen")

1. Download [FM-1 Big Screen](https://github.com/pfkellogg/fm1-mirror#download) for Mac, Windows or Linux and open it.
2. Keep the FM-1 connected by USB. Click **Install Big Screen…**, then **Install now**. After a minute or two the FM-1
   restarts.

If you install another firmware later, Big Screen is gone and has to be installed again.

For some other firmwares there are unofficial Big Screen versions. Use them at your own risk: they are not supported
by the firmware authors, by M-VAVE or by this app.

## Mirror over USB-C

Connect the FM-1 to your iPhone or iPad with a USB-C cable. On devices with a Lightning port you need Apple's Lightning
to USB Camera Adapter. The app starts mirroring on its own; no pairing is needed.

## Mirror over Bluetooth (Way 2 only)

1. On the FM-1, hold **HOME** and press **GLO**. Use **K1** to set Bluetooth to **ON** and **K3** to set the BLE role
   to **DEVICE**. The FM-1 then shows "WAITING FOR DEVICE".
2. In the app, tap the radio-waves icon at the top. Tap **FM1 Community_BLE** in the list and wait until it says
   "Connected". Then tap **Done**.
3. The app starts mirroring on its own. Tap the picture to hide everything else; tap again to bring it back.

The FM-1 accepts only **one** Bluetooth connection at a time, so close any other app that is connected to it over
Bluetooth.

Over Bluetooth the picture arrives about **half a second late**, on the FM-1's own display too. This is not a fault:
Bluetooth MIDI is designed for short control messages and transfers picture data only slowly. The sound is not
affected. If you need the picture without delay while playing or programming, connect by USB-C.

## App features

- **Look** (half-circle icon): Color, Bright color, Yellow on black, White on black or Black on white.
- **Chords** (keys icon): shows or hides the chord and scale guide.
- **Demo**: plays a recorded screen, without any FM-1.
- **Stop** ends mirroring until the FM-1 is reconnected or the app is reopened.
- The status line shows the name of the sound that is playing, if the firmware sends it.
- While the app is mirroring, the iPhone's screen stays on.

## If no picture appears

- **"Nothing comes back from the FM-1"**: the firmware doesn't send its screen. Use a firmware from the list under
  Way 1, or go through Way 2.
- **The FM-1 doesn't appear in the Bluetooth list**: Bluetooth works only with Way 2. Is Bluetooth switched on at the
  FM-1 (see "Mirror over Bluetooth", step 1)?
- **Bluetooth won't connect, especially after a firmware change**: switch the FM-1 off and on again, pair it again
  using the radio-waves icon in the app, then choose **FM1 Community_BLE** in the device menu at the top.
  If that doesn't help, delete the old pairing on the iPhone: **Settings > Bluetooth**, tap the **(i)** next to
  **FM1 Community_BLE** and choose **Forget This Device**. Then pair again using the radio-waves icon in the app and
  confirm the pairing request with **Pair**. This is needed above all after the firmware was flashed again: the FM-1
  has forgotten the pairing, but the iPhone hasn't.
- **The picture freezes**: tap **Refresh**.

## Back to the original firmware

In the [FM1 Workbench](https://open.m-vave.com/fm1-workbench), open **Device update**, then **Recovery & force update**
and **Restore original V15**. This also brings back the 128 factory sounds.

If that doesn't work, especially on newer FM-1 units with the M-VAVE logo, use **Back to official V15** at
[The Firmware Hub](https://thefirmwarehub.com/#official).

## Credits

The app is based on [davidpryan/FM1Mirror](https://github.com/davidpryan/FM1Mirror) (MPL-2.0). Added on top are
Bluetooth MIDI, the display looks and support for Big Screen.

Big Screen comes from [FM-1 Big Screen](https://github.com/pfkellogg/fm1-mirror) by Patrick (pfkellogg), the
original project with its own apps for Mac, Windows, Linux, Android and iOS. FM-1 Display is a separate, independent
app that can display the Big Screen picture. M-VAVE and FM-1 are names of M-VAVE. This app is not an M-VAVE product.
