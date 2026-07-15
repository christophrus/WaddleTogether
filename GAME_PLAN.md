# Waddle Together — Game-Design & Implementierungsplan

> **Übergabe-Dokument.** Dieses Dokument ist die vollständige Arbeitsgrundlage für die Implementierung.
> Zielgruppe: ein KI-Coding-Agent (oder menschlicher Entwickler), der das Spiel von Null aufbaut.
> Engine: **Godot 4.4+ stable**, Sprache: **GDScript**, Plattform: **Desktop (Windows/Linux/Mac)**.

---

## Teil A — Spielidee & Design

### Vision

**Waddle Together** ist ein gemütliches 3D-Spiel über eine Enten-Mama, die ihre vier Küken aufzieht. Gemeinsam watschelt die Familie im Gänsemarsch über eine sonnige Wiese und durch einen Teich, sucht Futter und erlebt dabei kleine, druckfreie Abenteuer.

**Ton:** entspannt, warm, liebevoll. **Keine Fail-States, kein Tod, keine Gewalt, kein Zeitdruck.** Das „Schlimmste", was passieren kann: Ein Küken lässt sich ablenken, trödelt und verläuft sich — und will von Mama wiedergefunden werden.

### Core Loop (Prototyp)

1. Als Enten-Mama mit 4 Küken im Gänsemarsch durch Wiese & Teich watscheln/schwimmen
2. Futter entdecken: Käfer, Samen (Land), Wasserpflanzen (Teich)
3. Picken & fressen — mit sattem, befriedigendem Feedback (Pop, Partikel, Sound, Zähler-Bounce)
4. Unterwegs: Küken lässt sich ablenken / verläuft sich → per Quaken zurückrufen oder suchen (Piepsen weist den Weg)
5. Tagesziel erreicht (z. B. 10 Futter) → sanftes Panel „Die Familie ist satt und glücklich 🌙" → „Nächster Tag" resettet den Loop

### Abenteuer-Vignetten

**Im Prototyp:**
- Ein Küken wird von einem Schmetterling oder glitzernden Kiesel abgelenkt, verlässt die Reihe, pickt/staunt ein paar Sekunden — und findet meist von allein zurück.
- Trödelt es zu lange, gilt es als „verloren": Es setzt sich hin und piepst (3D-Audio — man kann es *hören* und so finden). Das HUD zeigt sanft „🐤 3/4". Mama geht zurück oder quakt — das Küken rennt freudig zu ihr und hüpft beim Einreihen.

**Post-Prototyp-Roadmap (NICHT im Prototyp umsetzen, nur als Ausblick):**
- Regenschauer: Familie stellt sich unter ein großes Blatt, Regen-Ambience
- Ein neues Gebiet hinter dem Bach (Brücke/Furt freischalten)
- Küken wachsen über mehrere Tage sichtbar
- Tag-Nacht-Zyklus mit Nest-/Schlafenszeit (Küken kuscheln sich ins Nest)
- Ein scheuer Frosch-Freund, der sich mit Geduld anfüttern lässt

### Design-Leitplanken

- **Zähler statt Druck:** Futter-Counter ist reine positive Verstärkung. **Kein Hunger-Meter im Prototyp** — Meter erzeugen Druck und widersprechen dem Cosy-Ton.
- **Charme durch Imperfektion:** Küken folgen leicht seitlich versetzt, mit individueller Reaktionsverzögerung und Tempo-Streuung. Perfekte Linien wirken roboterhaft.
- **Audio-First-Feedback:** Quaken, Piepsen, Platschen, Knuspern — Sound trägt mehr Charme als jede Grafik.
- **Kein Screenshake.** Cosy heißt ruhig.

---

## Teil B — Technischer Plan

### 0. Asset-Empfehlungen (CC0 / frei)

