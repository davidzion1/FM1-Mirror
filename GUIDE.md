# FM-1 Display: Guide

FM-1 Display shows the screen of the M-VAVE FM-1 in large size on your iPhone or iPad, wirelessly over Bluetooth or with
a USB-C cable.

For this to work, the FM-1 has to send its screen out, and not every firmware can do that. This guide uses **M-VAVE's
Open firmware with the "Big Screen" add-on**. It is the only one that also sends the screen over **Bluetooth**.

Other firmwares with Big Screen (such as SLOOP or Melodee) or with the fm1-base mirror (such as LOOM-8) work over
**USB-C**. The app detects on its own which kind of screen is coming in.

## 1. Install the Open firmware (on a Mac or PC, in Chrome or Edge)

If your FM-1 already runs M-VAVE's Open firmware, skip ahead to step 2.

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

## 2. Add Big Screen (the computer app "FM-1 Big Screen")

1. Download [FM-1 Big Screen](https://github.com/pfkellogg/fm1-mirror#download) for Mac, Windows or Linux and open it.
2. Keep the FM-1 connected by USB. Click **Install Big Screen…**, then **Install now**. After a minute or two the FM-1
   restarts.

## 3. Install the app

Get FM-1 Display from the App Store on your iPhone or iPad. The app is free.

It also runs on Macs with Apple silicon (M1 or later). In the Mac App Store it is listed under "iPhone & iPad Apps" as
"Designed for iPad". Tested on an M2 Pro, over USB and over Bluetooth.

## 4. Mirror over Bluetooth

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

## Mirror over USB-C

Connect the FM-1 to your iPhone or iPad with a USB-C cable. On devices with a Lightning port you need Apple's Lightning
to USB Camera Adapter. The app starts mirroring on its own; no pairing is needed.

## App features

- **Look** (half-circle icon): Color, Bright color, Yellow on black, White on black or Black on white.
- **Chords** (keys icon): shows or hides the chord and scale guide.
- **Demo**: plays a recorded screen, without any FM-1.
- **Stop** ends mirroring until the FM-1 is reconnected or the app is reopened.
- The status line shows the name of the sound that is playing, if the firmware sends it.
- While the app is mirroring, the iPhone's screen stays on.

## If no picture appears

- **"Nothing comes back from the FM-1"**: the firmware doesn't send its screen. Go through steps 1 and 2.
- **The FM-1 doesn't appear in the Bluetooth list**: is Bluetooth switched on at the FM-1 (step 4.1)? If the firmware
  has no Bluetooth MIDI, connect by USB-C.
- **Bluetooth won't connect, especially after a firmware change**: switch the FM-1 off and on again, pair it again
  using the radio-waves icon in the app, then choose **FM1 Community_BLE** in the device menu at the top.
- **The picture freezes**: tap **Refresh**.

## Back to the original firmware

In the [FM1 Workbench](https://open.m-vave.com/fm1-workbench), open **Device update**, then **Recovery & force update**
and **Restore original V15**. This also brings back the 128 factory sounds.

If that doesn't work, especially on newer FM-1 units with the M-VAVE logo, use **Back to official V15** at
[The Firmware Hub](https://thefirmwarehub.com/#official).

## Credits

The app is based on [davidpryan/FM1Mirror](https://github.com/davidpryan/FM1Mirror) (MPL-2.0). Added on top are
Bluetooth MIDI, the display looks and support for Big Screen.

Big Screen comes from [FM-1 Big Screen](https://aikellogg.com) by Patrick (pfkellogg), the original project with its own apps for
Mac, Windows, Linux, Android and iOS. FM-1 Display is a separate, independent app that can display the Big Screen
picture. M-VAVE and FM-1 are names of M-VAVE. This app is not an M-VAVE product.
