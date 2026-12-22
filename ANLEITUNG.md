# FM-1 Display: Anleitung

FM-1 Display zeigt den Bildschirm des M-VAVE FM-1 groß auf deinem iPhone oder iPad, kabellos per Bluetooth oder per
USB-C-Kabel.

Damit das funktioniert, muss das FM-1 sein Bild nach außen senden. Das kann nicht jede Firmware. Es gibt zwei Wege:

- **Weg 1: eine Firmware, die ihr Bild selbst sendet.** Firmware aufspielen, FM-1 per USB-C anschließen, fertig.
  Über Bluetooth kommt damit kein Bild.
- **Weg 2: M-VAVEs Open-Firmware mit der Erweiterung „Big Screen“.** Ein Schritt mehr, dafür kommt das Bild auch über
  **Bluetooth**.

Welche Art von Bild ankommt, erkennt die App selbst.

## App installieren

FM-1 Display aus dem App Store auf iPhone oder iPad laden. Die App ist kostenlos.

Sie läuft auch auf Macs mit Apple-Chip (M1 oder neuer). Im Mac App Store steht sie unter „iPhone- & iPad-Apps“ mit dem
Hinweis „Entwickelt für iPad“. Getestet auf einem M2 Pro, per USB und per Bluetooth.

## Weg 1: Firmware, die ihr Bild selbst sendet (USB-C)

Diese Firmwares senden ihr Bild ohne Zusatz, über USB-C. Getestet im Dezember 2026:

| Firmware         | Version        |
|------------------|----------------|
| Arctic Scream    | 2.2.1          |
| Bass Something 2 | 0.9.6 (Beta)   |
| DRONE            | 1.1            |
| DUELL            | 1.5.6          |
| ECHOFIELD        | 0.2.15 (Beta)  |
| Faded Signal     | 3.7            |
| FOMAJAM          | 0.1.12 (Beta)  |
| FRASIL           | 3.5            |
| JAMTRACK         | 0.2.3 (Beta)   |
| LOAF BREAKER     | 0.9.130 (Beta) |
| Mutable Dreams   | 2.5            |
| OberVave         | 3.8, 4.0       |
| OFFWORLD         | 0.7.0 (Beta)   |
| Patchwerk        | 1.0.3          |
| Polly            | 0.6.5 (Beta)   |
| Shine On         | 3.5.2          |
| Skiff Atlatl     | 1.2.5          |

