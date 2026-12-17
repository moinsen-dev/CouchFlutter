---
name: couch-flutter-setup
description: CouchFlutter für Apple TV, Android TV oder Fire TV einrichten und native Plugins auf tvOS-Lücken prüfen. Für neue TV-Projekte, vorhandene Runner oder die Portierung einer Flutter-App.
---

# TV-Projekt einrichten

## Zielverzeichnis wählen

Ermittle die gewünschten Plattformen, die Organisationskennung und den Ort der TV-App. Prüfe deren `pubspec.yaml`, `lib/main.dart` und Plattformordner. Die folgenden Befehle laufen im Verzeichnis der TV-App mit der Abhängigkeit `couch_flutter`.

- Für eine Handy-App einen separaten TV-Einstieg anlegen. Gemeinsame Modelle und Dienste aus einem Dart-Paket importieren. Die mobilen Runner und deren Manifest beibehalten.
- Für ein neues Projekt genügen zunächst eine Flutter-Pubspec mit gültigem Paketnamen und eine Dart-Einstiegsdatei. Ein normales `flutter create` kann bereits den Zielordner `android` belegen.
- Bei vorhandenen Runnern direkt die Plugins prüfen. Fehlt nur ein Runner, erzeuge die Referenz in einem leeren separaten Projekt mit demselben Paketnamen und vergleiche die Plattformdateien. Übernimm nur die benötigten Änderungen. Das Setup verweigert vorhandene Ziele einschließlich Symlinks mit Status 73.

## Runner einmalig erzeugen

Führe `flutter pub get` aus. Ersetze `dev.example` durch die Organisationskennung des Projekts. Wähle genau einen Aufruf.

| Ziel | Befehl |
| --- | --- |
| Android TV oder Fire TV mit Fire OS | `dart run couch_flutter:setup dev.example --android-only` |
| Apple TV und Android TV | `dart run couch_flutter:setup dev.example` |

Für das zweite Ziel muss `flutter-tvos` im Suchpfad liegen. Zum Ausführen auf Apple TV brauchst du macOS, Xcode mit tvOS und CocoaPods. Die [FlutterTV-Anleitung](https://github.com/fluttertv/flutter-tvos/blob/v3.50.2-tvos.1.13.2/doc/get-started.md) beschreibt die mit CouchFlutter 0.1.0 erprobte Version.

Prüfe im Android-Manifest die Kategorie `LEANBACK_LAUNCHER`, Querformat und optionalen Touchscreen. Kontrolliere beim gemeinsamen Setup zusätzlich den Ordner `tvos`. App-Name, Banner, Icons und Signatur bleiben projektspezifisch.

## Pluginbericht einordnen

1. Führe `dart run couch_flutter:check --json` aus. Für eine andere aufgelöste App gib deren Verzeichnis vor `--json` an. Bei Status 65 prüfe zuerst das Ziel und führe dort `flutter pub get` aus.
2. Vergleiche `iosWithoutTvos` mit `tvos` und den tatsächlich verwendeten Funktionen. Der Bericht erfasst Laufzeitabhängigkeiten und überspringt delegierende Plattformangaben mit `default_package`. Ein separates tvOS-Paket kann eine Lücke schließen. Mit `--strict` ergibt eine nicht leere Liste `iosWithoutTvos` Status 1.
3. Prüfe betroffene Funktionen wie Ton oder Anmeldung auf der Zielplattform. Ein Eintrag in `android` sagt nichts über die Bedienbarkeit per Fernbedienung aus. Berichte getrennt, welche Plugins deklariert sind und welche Funktionen du ausgeführt hast.
