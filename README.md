# Illuminated Shadows

2D pixel-art action platformer. Vaelor, a masked vampire who consumes souls, seeks sainthood. Demo target: New Year 2027.

- **Design (source of truth):** [Notion → PROJECTS → Illuminated Shadows](https://app.notion.com/p/4119e31fc38a810eab25f3d7769bfe04)
- **Tasks:** [Trello board](https://trello.com/b/xuMOOyix/illuminated-shadow)

## Setup

1. Install [Godot 4.8](https://godotengine.org/download) (standard build, not .NET).
2. Install [Git LFS](https://git-lfs.com) and run `git lfs install` once.
3. Clone, then open `project.godot` in Godot.
4. VS Code: install the recommended **godot-tools** extension and point it at the running editor (Editor Settings → Text Editor → External).

## Play

- F5 starts in the castle with Vaelor.
- For the fight room, open `scenes/levels/fight_room.tscn` and press F6. A new farmer comes in whenever one dies.
- Speeds, damage and timings are in `data/player/vaelor_stats.tres`, `data/moves/` and `data/enemies/farmer_stats.tres`.

| Key | What Vaelor does |
|---|---|
| A / D or arrows | Walks |
| Space | Jumps, higher while held |
| J or left mouse button | Strikes. Press again for the second and third strike, or in the air to come down with the sword |
| Shift or K | Dashes, and nothing can hit him meanwhile |
| Q | Takes off the mask: farmers close in front of him run away for a while |
| E, held | Drinks a dead farmer nearby and gets health back, until the key is let go or he is hit |

## Character animations

Each character has a sheet (`.png`) and its timing (`.json`) in `assets/art/characters/`. The `_animations.tres` next to them is generated, so don't edit it by hand. After replacing a sheet or its json, or changing a box in the two hit box files named below, run:

```powershell
& "C:\GODOT E\Godot_v4.8-stable_win64_console.exe" --headless --path . --import
```

```powershell
& "C:\GODOT E\Godot_v4.8-stable_win64_console.exe" --headless --path . --script res://scripts/tools/build_character_animations.gd
```

Hit boxes come from the json. `data/player/vaelor_hitboxes.tres` and `data/enemies/farmer_hitboxes.tres` add the ones it lacks, measured from the point on the ground under the character.

## Project settings

- 640×360 viewport, integer scaling to 1280×720 window, Nearest filtering, pixel snap, 2D HDR (glow).
- Input actions: `move_left/right/up/down`, `jump`, `attack`, `evade`, `skill`, `drain`, `fear`, `interact`, `pause` (keyboard + gamepad, `fear` only on the keyboard).
- Physics layers: world, player, enemy, player_hurtbox, enemy_hurtbox, player_attack, enemy_attack, soul, interactable.

## Structure

```
assets/
  art/characters/{vaelor,mirko,eleana,villagers}   *_old / *_concept = pre-redraw reference
  art/{tilesets,props,backgrounds,ui,vfx}
  audio/{music,sfx,voice}
  fonts/
scenes/{player,enemies,bosses,npcs,levels,ui,common}
scripts/{autoload,components,resources,tools}
data/{player,moves,enemies,bosses}   # .tres resources: tunable values live here, not in code
addons/
```

## Branches and versions

- `dev` is where work happens. Commit here by default.
- `main` is production: only what is finished and playable. It is merged from `dev` on the solo dev's word, never automatically.
- Versions are tags, not branches. A tag is nailed to one commit and never moves, so it names a moment the project can be returned to by name.
- Tags go up as the game grows, on the solo dev's word: what to tag and when is their call, not Claude's.

```powershell
git switch dev                 # work here
git switch main; git merge dev # release, only when told to
git tag -a v0.2.0 -m "..."     # mark a moment, only when told to
git push origin v0.2.0         # tags are not pushed by git push on their own
```

| | branch | tag |
|---|---|---|
| moves | yes, with every commit | never |
| answers | where am I working | what did I release |
| example | `main`, `dev` | `v0.1.0` |

## Rules

- Art, audio and fonts are stored with Git LFS (see `.gitattributes`).
- Never commit exported builds or raw recordings.
- Commit `.uid` files; ignore `.godot/`.
