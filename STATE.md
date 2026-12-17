# CouchFlutter

## Übergabe · 17. Dezember 2026 · Paket-Skills

1. [x] Dart MCP 1.2.2 lokal für Codex registriert und die Bibliothek über den Server fehlerfrei analysiert.
2. [x] Drei [Paket-Skills](README.md#couchflutter-mit-einem-ki-assistenten-verwenden) hinzugefügt. Dart- und Codex-Prüfung, Flutter-Analyse, acht Pakettests und ein Beispieltest bestanden.
3. [x] Separate Test-App mit lokaler Paketabhängigkeit verwendet. Codex erkennt alle drei Skills. Android- und tvOS-Runner erzeugt, Pluginbericht geprüft und beide Codebeispiele gemeinsam in zwei Widget-Tests ausgeführt. Keine erneute Geräteprüfung.

Der bestehende Tag `v0.1.0` bleibt unverändert. Bis zur nächsten Paketversion sind die Skills separat über Git verfügbar.

## Übergabe · 17. Dezember 2026

1. [x] Eigenständiges Flutter-Paket, Beispiel und Kommandozeilenwerkzeuge unter BSD-3-Clause.
2. [x] Acht Pakettests, ein Beispieltest und Codeanalyse bestanden. Das Setup lehnt vorhandene Zielordner ab.
3. [x] Fernbedienung in einem externen Audioplayer auf tvOS-Simulator und Android-TV-Emulator geprüft. Der unsignierte tvOS-Release-Build lief durch.
4. [x] Apple TV 4K mit Siri Remote und einem externen Audioplayer getestet. Klarer Ton, Play/Pause und Sprung um 30 Sekunden vor Ort bestätigt.
5. [x] Fire TV Cube mit 32-Bit-ARM und echter Fernbedienung getestet. Klarer Ton, Play/Pause und Sprung um 30 Sekunden vor Ort bestätigt.
6. [ ] Tests mit weiteren unabhängigen Apps stehen aus.

Die [Anleitung](README.md) nennt die getestete FlutterTV-Version. Generierte Plattformordner und projektspezifische Medien gehören in die jeweilige App.