| Bedarf | Quelle | Hinweise |
|---|---|---|
| Animierte Vogelfigur (Mama + Küken) | **Quaternius — „Ultimate Animated Animals"** (quaternius.com, CC0) | Großes animiertes Low-Poly-Tierset (GLB/FBX mit Animationen). Falls keine Ente enthalten: Huhn/Gans-Typ mit Recolor (braun = Mama, gelb = Küken) liest sich als Ente. |
| Alternative | **poly.pizza** (Suche „duck", Filter CC0) | Mehrere Low-Poly-Enten; viele statisch → mit prozeduraler Animation kombinieren (s. §2). |
| Alternative Charaktere | **KayKit / Kay Lousberg** (kaylousberg.itch.io, CC0) | Geriggt/animiert, stilistisch kohärent. |
| Umgebung (Bäume, Steine, Gras, Seerosen) | **Kenney — Nature Kit** (kenney.nl, CC0) | ~330 Low-Poly-Naturmodelle. |
| Futter-Props | **Kenney — Food Kit** (CC0) | Käfer notfalls selbst: 2 kleine Kugeln + Flügel-Quad. |
| UI | **Kenney — UI Pack** + **Interface Sounds** (CC0) | |
| SFX (Quaken, Platschen, Piepsen) | **freesound.org** (Filter CC0), **Kenney Audio** | Lizenz pro Datei prüfen. |
| Himmel/Licht | **Poly Haven HDRI** (CC0) oder Godots ProceduralSkyMaterial | Eine warme „Golden Hour"-HDRI trägt die ganze Stimmung. |
| Font | Google Fonts „Fredoka" oder „Baloo 2" (OFL) | Rund = cosy. |

**⚠️ Fallback-Regel:** Wird binnen ~15 Minuten Suche kein animiertes Enten-GLB gefunden → animiertes Quaternius-Huhn mit Material-Override umfärben (Mama) + statisches Low-Poly-Küken mit prozeduraler Animation. Die Architektur unten unterstützt beides. **Niemals an der Asset-Suche blockieren.**

### 1. Projekt-Setup

#### 1.1 Ordnerstruktur

Szene + Skript ko-lokiert (Godot-Best-Practice); Fremd-Assets in `assets/` quarantänisiert, nie von Hand editieren.

```
res://
├── project.godot
├── assets/                      # NUR Fremd-Assets
│   ├── models/ (duck/, duckling/, nature/, food/)
│   ├── textures/
│   ├── audio/ (sfx/ *.wav, music/ *.ogg)
│   ├── fonts/
│   └── hdri/
├── autoload/
│   ├── game_state.gd
│   └── events.gd
├── scenes/
│   ├── main/    (main.tscn/.gd, world.tscn/.gd, day_cycle.gd [Stub])
│   ├── duck/    (mama_duck.tscn/.gd, duck_trail.gd, duckling.tscn/.gd, camera_rig.tscn/.gd)
│   ├── environment/ (water_body.tscn/.gd, distraction_point.tscn/.gd)
│   ├── food/    (food_item.tscn/.gd, food_spawner.tscn/.gd)
│   └── ui/      (hud.tscn/.gd, pause_menu.tscn/.gd)
├── resources/
│   ├── food_type.gd             # class_name FoodType extends Resource
│   └── food/ (bug.tres, seed.tres, water_plant.tres)
└── shaders/
    └── water.gdshader
```

#### 1.2 Projekteinstellungen (in M0 setzen)

- **Renderer: Forward+.** Nötig für `hint_depth_texture` (Wasser-Schaum), SSAO, weiche Schatten. Desktop-only → keine Kompromisse nötig.
- Fenster 1920×1080, Stretch `canvas_items`, Aspect `expand`.
- **Jolt Physics** aktivieren (`physics/3d/physics_engine`, in 4.4+ eingebaut) — deutlich besseres CharacterBody3D-Verhalten auf unebenem Terrain.
- **Physics Interpolation an** (`physics/common/physics_interpolation = true`), Ticks 60.
- MSAA 3D = 2×. Gespeichertes `default_env.tres`: Sky, warmes Ambient, subtiles SSAO + Glow.
- **Physics-Layer benennen:** `1: world`, `2: player`, `3: ducklings`, `4: water`, `5: food`, `6: interaction`.
  **Wichtig:** Küken kollidieren NUR mit `world` — nicht untereinander, nicht mit Mama (sonst Knäuel bei jedem Stopp).
- **Input Map** (alles vorab, Tastatur UND Gamepad pro Action):

| Action | Tastatur | Gamepad |
|---|---|---|
| `move_forward/back/left/right` | WASD | Linker Stick (Achsen) |
| `peck` | E / Linke Maustaste | A / Kreuz |
| `quack` (Küken rufen) | Q / Leertaste | B / Kreis |
| `camera_left/right/up/down` | (Maus in Code) | Rechter Stick |
| `pause` | Esc | Start |

Bewegung via `Input.get_vector("move_left","move_right","move_forward","move_back")` — korrekte Deadzones für Gamepads inklusive.

### 2. Kernsysteme

#### 2.1 Autoloads (in dieser Reihenfolge registrieren)

**`Events` (`autoload/events.gd`)** — reiner Signal-Bus, null Logik:

```gdscript
extends Node
signal food_eaten(food_type: FoodType, eater: Node3D)
signal duckling_distracted(duckling: Node3D)
signal duckling_lost(duckling: Node3D)
signal duckling_found(duckling: Node3D)
signal mama_quacked(position: Vector3)
signal water_entered(body: Node3D)
signal water_exited(body: Node3D)
signal session_goal_reached
```

**`GameState` (`autoload/game_state.gd`)** — leicht, erweiterbar:

```gdscript
extends Node
var food_collected: int = 0
var ducklings: Array[Node3D] = []       # bei Spawn registriert
var session_goal: int = 10

func _ready() -> void:
    Events.food_eaten.connect(_on_food_eaten)

func _on_food_eaten(_type: FoodType, _eater: Node3D) -> void:
    food_collected += 1
    if food_collected >= session_goal:
        Events.session_goal_reached.emit()
```

**Regel:** Gameplay-Nodes kommunizieren ausschließlich über `Events`; nur `GameState` hält persistente Zahlen. Das skaliert später zu Save/Load, Unlocks, Tageszählern — ohne Szenen umzuverdrahten.

#### 2.2 Mama-Ente (Player Controller)

**Szenenbaum `mama_duck.tscn`:**

```
MamaDuck (CharacterBody3D)  [mama_duck.gd, layer=player, mask=world|water]
├── CollisionShape3D            # SphereShape3D — gleitet am besten über Bodenwellen
├── ModelRoot (Node3D)          # dreht in Bewegungsrichtung
│   └── DuckModel (GLB-Instanz)
├── AnimationTree               # anim_player → AnimationPlayer IM GLB
├── PeckArea (Area3D)           # kleine Kugel ~0.6 m vorm Schnabel, mask=food
├── GroundRay (RayCast3D)       # 2 m nach unten, mask=world (Wassertiefen-Check)
├── QuackAudio / SplashAudio (AudioStreamPlayer3D)
└── EatParticles (GPUParticles3D, one_shot)
```

Kamera-Rig als **eigene Szene, Geschwister-Node in `world.tscn`** — Enten-Rotation darf nie in die Kamera vererben.

**Bewegung (`mama_duck.gd`), Kern-Pattern:**

```gdscript
extends CharacterBody3D

enum MoveMode { WADDLE, SWIM }
var move_mode := MoveMode.WADDLE
var water_surface_y := 0.0
var in_water_area := false

@export var waddle_speed := 3.0
@export var swim_speed := 2.2
@export var accel := 10.0
@export var turn_speed := 8.0
@export var swim_depth := 0.15      # wie tief der Körper im Wasser sitzt
@export var wade_depth := 0.35      # tiefer als das unter der Oberfläche → SWIM

@onready var model: Node3D = $ModelRoot
var camera_rig: Node3D               # von world.gd injiziert

func _physics_process(delta: float) -> void:
    var input := Input.get_vector("move_left","move_right","move_forward","move_back")
    var dir := (camera_rig.global_transform.basis * Vector3(input.x, 0, input.y))
    dir.y = 0.0
    dir = dir.normalized() * input.length()

    _update_move_mode()
    var speed := swim_speed if move_mode == MoveMode.SWIM else waddle_speed
    velocity.x = move_toward(velocity.x, dir.x * speed, accel * delta)
    velocity.z = move_toward(velocity.z, dir.z * speed, accel * delta)

    if move_mode == MoveMode.SWIM:
        # Feder auf Schwimmhöhe — keine Gravitation im Wasser
        velocity.y = ((water_surface_y - swim_depth) - global_position.y) * 6.0
    else:
        velocity.y -= 20.0 * delta   # knackige Gravitation fühlt sich besser an als 9.8

    move_and_slide()

    if dir.length_squared() > 0.001:
        model.rotation.y = lerp_angle(model.rotation.y, atan2(dir.x, dir.z), turn_speed * delta)
    _update_animation()
```

**Wasser-Übergang — hybride Erkennung:**
1. Der Teich (`WaterBody`) hat eine `Area3D` (layer=water); bei `body_entered/exited` setzt sie `in_water_area` und übergibt `water_surface_y`.
2. Solange `in_water_area`: `GroundRay` prüft die Tiefe — liegt der Boden mehr als `wade_depth` unter der Oberfläche → `SWIM`, sonst `WADDLE` (Waten am Ufer). Ergebnis: nahtloses Reingehen → Aufschwimmen, ohne Kanten:

```gdscript
func _update_move_mode() -> void:
    var new_mode := MoveMode.WADDLE
    if in_water_area and $GroundRay.is_colliding():
        if water_surface_y - $GroundRay.get_collision_point().y > wade_depth:
            new_mode = MoveMode.SWIM
    elif in_water_area and not $GroundRay.is_colliding():
        new_mode = MoveMode.SWIM
    if new_mode != move_mode:
        move_mode = new_mode
        if move_mode == MoveMode.SWIM: $SplashAudio.play()
```

**Kamera-Rig (`camera_rig.tscn`):**

```
CameraRig (Node3D)      [Yaw]
└── Pitch (Node3D)      [Pitch, geklemmt -60°..+10°]
    └── SpringArm3D      # Länge 5.0, Maske NUR world, margin 0.25
        └── Camera3D     # FOV ~55
```

Position pro Frame: `global_position.lerp(target.global_position + Vector3(0, 1, 0), follow_speed * delta)`. Maus via `Input.MOUSE_MODE_CAPTURED`. **SpringArm muss die Ente ausschließen** (Maske=world), sonst Jitter.

**Animation:** `AnimationTree`, Root = BlendTree: `Locomotion` (StateMachine: Idle/Walk/Swim, per `playback.travel()` im Skript) + `PeckShot` (`AnimationNodeOneShot` darübergelegt).

```gdscript
func peck() -> void:
    anim_tree["parameters/PeckShot/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
    await get_tree().create_timer(0.25).timeout   # Schnabel-unten-Moment
    if not is_inside_tree(): return
    _try_eat()
```

Fehlt eine Peck-Animation im Modell: faken — `ModelRoot` per Tween 30° nach vorn nicken und zurück (0,4 s).

**Prozedurales Watschel-Rollen (Pflicht ab M1, auch bei animierten Modellen):**
`model.rotation.z = sin(waddle_phase) * 0.08` mit `waddle_phase += velocity.length() * 4.0 * delta`.
Diese eine Zeile ist 50 % des Charmes.

**Quaken:** `quack`-Action → Sound, Squash-&-Stretch-Tween aufs Modell, `Events.mama_quacked.emit(global_position)`.

#### 2.3 Küken-Folge-KI — Breadcrumb-Trail

**Entscheidung: Pfad-Historie („Breadcrumbs") statt Offset-Kette oder Boids.**
Begründung: Offset-Ketten akkumulieren Lag und schneiden Kurven (Küken laufen durch Hindernisse, die Mama umging). Boids ergeben einen Klumpen, keine Reihe. Breadcrumbs lassen jedes Küken Mamas *tatsächlichen Pfad* mit Bogenlängen-Abstand nachlaufen — exakt der echte Entenmarsch, O(n) trivial, und Kurven erzeugen gratis das entzückende „die Reihe schwingt um die Ecke". Imperfektion wird dann *gezielt* hinzugefügt (kontrollierbar) statt als unkontrollierter Lag zu entstehen.

**`duck_trail.gd`** — gehört Mama, wird in ihrem `_physics_process` gefüttert:

```gdscript
class_name DuckTrail
extends RefCounted

const POINT_SPACING := 0.25         # alle 25 cm ein Krümel
var points: Array[Vector3] = []     # Ringpuffer, neuester hinten
var max_points := 240               # 60 m Trail — reicht locker

func record(pos: Vector3) -> void:
    if points.is_empty() or points[-1].distance_to(pos) >= POINT_SPACING:
        points.append(pos)
        if points.size() > max_points:
            points.pop_front()

func sample_behind(dist: float) -> Vector3:
    if points.is_empty(): return Vector3.ZERO
    var acc := 0.0
    for i in range(points.size() - 1, 0, -1):
        var seg := points[i].distance_to(points[i - 1])
        if acc + seg >= dist:
            return points[i].lerp(points[i - 1], (dist - acc) / seg)
        acc += seg
    return points[0]
```

**Küken (`duckling.tscn`):** `CharacterBody3D` (layer=ducklings, mask=world|water) + kleine Kugel-Collision + ModelRoot + `NoticeArea` (Area3D, r≈2 m, mask=interaction|food) + `PeepAudio` (3D).

**State-Machine (`duckling.gd`)** — schlichtes enum + match, kein Framework nötig:

```gdscript
enum State { FOLLOWING, DISTRACTED, FEEDING, LOST, RETURNING }
var state := State.FOLLOWING
@export var follow_index := 0                      # von world.gd gesetzt
@export var line_spacing := 0.8                    # Meter Trail pro Küken
var lateral_offset := randf_range(-0.25, 0.25)     # Imperfektion 1
var reaction_delay := randf_range(0.0, 0.2)        # Imperfektion 2
var speed_jitter := randf_range(0.9, 1.1)          # Imperfektion 3
```

- **FOLLOWING:** Ziel = `mama.trail.sample_behind((follow_index + 1) * line_spacing)`, lateral um `lateral_offset` versetzt + langsames Sinus-Wandern. Tempo **1,3× Mama** (sonst hängen sie ewig hinterher), **Deadzone 0,3 m** (sonst Zitter-Orbit). Gleiche WADDLE/SWIM-Logik wie Mama.
- **DISTRACTED:** `DistractionPoint` (Area3D, layer=interaction — Schmetterling mit Loop-Tween-Pfad, glitzernder Kiesel) würfelt bei NoticeArea-Overlap; Küken verlässt die Reihe, pickt/staunt 3–6 s → RETURNING. `Events.duckling_distracted` emitten.
- **LOST:** Distanz zu Mama > 12 m während DISTRACTED → LOST. Küken sitzt, piepst auf Timer (3D-Audio = per Ohr auffindbar). `Events.duckling_lost` → HUD zeigt sanftes „!" / Offscreen-Pfeil. **Kein Timer, kein Fail-State — Mama läuft einfach zurück oder quakt.**
- **RETURNING:** Trigger = Mama in 6 m Nähe ODER `Events.mama_quacked` in Hörweite 15 m. Beeline direkt zu Mama (wirkt eifrig & niedlich); in 2 m am Trail-Slot → FOLLOWING, `Events.duckling_found`, Freuden-Piep + kleiner Hüpfer (Tween auf `ModelRoot.position.y`).
- **FEEDING (optional, verschiebbar):** Futter in NoticeArea + Mama steht → picken, zurück zu FOLLOWING. Reiner Charme, nicht Core Loop.

Spawn: `world.gd` instanziert 4 Küken, setzt `follow_index` + `mama`-Referenz, registriert in `GameState.ducklings`.

#### 2.4 Futter / Foraging

**`FoodType` Resource (`resources/food_type.gd`)** — datengetrieben, neues Futter = neue `.tres`, null Code:

```gdscript
class_name FoodType
extends Resource
@export var display_name := "Bug"
@export var mesh: Mesh
@export var points := 1
@export var eat_sound: AudioStream
@export var particle_color := Color.YELLOW_GREEN
@export var water_only := false
```

**`food_item.tscn`:** `Area3D` (layer=food, `monitorable=true`, `monitoring=false`) + Kugel-Collision r≈0.3 + MeshInstance3D (Mesh aus FoodType) + Idle-Bob-Loop-Tween.

```gdscript
# food_item.gd
class_name FoodItem
extends Area3D
@export var food_type: FoodType
signal consumed(item: FoodItem)

func consume(eater: Node3D) -> void:
    Events.food_eaten.emit(food_type, eater)
    consumed.emit(self)
    set_deferred("monitorable", false)   # verhindert Doppel-Fressen
    var tw := create_tween()
    tw.tween_property(self, "scale", Vector3.ZERO, 0.15)\
      .set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
    tw.tween_callback(queue_free)
```

**Fress-Check (Mama, `_try_eat` nach Peck-Delay):** `PeckArea.get_overlapping_areas()` → nächstgelegenes Item → `consume(self)` → `EatParticles.restart()` + Sound.

**`food_spawner.tscn`:** Node3D mit `Marker3D`-Kindern als Slots (~12 Stück handplatziert um Wiese + Teich), `@export food_type`, `max_active := 5`, `respawn_delay := 8.0`. Bei `consumed` → Timer → Respawn an zufälligem freien Slot.

**Feedback-Stack pro Fressen (das IST das Game-Feel — komplett umsetzen):**
Pop-Scale-Tween → GPUParticles-Burst (6–10 Quads in `particle_color`) → Knusper-SFX mit `pitch_scale = randf_range(0.9, 1.1)` → HUD-Counter mit Scale-Bounce. HUD lauscht auf `Events.food_eaten`, pollt nie.

**HUD im Prototyp:** nur Futter-Zähler + Küken-Zähler („🐤 4/4"). Kein Hunger-Meter.

#### 2.5 Wasser

**`water_body.tscn`:** `WaterMesh` (PlaneMesh 30×30, subdividiert 60×60, Material = `water.gdshader`) + `SwimArea` (Area3D, layer=water, BoxShape bis zur Oberfläche).

`water_body.gd`: bei `body_entered(body)` → `if body.has_method("set_water_context"): body.set_water_context(true, WaterMesh.global_position.y)`; bei Exit umgekehrt. (Duck-Typing — funktioniert für Mama und Küken ohne Casts. Pun intended.)

**Warum Area3D statt globaler Y-Höhe:** Der Teich ist lokal, kein Meeresspiegel; Enter/Exit-Events liefern gratis Platscher-Momente; und ein zweiter Teich auf anderer Höhe funktioniert später einfach.

**`shaders/water.gdshader`** — kompaktes Stylized Water (Forward+):

```glsl
shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back;

uniform vec3 shallow_color: source_color = vec3(0.35, 0.75, 0.75);
uniform vec3 deep_color: source_color = vec3(0.10, 0.35, 0.50);
uniform float wave_height = 0.06;
uniform float foam_depth = 0.35;
uniform sampler2D depth_texture: hint_depth_texture, filter_linear;

void vertex() {
    float w = sin(VERTEX.x * 1.7 + TIME * 1.1) * cos(VERTEX.z * 1.3 + TIME * 0.9)
            + 0.5 * sin(VERTEX.x * 3.1 - TIME * 1.6);
    VERTEX.y += w * wave_height;
}

void fragment() {
    float depth_raw = texture(depth_texture, SCREEN_UV).r;
    vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth_raw, 1.0);
    view.xyz /= view.w;
    float water_depth = VERTEX.z - view.z;
    float depth_t = clamp(water_depth / 2.0, 0.0, 1.0);
    vec3 col = mix(shallow_color, deep_color, depth_t);
    float foam = 1.0 - smoothstep(0.0, foam_depth, water_depth);
    col = mix(col, vec3(1.0), foam * 0.8);
    ALBEDO = col;
    ALPHA = mix(0.75, 0.92, depth_t);
    ROUGHNESS = 0.1; SPECULAR = 0.6;
}
```

Der Tiefen-Differenz-Schaum umrandet automatisch Ufer, Seerosen und die Enten — enormer Charme für ~30 Zeilen. **Buoyancy im Character (Feder auf `water_surface_y`), NICHT über Physik** — CharacterBody3D ignoriert Area3D-Buoyancy ohnehin; `+ sin(TIME) * 0.03` aufs Ziel ergibt ein hübsches Bobben.

#### 2.6 Licht & Session-Struktur — bewusst minimal

**Im Prototyp:** Fixe „ewige goldene Stunde" — eine warme `DirectionalLight3D` (~30° Elevation, weiche Schatten) + `WorldEnvironment` (ProceduralSky oder HDRI, warmes Ambient, subtiles Glow + SSAO, zarter Volumen-Nebel 0.01). Session-Ziel als einzige Struktur: `session_goal` Futter → Panel → „Weiterspielen / Nächster Tag".

**Scaffolden, aber deaktiviert lassen:** `scenes/main/day_cycle.gd` als Stub (`@export var day_length_minutes := 10.0`, rotiert Licht, lerpt Sky). Tag-Nacht ist das naheliegendste Post-Prototyp-Feature; der Stub macht daraus einen Ein-Tages-Task statt Refactoring.

#### 2.7 Main-Szene

`main.tscn`: `Main (Node)` → `World` (Instanz), `HUD` (CanvasLayer), `PauseMenu` (versteckt, `process_mode = WHEN_PAUSED`). `main.gd`: Pause-Toggle + Session-End-Panel. `world.gd` = Composition Root: spawnt und injiziert Abhängigkeiten (Kamera→Mama, Mama→Küken), sodass jede Szene einzeln per F6 startbar bleibt (mit Null-Checks).

---

## Teil C — Meilensteine mit Definition of Done

Strikt der Reihe nach. **Nach jedem Meilenstein: Spiel starten und DoD im laufenden Spiel verifizieren, bevor der nächste beginnt.**

### M0 — Projekt-Setup (½ Tag)
Projekt anlegen (Forward+), Ordnerbaum, Input Map, Physics-Layer, Jolt, `default_env.tres`, Autoloads registriert, `main.tscn` mit PlaneMesh-Boden + Licht. Asset-Packs herunterladen & importieren; Duck-GLB öffnen, Animationen im Import-Preview prüfen.
**DoD:** F5 zeigt beleuchteten Boden; `GameState` aus jedem Skript erreichbar; Duck-Animationen im Import-Preview sichtbar; keine Import-Fehler im Output.

### M1 — Mama bewegt sich (1–2 Tage)
`mama_duck.tscn` + `camera_rig.tscn`: kamera-relative Bewegung auf Test-Terrain mit Hügeln, Modell dreht in Laufrichtung, Idle/Walk via AnimationTree, prozedurales Watschel-Rollen, Peck-OneShot, Quak-SFX + Squash-Tween.
**DoD:** Ente fährt sich mit Tastatur UND Gamepad über unebenen Boden; rutscht im Stand nicht von sanften Hängen, hebt an Bodenwellen nicht ab; Kamera orbitet per Maus und clippt nie durchs Terrain; Peck & Quak animieren/klingen auf Knopfdruck.

### M2 — Küken folgen (1–2 Tage)
`DuckTrail`, `duckling.tscn`, FOLLOWING + RETURNING, 4 Küken via `world.gd`. Dann DISTRACTED/LOST mit 2 handplatzierten `DistractionPoint`s, Quak-Rückruf, HUD-Küken-Zähler.
**DoD:** 4 Küken folgen in sichtbar imperfekter Linie und schwingen um Ecken, ohne ein Hindernis zu schneiden, das Mama umlief; weit weg von abgelenktem Küken → HUD zeigt 3/4, Piepsen hörbar & ortbar; Quak in Reichweite → Küken beeline zurück, 4/4. 3 Minuten Dauer-Schleifenlauf ohne dass ein Küken je hängen bleibt.

### M3 — Foraging-Loop (1–2 Tage)
`FoodType`-Resources, `food_item.tscn`, `food_spawner.tscn` (~12 Slots), Peck-to-Eat mit vollem Feedback-Stack, Session-Ziel-Panel.
**DoD:** 10 Futter finden und fressen; jedes Fressen erzeugt Pop + Partikel + Sound + Counter-Bounce; Futter respawnt nach Delay; Ziel erreicht → Panel erscheint, „Nächster Tag" startet den Loop sauber neu.

### M4 — Wasser & Schwimmen (1–2 Tage)
Teich ins Terrain (abgesenkte Region), `water_body.tscn` mit Shader, Swim-Modus für Mama und Küken, Platscher-SFX, `water_plant.tres` auf Seerosen-Slots im Teich.
**DoD:** In den Teich laufen → Ente watet im Flachen, schwimmt ab Tiefe mit Bobben; Küken folgen ins Wasser und schwimmen mit; Schaum an Ufern und um die Enten sichtbar; Wasserpflanze schwimmend fressbar; rauslaufen → Übergang mit Platscher. 5 Minuten Ufer-Kanten-Abuse ohne Stuck-States (kein Schweben an Land, kein Laufen unter Wasser).

### M5 — Polish: Sound, UI, Juice (1–2 Tage)
Ambient-Loop (Vögel/Teich), Musik, Schwimm-Ripples (fadender Ring-Quad unter Schwimmern alle 0,5 s), Schritt-/Paddel-Sounds, Gras-Scatter (MultiMeshInstance3D), Küken-Freuden-Hüpfer, Pause-Menü, Titeltext, Offscreen-Indikator fürs verlorene Küken, WorldEnvironment-Feintuning.
**DoD:** Ein Fremder spielt 5 Minuten ohne Anleitung, hört durchgehend Ambient+Musik+SFX, kann pausieren/beenden — und sagt unaufgefordert „süß".

**Gesamtaufwand Prototyp: ~1,5–2 Wochen fokussierter Arbeit.**

---

## Teil D — Pitfalls (Godot-4-spezifisch, vorher lesen!)

1. **GLB-Animationen:** liegen im `AnimationPlayer` *innerhalb* der importierten Szene — `AnimationTree.anim_player` dorthin zeigen. **Looping pro Clip im Import-Dock setzen** (GLB doppelklicken → Animation-Tab), nicht zur Laufzeit. Material-Tweaks via Import-Dock-Extraktion oder `surface_material_override`, nie via „Editable Children" (Re-Import stampft Änderungen ein).
2. **Modell-Orientierung/Scale:** glTF-Forward ist -Z, viele Packs exportieren +Z oder 100×. **Im Import-Dock fixen**, nicht per Code-Rotation — sonst bekommt jede `atan2`-Yaw-Rechnung einen Mystery-Offset. Prüfen: Idle-Ente schaut Richtung -Z von `ModelRoot`.
3. **AnimationTree:** tut nichts ohne `active = true`. `travel()` braucht das `playback`-Parameter-Objekt (Live-Handle, frisch holen). OneShot in 4.x via `ONE_SHOT_REQUEST_FIRE`-Enum, nicht Bool.
4. **CharacterBody3D auf Terrain:** Kugel/Kapsel-Shape (Boxen verhaken an Nähten); `floor_max_angle ≈ 50°`, `floor_snap_length ≈ 0.3` gegen Micro-Hüpfen; `is_on_floor()` erst NACH `move_and_slide()`. Jolt ab M0 an.
5. **Follower:** Küken dürfen NICHT untereinander/mit Mama kollidieren (Layer!) → sonst Moshpit. Deadzone 0,3 m gegen Vibrieren. Bei später 20+ Küken: auf Node3D + Einzel-Raycast downgraden (kükenintern, Architektur bleibt).
6. **Kein NavigationAgent3D im Prototyp:** Breadcrumb-Following erbt Mamas Hindernisvermeidung gratis (sie ist den Pfad ja gelaufen); RETURNING-Beelines reichen auf offener Wiese. NavMesh erst, wenn es Wände gibt.
7. **Area3D-Signale feuern nicht** = fast immer Layer/Mask falsch, `monitoring=false`, oder (Area↔Area wie PeckArea↔FoodItem) `monitorable=false`. Layer in M0 benennen, immer über benannte Checkboxen zuweisen.
8. **Timing:** Bewegung + Trail-Recording in `_physics_process`; Kamera-Smoothing in `_process` (mit Physics Interpolation). `Input.get_vector` nicht doppelt lesen.
9. **Audio:** SFX als WAV; Musik/Ambience als OGG **mit Loop-Flag im Import-Dock** (sonst loopt `play()` nicht). `pitch_scale`-Zufall auf wiederholte SFX, sonst Maschinengewehr-Effekt.
10. **Shader:** `hint_depth_texture` nur in Forward+/Mobile, NICHT Compatibility. `depth_draw_always` aufs Wasser-Material, sonst sieht die Schaum-Mathematik nur den Grund.
11. **`await` in Gameplay-Code:** läuft nach `queue_free()` weiter — nach jedem `await` mit `if not is_inside_tree(): return` guarden.
12. **Pfade:** Projekt liegt unter `D:\Github\WaddleTogether`; in Skripten immer `res://`-Pfade. Nach Asset-Zugabe ggf. einmal `godot --headless --import` vor dem ersten Editor-Start.

---

## Teil E — Arbeitsanweisungen an den implementierenden Agenten

1. **Meilensteine strikt der Reihe nach** abarbeiten. Nach jedem Meilenstein das Spiel starten und die DoD-Punkte tatsächlich verifizieren, bevor der nächste beginnt.
2. Dateien exakt in der Struktur aus §1.1 anlegen; Szene + Skript ko-lokiert.
3. **Asset-Fallback-Regel** (§0) beachten — niemals an der Asset-Suche blockieren.
4. Signale/Events wie in §2.1 benannt verwenden; neue Systeme docken am Signal-Bus an.
5. Scope-Disziplin: Was unter „Post-Prototyp" steht, wird NICHT umgesetzt. Bei Unklarheiten den Nutzer fragen statt Scope zu erweitern.
6. Cosy-Regeln aus Teil A respektieren: kein Fail-State, kein Hunger-Meter, kein Screenshake.
