# Wrecking Ball: Structure Smash

Physics demolition puzzle built in **Godot 4.x**. 100% offline, zero external assets.

## Run
1. Install [Godot 4.2+](https://godotengine.org/download) (Standard, GDScript).
2. Open Godot → **Import** → select `project.godot` in this folder.
3. Press **F5** (the main scene `scenes/MainMenu.tscn` is preconfigured).

## Controls
- **Left click** a block — place / remove a red C4 charge (limited per level).
- **BOOM button** or **Spacebar** — detonate.
- **R** — reset current level.

## Goal
Place charges so the structure collapses **into the green Drop Zone**. More blocks inside = more stars (1–3).

## Project layout
- `project.godot` — engine config + autoloads + input map.
- `scenes/` — `MainMenu.tscn`, `Level.tscn`.
- `scripts/` — modular GDScript:
  - `Block.gd` — RigidBody2D block, charge logic, velocity clamp.
  - `BlockSpawner.gd` — builds towers / walls / bridges with `PinJoint2D`.
  - `LevelGenerator.gd` — loads JSON level definitions.
  - `DropZone.gd` — Area2D scoring zone.
  - `Level.gd` — gameplay loop, scoring, dust pool.
  - `HUD.gd`, `MainMenu.gd` — UI.
  - `GameCamera.gd` — screen shake.
  - `Dust.gd` — pooled `CPUParticles2D`.
  - `SaveSystem.gd` (autoload) — `user://progress.save` JSON.
  - `SoundManager.gd` (autoload) — procedurally generated tones (no audio files).
  - `GameManager.gd` (autoload) — scene transitions.
- `levels/` — `level_1.json` … `level_3.json`.

## Features delivered
- ✅ Real-time RigidBody2D physics + PinJoint2D structures.
- ✅ Click-to-place explosive charges with blink animation.
- ✅ Detonation: impulses + joint break.
- ✅ Drop-zone scoring → 1–3 stars saved per level.
- ✅ JSON-driven levels (tower / wall / bridge, multiple materials).
- ✅ Particle dust pool, camera shake, floating score, animated UI.
- ✅ Procedural SFX (click / explosion / thud) — no asset files.
- ✅ Local save (`user://progress.save`).
- ✅ Velocity clamp so physics never explodes uncontrollably.

## Export (Phase 4)
In Godot: **Project → Export → Add…** → choose Windows / Linux / macOS preset → **Export Project**. The included gl_compatibility renderer keeps it lightweight and 60fps on modest hardware.

## Selling later
The project uses only Godot's MIT license + your own code/assets here — safe to distribute commercially. Replace placeholder tones with real SFX and add more levels in `levels/` (just drop more JSON files and bump `MAX_LEVEL` in `GameManager.gd`).