1. Die Firmware bei [The Firmware Hub](https://thefirmwarehub.com) suchen und so aufspielen, wie es dort beschrieben
   ist (am Mac oder PC, mit Chrome oder Edge). Sichere eigene Sounds vorher.
2. Das FM-1 per USB-C an iPhone oder iPad anschließen (siehe [Über USB-C spiegeln](#über-usb-c-spiegeln)).

Andere Firmwares können ebenfalls funktionieren. Ausprobieren schadet nicht: Kommt kein Bild, meldet die App „Vom FM-1
kommt nichts zurück“. Spätere Versionen einer Firmware können sich anders verhalten als die getesteten.

**Was bedeutet „mirror = true“?** Ob eine Firmware ihr Bild sendet, legt ihr Autor beim Bauen fest, bei Firmwares auf
Basis von fm1-base mit der Zeile `mirror = true` in der Datei `fm1.toml`. Am FM-1 oder in der App lässt sich das nicht
einschalten. Sendet eine Firmware kein Bild, hilft nur eine andere Firmware, Weg 2 oder eine Bitte an ihren Autor.
LOOM-8 zum Beispiel sendet sein Bild seit Version 0.19 nicht mehr.

## Weg 2: Open-Firmware mit Big Screen (USB-C und Bluetooth)

### Open-Firmware installieren (am Mac oder PC, mit Chrome oder Edge)

Läuft auf deinem FM-1 bereits M-VAVEs Open-Firmware, mach direkt mit „Big Screen hinzufügen“ weiter.

1. Das FM-1 aufladen, einschalten und direkt mit einem USB-**Daten**kabel an den Computer anschließen, also nicht über
   einen Hub. Reine Ladekabel übertragen keine Daten.
2. Die [FM1 Workbench](https://open.m-vave.com/fm1-workbench) öffnen und **Device update** wählen.
3. **Recovery & force update** aufklappen und **Force flash (migrate from other firmware)** anhaken.
4. Auf **Connect device** klicken, **I have backed up…** anhaken und **Force flash** klicken. Den Zugriff auf
   MIDI-Geräte erlauben, wenn der Browser danach fragt.
5. Etwa zwei Minuten warten. Das FM-1 startet danach von selbst neu.

Dabei werden die Sounds auf dem FM-1 durch M-VAVEs Werkssounds ersetzt. Sichere eigene Sounds vorher, zum Beispiel im
Reiter **Projects & sounds** der Workbench. Manche Firmwares bieten eigene Wege zur Sicherung, siehe deren Anleitung.

**Neuere FM-1 (mit M-VAVE-Logo):** Sie haben einen anderen Speicherchip. Bei ihnen bricht der Force flash oft mit
„Update incomplete“ ab, und das FM-1 startet wieder mit der alten Firmware. Spiele in diesem Fall zuerst bei
[The Firmware Hub](https://thefirmwarehub.com/#official) mit **Back to official V15** die offizielle M-VAVE-Firmware
auf (ebenfalls im Browser, mit Chrome oder Edge). Danach den Force flash in der Workbench wiederholen. Die Workbench
schlägt dabei Version V14 vor; das ist richtig, denn die Open-Firmware hat eine eigene Versionsnummer.

### Big Screen hinzufügen (Computer-App „FM-1 Big Screen“)

1. [FM-1 Big Screen](https://github.com/pfkellogg/fm1-mirror#download) für Mac, Windows oder Linux herunterladen und
   öffnen.
2. Das FM-1 bleibt per USB angeschlossen. Auf **Install Big Screen…** und dann **Install now** klicken. Nach ein bis
   zwei Minuten startet das FM-1 neu.

Spielst du später eine andere Firmware auf, ist Big Screen wieder weg und muss neu installiert werden.

Für einige andere Firmwares gibt es inoffizielle Big-Screen-Versionen. Die Nutzung erfolgt auf eigenes Risiko: Sie
werden weder von den Firmware-Autoren noch von M-VAVE noch von dieser App unterstützt.

## Über USB-C spiegeln

Das FM-1 mit einem USB-C-Kabel an iPhone oder iPad anschließen. Bei Geräten mit Lightning-Anschluss brauchst du
Apples Lightning-auf-USB-Kamera-Adapter. Die App beginnt von selbst zu spiegeln, Koppeln ist nicht nötig.

## Über Bluetooth spiegeln (nur Weg 2)

1. Am FM-1 **HOME** gedrückt halten und **GLO** drücken. Mit **K1** Bluetooth auf **ON** stellen, mit **K3** die
   BLE-Rolle auf **DEVICE**. Das FM-1 zeigt dann „WAITING FOR DEVICE“.
2. In der App oben auf das Funk-Symbol tippen. In der Liste **FM1 Community_BLE** antippen und warten, bis „Connected“
   erscheint. Dann auf **Fertig** tippen.
3. Die App beginnt von selbst zu spiegeln. Ein Tipp auf das Bild blendet alles andere aus, ein zweiter Tipp holt es
   zurück.

Das FM-1 nimmt immer nur **eine** Bluetooth-Verbindung an. Schließe deshalb andere Apps, die gerade per Bluetooth mit
ihm verbunden sind.

Über Bluetooth kommt das Bild etwa **eine halbe Sekunde verzögert** an, auch auf dem Display des FM-1 selbst. Das ist
kein Fehler: Bluetooth-MIDI ist für kurze Steuerbefehle gedacht und überträgt Bilddaten nur langsam. Der Ton ist davon
nicht betroffen. Brauchst du beim Spielen oder Programmieren ein Bild ohne Verzögerung, verbinde per USB-C.

## Funktionen der App

- **Darstellung** (Halbkreis-Symbol): Farbe, Helle Farben, Gelb auf Schwarz, Weiß auf Schwarz oder Schwarz auf Weiß.
- **Akkorde** (Tasten-Symbol): blendet die Akkord- und Tonleiter-Hilfe ein oder aus.
- **Demo**: zeigt einen aufgezeichneten Bildschirm, ganz ohne FM-1.
- **Stopp** beendet das Spiegeln, bis das FM-1 neu verbunden oder die App neu geöffnet wird.
- In der Statuszeile steht der Name des gerade gespielten Sounds, sofern die Firmware ihn mitschickt.
- Solange die App spiegelt, bleibt der Bildschirm des iPhones an.

## Wenn kein Bild kommt

- **„Vom FM-1 kommt nichts zurück“**: Die Firmware sendet kein Bild. Nimm eine Firmware aus der Liste bei Weg 1 oder
  gehe Weg 2 durch.
- **Das FM-1 erscheint nicht in der Bluetooth-Liste**: Bluetooth gibt es nur mit Weg 2. Ist Bluetooth am FM-1
  eingeschaltet (siehe „Über Bluetooth spiegeln“, Schritt 1)?
- **Bluetooth verbindet nicht, vor allem nach einem Firmware-Wechsel**: Das FM-1 aus- und wieder einschalten, in der
  App über das Funk-Symbol neu koppeln und danach oben im Gerätemenü **FM1 Community_BLE** auswählen.
  Hilft das nicht, die alte Kopplung im iPhone löschen: **Einstellungen > Bluetooth**, bei **FM1 Community_BLE** auf
  das **(i)** tippen und **Dieses Gerät ignorieren** wählen. Danach in der App über das Funk-Symbol neu koppeln und
  die Kopplungsanfrage mit **Koppeln** bestätigen. Das ist vor allem nötig, wenn die Firmware neu eingespielt wurde:
  Das FM-1 hat seine Kopplung dann vergessen, das iPhone aber nicht.
- **Das Bild bleibt stehen**: auf **Neu laden** tippen.

## Zurück zur Original-Firmware

In der [FM1 Workbench](https://open.m-vave.com/fm1-workbench) **Device update** öffnen, dann **Recovery & force
update** und **Restore original V15**. Damit sind auch die 128 Werkssounds wieder da.

Klappt das nicht, vor allem bei neueren FM-1 mit M-VAVE-Logo, nimm **Back to official V15** bei
[The Firmware Hub](https://thefirmwarehub.com/#official).

## Herkunft

Die App beruht auf [davidpryan/FM1Mirror](https://github.com/davidpryan/FM1Mirror) (MPL-2.0). Dazugekommen sind
Bluetooth-MIDI, die Darstellungsarten und die Unterstützung für Big Screen.

Big Screen stammt von Patrick (pfkellogg) und seinem Projekt
[FM-1 Big Screen](https://github.com/pfkellogg/fm1-mirror), dem Original mit eigenen Apps für Mac, Windows, Linux,
Android und iOS. FM-1 Display ist eine davon unabhängige App, die das Big-Screen-Bild anzeigen kann. M-VAVE und FM-1
sind Namen von M-VAVE. Diese App ist kein Produkt von M-VAVE.
