# Procedural Enemy Stats

Base stats from the resources in `res://procedural/enemies` and `res://procedural/enemies/goblins`.

Within `res://procedural/enemies/goblins`, NORMAL goblin scenes and sprite sheets use `<race>_<weapon>_<armor>_<shield>`, omitting equipment segments that are absent (for example, `goblin_spear` and `goblin_sword_chain_mail`). BOSS goblin scenes and sprite sheets use `<race>_boss_<level>` (for example, `goblin_boss_3`). Stats resource filenames do not have to follow either convention.

| name | category | sprite sheet | level | max_hit_points | damage | armor | max_number | time_limit | arithmetic |
|---|---|---|---:|---:|---:|---:|---:|---:|---|
| Gelber Schleim | NORMAL | `slime.png` | 1 | 2 | 1 | 0 | 20 | 30 | Addition |
| Cyan Schleim | NORMAL | `slime.png` | 2 | 4 | 1 | 0 | 40 | 30 | Addition, subtraction |
| Magenta Schleim | NORMAL | `slime.png` | 3 | 6 | 2 | 0 | 80 | 30 | Addition, subtraction, multiplication |
| Grüner Schleim | NORMAL | `slime.png` | 4 | 8 | 2 | 0 | 100 | 30 | Addition, subtraction, multiplication, division |
| Schleim | NORMAL | `slime.png` | 5 | 10 | 3 | 0 | 100 | 30 | Addition, subtraction, multiplication, division |
| Roter Schleim | NORMAL | `slime.png` | 6 | 12 | 4 | 0 | 100 | 30 | Addition, subtraction, multiplication, division, division remainder |
| Goblin-Späher | NORMAL | `goblin_knife.png` | 1 | 2 | 1 | 0 | 20 | 30 | Addition |
| Goblin-Soldat | NORMAL | `goblin_dagger.png` | 2 | 4 | 1 | 0 | 100 | 20 | Addition, subtraction, multiplication, division |
| Goblin-Wache | NORMAL | `goblin_spear.png` | 3 | 6 | 2 | 1 | 80 | 30 | Addition, subtraction, multiplication |
| Goblin Gladiator | NORMAL | `goblin_sword_plate_shield.png` | 4 | 6 | 2 | 1 | 100 | 15 | Addition, subtraction, multiplication, division |
| Goblin-König | BOSS | `goblin_boss_3.png` | 3 | 10 | 3 | 1 | 100 | 15 | Addition, subtraction, multiplication, division |
| Goblin-Räuber | NORMAL | `goblin_sword_chain_mail.png` | 5 | 10 | 3 | 2 | 100 | 30 | Addition, subtraction, multiplication, division |
| Goblin-Kriegsherr | NORMAL | `goblin_ice_sword_chain_mail.png` | 6 | 12 | 4 | 2 | 100 | 30 | Addition, subtraction, multiplication, division, division remainder |
| Goblin-Hauptmann | BOSS | `goblin_boss_5.png` | 5 | 14 | 4 | 2 | 100 | 20 | Addition, subtraction, multiplication, division |
| Goblin-Fürst | BOSS | `goblin_boss_7.png` | 7 | 18 | 5 | 3 | 100 | 20 | Addition, subtraction, multiplication, division, division remainder |
| Goblin-Ritter | NORMAL | `goblin_morning_star_plate.png` | 7 | 14 | 4 | 2 | 100 | 25 | Addition, subtraction, multiplication, division, division remainder |
| Skelett (`skeleton_swordless`) | NORMAL | `skeleton_swordless.png` | 3 | 4 | 1 | 0 | 100 | 30 | Addition, subtraction, multiplication, division |
| Skelett (`skeleton`) | NORMAL | `skeleton.png` | 5 | 4 | 2 | 0 | 200 | 20 | Addition, subtraction, multiplication, division |

Omitted values use the `EnemyStats` defaults: `damage = 1`, `armor = 0`, and `max_number = 100`.
