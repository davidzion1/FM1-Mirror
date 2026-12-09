# FM-1 Screen Mirror: Anleitung

Der Bildschirm des M-VAVE FM-1 groß auf iPhone oder iPad, über Bluetooth oder USB-C.

Das FM-1 schickt sein Bild nur mit einer Firmware, die das kann. Diese Anleitung nutzt **M-VAVEs Open-Firmware mit dem
Zusatz „Big Screen“**. Nur sie schickt das Bild auch über **Bluetooth**.

Andere Firmwares mit Big Screen (z. B. SLOOP, Melodee) oder mit dem fm1-base-Mirror (z. B. LOOM-8) funktionieren
über **USB-C**. Die App erkennt selbst, welche Art von Bild kommt.

## 1. Open-Firmware aufspielen (Mac oder PC, Chrome oder Edge)

Hat dein FM-1 schon M-VAVEs Open-Firmware, weiter mit Schritt 2.

1. FM-1 laden und direkt per USB-**Daten**kabel an den Computer anschließen (kein Hub).
2. [FM1 Workbench](https://open.m-vave.com/fm1-workbench) öffnen, **Device update**.
3. **Recovery & force update** aufklappen, **Force flash (migrate from other firmware)** anhaken.
4. **Connect device**, **I have backed up…** anhaken, **Force flash**. MIDI-Zugriff erlauben.
5. Etwa zwei Minuten warten, das FM-1 startet von selbst neu.

Dabei werden die Sounds des FM-1 durch M-VAVEs Werkssounds ersetzt. Eigene Sounds vorher sichern, z. B. im Reiter
**Projects & sounds** der Workbench. Andere Firmwares haben teils eigene Wege zur Sicherung: siehe deren Anleitung.

## 2. Big Screen dazu (Computer-App „FM-1 Big Screen“)

1. [FM-1 Big Screen](https://github.com/pfkellogg/fm1-mirror#download) für Mac, Windows oder Linux laden und öffnen.
2. FM-1 per USB angeschlossen lassen, **Install Big Screen…** › **Install now**. Ein bis zwei Minuten, dann startet
   das FM-1 neu.

## 3. Spiegeln über Bluetooth

1. Am FM-1: **HOME** halten und **GLO** drücken. **K1 BLUETOOTH** auf **ON**, **K3 BLE ROLE** auf **DEVICE**.
   Es zeigt „WAITING FOR DEVICE“.
2. In der App oben auf das Funk-Symbol tippen, **FM1 Community_BLE** antippen, bis „Connected“ dasteht, **Fertig**.
3. Die App spiegelt von selbst. Ein Tipp aufs Bild blendet alles andere aus.

Das FM-1 nimmt nur **eine** Bluetooth-Verbindung an. Andere Apps, die per Bluetooth mit ihm verbunden sind, vorher
schließen.

Über Bluetooth kommt das Bild etwa **eine halbe Sekunde verzögert** an, auch auf dem Display des FM-1. Das ist kein
Fehler: Bluetooth-MIDI ist für kurze Steuerbefehle gebaut und überträgt Bilddaten nur langsam. Der Ton ist davon nicht
betroffen. Wer beim Spielen oder Programmieren ein Bild ohne Verzögerung braucht, verbindet per USB-C.

## Spiegeln über USB-C

FM-1 mit einem USB-C-Kabel an iPhone oder iPad anschließen (bei Lightning: Apples Kamera-Adapter). Die App spiegelt
von selbst, ohne Koppeln.

## In der App

- **Darstellung** (Halbkreis-Symbol): Farbe, Helle Farben, Gelb auf Schwarz, Weiß auf Schwarz, Schwarz auf Weiß.
- **Akkorde** (Tasten-Symbol): Akkord- und Tonleiter-Hilfe ein und aus.
- **Demo**: ein aufgezeichneter Bildschirm, ganz ohne FM-1.
- **Stopp** beendet das Spiegeln, bis das FM-1 neu verbunden oder die App neu geöffnet wird.
- In der Statuszeile steht der Name des gerade gespielten Sounds (bei Firmwares, die ihn schicken).

## Wenn kein Bild kommt

- **„Vom FM-1 kommt nichts zurück“**: Die Firmware hat keinen Bildschirm-Mirror. Schritte 1 und 2 durchgehen.
- **FM-1 erscheint nicht unter Bluetooth**: Bluetooth am FM-1 eingeschaltet (Schritt 3.1)? Läuft eine Firmware ohne
  Bluetooth-MIDI? Dann per USB-C verbinden.
- **Bluetooth verbindet nicht (vor allem nach einem Firmware-Wechsel)**: FM-1 aus- und wieder einschalten, in der App
  über das Bluetooth-Symbol neu koppeln und danach oben im Gerätemenü **FM1 Community_BLE** auswählen.
- **Bild bleibt stehen**: **Neu laden** antippen.

## Zurück zur Original-Firmware

Über die [FM1 Workbench](https://open.m-vave.com/fm1-workbench): **Device update** › **Recovery & force update** ›
**Restore original V15**. Das bringt auch die 128 Werkssounds zurück.

## Herkunft

Die App beruht auf [davidpryan/FM1Mirror](https://github.com/davidpryan/FM1Mirror) (MPL-2.0), ergänzt um das
Big-Screen-Protokoll von [pfkellogg](https://github.com/pfkellogg/fm1-mirror-bluetooth) (MIT), Bluetooth-MIDI und die
Darstellungsarten. M-VAVE und FM-1 sind Namen von M-VAVE; diese App ist kein Produkt von M-VAVE.
