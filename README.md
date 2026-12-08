# BLOCKWORLD – Build Your Life

Ein mobiler, modularer Roblox-Rojo-Prototyp für eine gemeinsame kreative Open-World-Spielwelt.

## Aktuelle Entwicklungsphase

**Phase 1: Konzept und technische Grundlagen**

Dieses Repository enthält zunächst die Projektstruktur und die Dokumentation. Der erste funktionale Vertikal-Slice wird in kleinen, prüfbaren Schritten aufgebaut:

1. Robuster Server-/Client-Bootstrap
2. Serverseitige Spielerdaten und sichere Speicherung
3. Town Square und Spieler-Spawn
4. Ein mobiles HUD
5. Grundstücke und freigegebenes Bauen
6. Ein servervalidiertes Parkour-Minispiel
7. Aufgaben, Inventar und Sammlung
8. Tests und Stabilisierung

## Projektstruktur

```text
BlockWorld/
├── default.project.json
├── README.md
└── src/
    ├── shared/
    │   └── Config.lua
    ├── server/
    │   ├── Bootstrap.server.lua
    │   └── Services/
    │       └── PlayerDataService.lua
    └── client/
        └── Main.client.lua
```

## Architekturprinzipien

- Wichtige Spielwerte werden serverseitig geführt.
- Spielgeld, Inventare und Grundstücksbesitz werden nicht vom Client vergeben.
- RemoteEvents sind Vorschläge des Clients und werden vom Server validiert.
- Keine kostenpflichtigen Zufallsbelohnungen.
- Der Kern des Spiels bleibt vollständig ohne Robux spielbar.
- Keine Pay-to-Win-Mechaniken.
- Kaufabrechnung erfolgt erst in einer späteren, separaten Phase.

## Erste Entwicklungsziele

- Ein kompakter öffentlicher Stadtplatz
- Spielgeld und Spielerlevel
- Startgrundstück pro Spieler
- Platzieren und Entfernen eines freigegebenen Bauobjekts
- Einfaches Parkour-Minispiel mit serverseitiger Belohnungsprüfung
- Touch-, Maus-, Tastatur- und Gamepad-freundliche Oberfläche

## Nicht Teil des ersten Commits

Noch nicht enthalten sind:

- Produktionsreife DataStore-Sicherung
- Gamepasses und Developer Products
- Premium-Vorteile
- Fahrzeuge und Haustiere
- Mehrere Viertel
- Saisonale Events
- Weitere Minispiele

## Entwicklungsstatus

Der Stand ist ein Prototyp- und Dokumentationsgrundgerüst, kein getestetes oder veröffentlichtes Spiel. Neue Systeme werden erst committed, nachdem Implementierung und Studio-Testplan festgelegt sind.
