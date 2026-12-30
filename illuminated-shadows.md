# Illuminated Shadows: game brief

Snapshot: 2026-12-28. Compact copy of the Notion design, for sessions without Notion access. If they differ, Notion wins, except for the art rule marked (*) below.

## Links

- Design: https://app.notion.com/p/4119e31fc38a810eab25f3d7769bfe04
- Tasks: https://trello.com/b/xuMOOyix/illuminated-shadow
- Code: https://github.com/ExiRain/Illuminated-Shadows
- Art sources: `D:\Game Development\Art\<project name>` (outside the Godot project)

## Overview

2D pixel-art action platformer in Godot 4.7.2 (GDScript). Vaelor, a masked vampire who consumes souls, seeks to become a saint and is judged by every soul he spares or takes.

- **Team:** solo dev makes art, animation, levels, music, SFX and voice. Claude writes code, shaders and VFX.
- **Targets:** demo Jan 7, 2027. Full release within ~1 year, 4-8 h long, max 7-8 churches (plan: 5 full + final).
- **Pillars:** mercy vs hunger, weighty combat, hidden judgement, lone voice (only Vaelor is voiced).
- **Inspirations:** Soul Reaver, Stellar Blade, Blasphemous, Hollow Knight, Undertale.

## Story

Vaelor wakes after a long sleep in which he witnessed the suffering he caused. Seeking redemption, he passes through the churches of fictional cults, each marked by a shape + color, up to the Mage Pope, who judges the whole journey.

- **Prologue (castle):** Mirko guides him out. He picks up the mask and sword. Mirko's stories teach faith and faith break, and hint that consuming is unwise.
- **Act 1 (Church of the Red Triangle):** calm countryside turns hostile. Ends with Eleana.
- **Endings (~3):** divine, executed, or freed because spared souls vouch for him. Decided by how correct the boss judgements were, not raw counts.

## Characters

- **Vaelor (hero):** white mask, high red collar, dark cape with red lining, blue-dark armor. Behind the mask: black void with two eye dots, never more. Drags a massive sword one-handed, uses both hands for heavy moves.
- **Mirko (servant):** guide and tutorial. Later comments on Vaelor's path.
- **Eleana (boss 1, must spare):** blond holy paladin, white plate, shield, sword. HP 5000, ATK 75, DEF 43, Faith 700.
  - Stance: plants shield and prays, restoring faith. Clear tell, limited time, front-only. Counter with faith break or by jumping behind. Used more at low HP.
  - High poise: normal hits only flash; faith break and heavy hits stagger. Her defense and damage scale with current faith.
  - Spare: her passive (more defense at low HP). Consume: +max HP.
- **Mage Pope (final boss, post-demo):** strongest faith in the game. Fight can reflect spared and consumed souls.

## Enemies (stage 1, 48 px)

| Enemy | Faith | Behavior | Teaches | Demo |
|---|---|---|---|---|
| Pitchfork villager | Weak | Long reach, hurts, dies fast, flinches on every hit | Spacing, basic combo | In |
| Shield villager | Medium | Blocks the front, pokes from behind the shield | Faith break or jump behind | In |
| Torch villager | Weak | Short pokes, moving light, fire hurts Vaelor extra | Keep moving | Stretch |

## Abilities

| Ability | Cost | Details | Demo |
|---|---|---|---|
| Run + single jump | - | Variable height. No double jump, ever | In |
| Evade | - | Short dash/step with i-frames. Perfect dodge charges orbs | In |
| 3-hit combo | - | One-hand rise > two-hand slam > side slash into full spin (long recovery) | In |
| Faith break | 1 orb | Low-to-up circle slam. Shatters shields and stances. ~0.5 s recovery | In |
| Horizontal lunge | 1 orb | Gap closer, unlocked after Eleana | Stretch |
| Unmask (Fear) | 2-3 orbs, long cooldown | Drains faith. Regular enemies may flee; bosses only lose faith | Stretch |
| Charged blink, semi-flight | - | Later unlocks | Later |

## Mechanics

- **Hit reactions:** every hit = flash + hitstop + sound. Low-faith enemies flinch on every hit. Hero gets i-frames + knockback.
- **Faith:** white-yellow bar under HP. Hits chip it. Broken = stagger, extra damage, exposed soul. Mostly drives defense. Regular enemies never refill; bosses/elites refill by praying.
- **Skill orbs:** charged by strikes, dodges and damage taken. Spent on skills. Never fade, carry between fights. Max 3 in the demo.
- **Soul drain:** hold to channel, Vaelor is rooted. A hit or cancel returns the soul; the enemy lives but stops fighting. Point of no return in the last ~5%.
- **Boss drain:** at 0 HP faith collapses > drain with memory flashes > spare or consume. Never show the player which is right.
- **Healing:** no passive regen, only souls and rest caves. Soul drop chance rises at low HP, with a pity counter.
- **Rest caves (bats):** save, respawn regular enemies (bosses never), heal up to 75% (never above). Death returns to the last cave.
- **Hunger (stretch):** below ~20-25% HP a started drain can't be released, and Vaelor may involuntarily drain a nearby exposed soul (~0.5 s warning, dodge/attack cancels). Mash E or take a hit to escape. Never in boss fights.
- **World:** secrets and shortcuts stay open, decorations stay broken. Birds/bats fly off and return on room re-entry, corn sways, lights flicker.
- **Dialogue:** text boxes with per-character beeps for everyone except Vaelor.

