---
name: couch-flutter-focus
description: CouchFlutter-Fokus mit Pfeiltasten steuern, Karten in CouchShelf erreichbar machen und nach einem Rücksprung den Fokus wiederherstellen. Für CouchButton, D-Pad und TV-Layouts.
---

# Fokus in einer TV-Ansicht führen

Zeichne den kürzesten Tastenweg vom Einstieg zur gewünschten Karte nach. Unterscheide die gerade fokussierte Karte von der zuletzt bestätigten Auswahl. Beim Blättern darf die App keinen Titel öffnen.

## Karten einbinden

Setze einen gemeinsamen `CouchScreen` in die Route. Er reserviert standardmäßig an jeder Kante mindestens 5 % der jeweiligen Bildschirmdimension. Verwende darunter für eine kleine Reihe beispielsweise diese Funktion.

```dart
import 'package:couch_flutter/couch_flutter.dart';
import 'package:flutter/widgets.dart';

Widget titles(List<String> names, int? disabled, ValueChanged<int> open) {
  final first = Iterable<int>.generate(names.length).where((i) => i != disabled).firstOrNull;
  return CouchShelf(
    children: [
      for (final (i, name) in names.indexed)
        CouchButton(
          autofocus: i == first,
          onPressed: i == disabled ? null : () => open(i),
          child: SizedBox(width: 280, height: 100, child: Text(name)),
        ),
    ],
  );
}
```

- Gib nur einem aktiven Ziel im Fokusbereich `autofocus`. Bei leeren oder vollständig gesperrten Reihen eine erreichbare Alternative vorsehen. Bei mehreren Reihen den Einstieg zentral festlegen.
- Verwende passive Inhalte im `CouchButton`. Verschachtelte Schaltflächen konkurrieren um Fokus und OK. Bei reinen Bildern ein lokalisiertes `label` setzen. Es ersetzt die Semantik des Kindes.
- `CouchButton` scrollt sich bei Fokusgewinn nach dem Frame selbst ins Bild. Prüfe bei abgeschnittenen Karten zuerst Platz, Beschnitt und Scrollbereich. `CouchShelf` baut alle Kinder auf. Für große Bestände eine virtuelle Liste verwenden.
- `CouchCanvas` skaliert standardmäßig 1120 × 630 Punkte in eine begrenzte Fläche. Für variable Textlängen ein flexibles Layout wählen.

## Rückweg prüfen

Kontrolliere zuerst die normale Fokuswiederherstellung des Navigators. Geht der Fokus beim Neuaufbau verloren, halte den `FocusNode` im State, übergib ihn per `focusNode` und entsorge ihn in `dispose`. Ordne ihn bei sortierbaren Listen einer stabilen Objekt-ID zu. Fordere nach der Rückkehr den Fokus erst an, wenn das Ziel wieder eingebunden und aktiv ist. Ist es verschwunden, wähle den nächsten verfügbaren Eintrag.

Teste in einer schmalen Ansicht mit fünf Karten und gesperrtem Index 1. Sende nach dem Aufbau `arrowRight`, warte mit `pumpAndSettle()` auf das Scrollen und prüfe die Grenzen der dritten Karte. Erst `select` darf Index 2 öffnen. Gehe zurück und bestätige erneut, ohne vorher eine Pfeiltaste zu drücken. Prüfe auch den Weg zur ersten und letzten Karte.
