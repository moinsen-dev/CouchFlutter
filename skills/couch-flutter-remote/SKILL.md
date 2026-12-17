---
name: couch-flutter-remote
description: CouchFlutter-Fernbedienung für OK, Play/Pause, Vorlauf, Rücklauf und Zurück anbinden oder doppelte Tasteneingaben beheben. Für CouchScreen, Mediensteuerung und Systemnavigation.
---

# Fernbedienung an den Player anbinden

Verfolge die Eingabe vom fokussierten Ziel bis zum Player. Verwende dieselbe Aktion für OK und Antippen. Binde Medienbefehle an den umgebenden `CouchScreen` und halte ein aktives Fokusziel darin. Die App legt fest, ob Vor und Zurück einen Titel wechseln oder um eine Zeitspanne springen.

```dart
import 'package:couch_flutter/couch_flutter.dart';
import 'package:flutter/widgets.dart';

Widget player({
  required VoidCallback toggle,
  required ValueChanged<Duration> jump,
  required VoidCallback? dismissOverlay,
  required String actionLabel,
}) {
  return CouchScreen(
    onPlayPause: toggle,
    onNext: () => jump(const Duration(seconds: 30)),
    onPrevious: () => jump(const Duration(seconds: -30)),
    onBack: dismissOverlay,
    child: Center(
      child: CouchButton(
        autofocus: true,
        onPressed: toggle,
        child: Text(actionLabel),
      ),
    ),
  );
}
```

## Tasten zuordnen

| Logische Flutter-Taste | Zuständigkeit |
| --- | --- |
| `select`, `enter`, `numpadEnter`, `space`, `gameButtonA` | `CouchButton.onPressed` |
| `mediaPlayPause` | `CouchScreen.onPlayPause` |
| `mediaTrackNext`, `mediaFastForward` | `onNext` |
| `mediaTrackPrevious`, `mediaRewind` | `onPrevious` |
| `goBack`, `escape`, `gameButtonB` | `onBack` |

Bei verschachtelten Bereichen gewinnt für Tasteneingaben der innerste passende Handler entlang des Fokuspfads. CouchFlutter führt die Aktion einmal beim Tastendruck aus und verbraucht auch Wiederholung und Loslassen. Prüfe bei doppelten Sprüngen zusätzliche Tastatur-Listener und native Medienhandler. Pfeiltasten für die Fokusbewegung frei halten.

## Zurück und Wiedergabe testen

- Übergebe bei sichtbarer Einblendung einen Callback, der sie schließt und die Ansicht neu aufbaut. Übergib danach `null`. Ein leerer Callback würde durch `PopScope` das Verlassen der Route weiter verhindern.
- Teste die Zurück-Taste und den Systemweg getrennt. Lege im Widget-Test eine zweite Route an. Rufe `tester.binding.handlePopRoute()` mit `await` auf, warte auf den Neuaufbau und prüfe, dass der Player sichtbar bleibt. Ein zweiter Aufruf muss zur vorigen Route führen.
- Sende mit `sendKeyDownEvent`, `sendKeyRepeatEvent` und `sendKeyUpEvent` dieselbe Taste und prüfe genau einen Aufruf. Bei fehlender physischer Zuordnung im Test explizit denselben `physicalKey` angeben.
- Prüfe am Player die tatsächliche Position vor und nach beiden Sprüngen, einschließlich Anfang und Ende. Weise getrennt aus, was ein Widget-Test und was eine echte Fernbedienung samt Audio bestätigt haben.