| Soul action | Moral | Reward |
|---|---|---|
| Catch the fleeing soul of a dead enemy | Neutral | Small heal |
| Drain a living enemy to death | Small - | Bigger heal, faster orb charge |
| Drain, then release | Small + | Partial heal (open) |
| Sword kill with faith intact | None | No soul |

**Moral weight:** bosses decide the ending; some must be spared, some consumed. Each placed regular enemy averages everything done to it across respawns (2 spares + 1 kill = +; 2 spares + 3 kills = -), summed per area. Small values that accumulate. They affect eye color, hunger and story comments. Eyes shift red (bloody) to white (saint) by what he did, not whether it was right.

## Demo

**Flow:** castle > Mirko > mask and sword > cave-like forest > cornfield village > rest cave > Eleana > spare/consume > end screen with wishlist link.

**Village encounters:** forks alone > lone shield > shield with forks behind > rest cave > Eleana (brick church arena). The first watchtower alerts the village.

**In:** everything marked "In" above, plus memory flash, moral averaging, Vaelor voice lines, one music track, core SFX, menus (title, pause, settings, controller).

**Stretch:** torch villager, unmask, hunger, lunge, burning cornfield.

## Art rules

- (*) **Only hand-made Aseprite art goes into the game.** AI images are reference/prototyping only and are never imported into Godot. Notion's older SD img2img pipeline is outdated.
- 640x360, integer scaling, Nearest filter. Canvases: 48 px (small), 64 px (big).
- Flat 2D + parallax + 2D lights. Far layers lighter and foggy, near layers darker.
- Holy side (cornfields, villagers, Eleana) is light and warm; Vaelor is dark. Dark pockets can hide him or mark save spots.
- Key light top-center and soft, cool-violet ambient, thin cool rim light. Under-lighting only for story moments.
- Palette: `rewind_holy_hero.hex` (86 colors: rewind base + holy gold-to-white ramp + indigo hero ramp). Markers: `#ff00ff` eyes (recolored by shader), `#00ffff` sword edge.
- Floor depth: characters stand 2-4 px into solid ground. Thin platforms and jump ledges stay flat.
- Animation timing: anticipation 120-150 ms, smear 40-60, impact ~80 + hitstop, follow-through ~100, recovery 150-220.
- Vaelor's demo animations: idle, idle unarmed, walk unarmed, run, jump/fall/land, evade, 3-hit combo, faith break, hurt, death, drain loop, mask off.
- Asset folders: type / stage / thing. Stage names use number + church, e.g. `st01_red_triangle`.

## Code rules

- Godot 4.7 APIs only. Static typing everywhere. No code comments.
- Input only through actions: `move_left/right/up/down`, `jump`, `attack`, `evade`, `skill`, `drain`, `interact`, `pause`. Never raw keys or `ui_*`.
- Physics layers 1-9: world, player, enemy, player_hurtbox, enemy_hurtbox, player_attack, enemy_attack, soul, interactable.
- Folders: `assets`, `scenes`, `scripts`, `data`, `addons`. Tunable numbers live in `.tres` files under `data/`.
- Prefer signals and small components over deep inheritance.
- Follow existing patterns. Ask before changing project settings.
- Never invent design rules. If something isn't covered here or in Notion, ask.
- Before "done": headless run with no errors, then code review. Small commits. Art/audio go through Git LFS; never commit `.godot/`, builds or recordings.

## Status

- **Done:** repo and Godot setup, palette.
- **In progress (mid-Dec):** Vaelor's idle reworked, rough walk frames drafted.
- **Next:** detail the walk > attack animation > 2 enemies > combat system > first level.
- All other demo cards are still open on Trello, including the player controller and combat code. The board was last re-planned Nov 22, so check the repo for the real code state.

## Open questions

- Tell for the drain's point of no return
- Castle purpose (hub? reflects his path?)
- Do must-consume bosses grant an ability?
- Partial heal on drain and release
- Torch ground fire, attack cancel windows
- Faith values and soul drop chances (tune in greybox)
- Red Triangle doctrine, Eleana's memory scenes
