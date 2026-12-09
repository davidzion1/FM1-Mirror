# FM-1 Screen Mirror: Guide

The M-VAVE FM-1's screen, big on an iPhone or iPad, over Bluetooth or USB-C.

The FM-1 only sends its screen with firmware that can. This guide uses **M-VAVE's Open firmware with the "Big Screen"
addition**. It is the only one that also sends the screen over **Bluetooth**.

Other firmwares with Big Screen (such as SLOOP or Melodee) or with the fm1-base mirror (such as LOOM-8) work over
**USB-C**. The app tells by itself which kind of screen is coming in.

## 1. Install the Open firmware (Mac or PC, Chrome or Edge)

If your FM-1 already runs M-VAVE's Open firmware, go on to step 2.

1. Charge the FM-1 and plug it straight into the computer with a USB **data** cable (no hub).
2. Open the [FM1 Workbench](https://open.m-vave.com/fm1-workbench), then **Device update**.
3. Open **Recovery & force update** and tick **Force flash (migrate from other firmware)**.
4. **Connect device**, tick **I have backed up…**, then **Force flash**. Allow MIDI access.
5. Wait about two minutes; the FM-1 restarts by itself.

This replaces the FM-1's sounds with M-VAVE's factory sounds. Save your own sounds first, for example in the
Workbench's **Projects & sounds** tab. Some firmwares have their own way to back up: see their instructions.

## 2. Add Big Screen (the computer app "FM-1 Big Screen")

1. Download [FM-1 Big Screen](https://github.com/pfkellogg/fm1-mirror#download) for Mac, Windows or Linux and open it.
2. With the FM-1 still plugged in by USB, click **Install Big Screen…** › **Install now**. It takes a minute or two,
   then the FM-1 restarts.

## 3. Mirror over Bluetooth

1. On the FM-1: hold **HOME** and press **GLO**. Turn **K1 BLUETOOTH** to **ON** and **K3 BLE ROLE** to **DEVICE**.
   It shows "WAITING FOR DEVICE".
2. In the app, tap the radio-waves icon at the top, tap **FM1 Community_BLE** until it says "Connected", then
   **Done**.
3. The app starts mirroring by itself. Tap the picture to hide everything else.

The FM-1 takes **one** Bluetooth connection at a time. Close any other app that is connected to it over Bluetooth.

Over Bluetooth the picture arrives about **half a second late**, on the FM-1's own display too. That is not a fault:
Bluetooth MIDI is built for short control messages and carries picture data only slowly. The sound is not affected.
If you need the picture without delay while playing or programming, connect by USB-C.

## Mirror over USB-C

Connect the FM-1 to the iPhone or iPad with a USB-C cable (Lightning models: Apple's camera adapter). The app starts
mirroring by itself; no pairing needed.

## In the app

- **Look** (half-circle icon): Color, Bright color, Yellow on black, White on black, Black on white.
- **Chords** (keys icon): the chord and scale guide on or off.
- **Demo**: a recorded screen, with no FM-1 at all.
- **Stop** ends mirroring until the FM-1 connects again or the app is opened again.
- The status line shows the name of the sound playing (on firmwares that send it).

## If no picture comes

- **"Nothing comes back from the FM-1"**: the firmware has no screen mirror. Go through steps 1 and 2.
- **The FM-1 doesn't appear under Bluetooth**: is Bluetooth on at the FM-1 (step 3.1)? Is it running firmware without
  Bluetooth MIDI? Then connect by USB-C.
- **Bluetooth won't connect (especially after a firmware change)**: switch the FM-1 off and on again, pair it anew
  with the app's Bluetooth button, then choose **FM1 Community_BLE** in the device menu at the top.
- **The picture freezes**: tap **Refresh**.

## Back to the original firmware

With the [FM1 Workbench](https://open.m-vave.com/fm1-workbench): **Device update** › **Recovery & force update** ›
**Restore original V15**. This also brings back the 128 factory sounds.

## Credits

The app is based on [davidpryan/FM1Mirror](https://github.com/davidpryan/FM1Mirror) (MPL-2.0), with the Big Screen
protocol by [pfkellogg](https://github.com/pfkellogg/fm1-mirror-bluetooth) (MIT), Bluetooth MIDI and the screen looks
added. M-VAVE and FM-1 are M-VAVE's names; this app is not an M-VAVE product.
