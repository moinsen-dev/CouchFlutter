# CouchFlutter

CouchFlutter gibt Flutter-Apps einen eigenen TV-Einstieg. Du kannst dieselben Dart-Modelle auf Handy und Fernseher nutzen, eine vorhandene Karte mit der Fernbedienung auswählbar machen und den Fokus beim Blättern sehen.

![Die Beispiel-App mit sechs Städten und sichtbarem Fokus auf Bergen](docs/remote.png)

## Beispiel starten

Das Beispiel zeigt eine horizontal scrollende Reihe. Mit links und rechts wechselst du zwischen Städten. OK wählt eine Stadt aus. Play/Pause wechselt den angezeigten Zustand, Zurück hebt die Auswahl auf. Die Demo simuliert den Player und spielt keinen Ton ab.

Du brauchst Flutter und das Android SDK. Für Apple TV brauchst du zusätzlich macOS, Xcode mit tvOS, CocoaPods und [FlutterTV](https://github.com/fluttertv/flutter-tvos/blob/v3.50.2-tvos.1.13.2/doc/get-started.md). Die getestete Version ist `v3.50.2-tvos.1.13.2`. FlutterTV bringt seine eigene Flutter-Version und die tvOS-Engine mit.

```sh
git clone https://github.com/moinsen-dev/CouchFlutter.git
cd CouchFlutter/example
flutter pub get
dart run couch_flutter:setup dev.example
```

Für Android allein hängst du an den letzten Befehl `--android-only` an. Das Setup läuft einmal pro Projekt. Starte anschließend auf dem passenden Testgerät.

```sh
# Apple TV
flutter-tvos devices
flutter-tvos run -d <tvOS-ID>

# Android TV oder Fire TV mit Fire OS
flutter devices
flutter run -d <Android-ID>
```

## In ein eigenes Projekt einbauen

Lege für die TV-App ein eigenes Verzeichnis mit `pubspec.yaml` und `lib/main.dart` an. Verschiebe gemeinsam genutzte Modelle, Dienste oder Widgets in ein Dart-Paket, das beide Apps importieren können. So bleibt der TV-Build unabhängig von Kamera, Telefonie und anderen mobilen Plugins.

```yaml
dependencies:
  flutter:
    sdk: flutter
  couch_flutter:
    git:
      url: https://github.com/moinsen-dev/CouchFlutter.git
      ref: v0.1.0
```

Führe dort `flutter pub get` und anschließend `dart run couch_flutter:setup dev.example` mit deiner eigenen Organisationskennung aus. Das Werkzeug erzeugt die Plattformordner in einem temporären Verzeichnis und übernimmt nur die neuen Runner. Existiert schon ein Zielordner, bricht es vor der Erzeugung ab. Android erhält eine Leanback-Startaktivität im Querformat, Netzwerkzugriff und keine Touchscreen-Pflicht. Passe vor einer Veröffentlichung App-Name, Banner, Icons, Berechtigungen und Signatur an.

```dart
import 'package:couch_flutter/couch_flutter.dart';
import 'package:flutter/widgets.dart';

Widget bookTile(String title, VoidCallback open, VoidCallback toggle) {
  return CouchScreen(
    onPlayPause: toggle,
    child: Center(
      child: CouchButton(
        autofocus: true,
        onPressed: open,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(title),
        ),
      ),
    ),
  );
}
```

| Baustein | Verhalten |
| --- | --- |
| `CouchScreen` | Gruppiert den Fokus, reserviert standardmäßig 5 % Rand und verarbeitet Play/Pause, Vor, Zurück und optionale Rücksprünge. Ohne `onBack` übernimmt der Navigator. |
| `CouchButton` | Gibt einem passiven Widget einen Fokusrahmen. Enter, OK, Leertaste, Gamepad A und Antippen lösen dieselbe Aktion aus. `onPressed: null` deaktiviert das Ziel. |
| `CouchShelf` | Scrollt eine kleine horizontale Reihe mit der fokussierten Karte. Für große Kataloge empfiehlt sich ein eigener virtueller Listenaufbau. |
| `CouchCanvas` | Skaliert eine feste Gestaltung von 1120 × 630 Punkten proportional auf die verfügbare Fläche. Für lange Texte kannst du direkt ein flexibles Layout einsetzen. |

Mehrere Buttons gehören unter einen gemeinsamen `CouchScreen`. Das [vollständige Beispiel](example/lib/main.dart) zeigt die Tastenbelegung und einen Rücksprung.

## CouchFlutter mit einem KI-Assistenten verwenden

| Skill | Beispielauftrag |
| --- | --- |
| [TV-Projekt einrichten](skills/couch-flutter-setup/SKILL.md) | „Prüfe unsere Plugins auf tvOS-Lücken und lege die TV-App neben der Handy-App an.“ |
| [Fokus steuern](skills/couch-flutter-focus/SKILL.md) | „Nach dem Schließen des Players soll wieder die zuletzt gewählte Karte den Fokus haben.“ |
| [Fernbedienung anbinden](skills/couch-flutter-remote/SKILL.md) | „Lass Vorlauf einmal um 30 Sekunden springen und teste, dass Zurück zuerst die Einblendung schließt.“ |

Der Git-Tag `v0.1.0` enthält noch keine Skills. Mit dieser Version kannst du die Skills separat aus dem Repository holen. Führe im App-Verzeichnis für Codex diesen Befehl aus.

```sh
dart run skills@ add https://github.com/moinsen-dev/CouchFlutter.git --agent codex --all
```

Enthält deine aufgelöste Paketversion bereits den Ordner `skills/`, verwende stattdessen die mitgelieferten [Paket-Skills](https://dart.dev/tools/pub/package-skills).

```sh
dart run skills@ get --package couch_flutter --agent codex --all
```

Für Claude Code ersetze `--agent codex` durch `--agent claude`. Mit `dart run skills@ list` siehst du die installierten Skills. Öffne anschließend eine neue Sitzung im App-Verzeichnis.

## Plugins prüfen

Im Verzeichnis einer bereits aufgelösten Flutter-App oder vom Paketverzeichnis aus mit einem Pfad zur App ausführen.

```sh
dart run couch_flutter:check
dart run couch_flutter:check ../mobile --json
```

Die Prüfung liest den Laufzeitgraphen in `.dart_tool` und die Plattformangaben der Pakete. Sie überspringt reine Entwicklungsabhängigkeiten und delegierende Einträge mit `default_package`. `--strict` liefert Status 1, wenn eine iOS-Implementierung im selben Paket keine tvOS-Implementierung deklariert. Ein separates [tvOS-Plugin](https://github.com/fluttertv/plugins) kann diese Lücke bereits schließen. Prüfe deshalb die Liste und teste die tatsächlichen Funktionen im Player. Android-Einträge allein belegen keine Fernbedienbarkeit.

## Lokal prüfen

```sh
flutter pub get
flutter analyze
flutter test
dart run skills_lint@ --skills-directory skills
cd example
flutter test
```

[BSD-3-Clause](LICENSE). Die FlutterTV-Engine wird separat installiert.
