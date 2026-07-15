# Waddle Together

Cosy 3D-Spiel in **Godot 4.4+ (GDScript)**: Eine Enten-Mama zieht ihre Küken auf; gemeinsam suchen sie Futter und erleben kleine, druckfreie Abenteuer. Desktop-Plattform, Low-Poly, freie CC0-Assets.

## Wichtigste Regel

**Lies zuerst [GAME_PLAN.md](GAME_PLAN.md)** — dort stehen Spieldesign, komplette Architektur (Node-Bäume, Skript-Patterns, Signal-Bus), Asset-Quellen mit Fallback-Regeln, Meilensteine M0–M5 mit Definition of Done und eine Godot-4-Pitfall-Liste.

## Arbeitsweise

- Meilensteine aus GAME_PLAN.md Teil C **strikt der Reihe nach** abarbeiten.
- Nach jedem Meilenstein: Spiel starten und jeden DoD-Punkt im laufenden Spiel verifizieren, bevor der nächste Meilenstein beginnt.
- Ordnerstruktur aus GAME_PLAN.md §1.1 einhalten; Szene + Skript ko-lokiert; Fremd-Assets nur unter `assets/`.
- Kommunikation zwischen Systemen ausschließlich über den `Events`-Signal-Bus (Autoload); Zahlen/Zustand nur in `GameState`.
- Cosy-Ton wahren: keine Fail-States, kein Tod, kein Hunger-Meter, kein Screenshake.
- Was in GAME_PLAN.md als „Post-Prototyp" markiert ist, wird nicht umgesetzt. Bei Unklarheiten nachfragen statt Scope erweitern.
