# Procedural Enemy Stats

Base stats from the resources in `res://procedural/enemies` and `res://procedural/enemies/goblins`.

| name | sprite sheet | level | max_hit_points | damage | armor | max_number | time_limit | arithmetic |
|---|---|---:|---:|---:|---:|---:|---:|---|
| Gelber Schleim | `slime.png` | 1 | 2 | 1 | 0 | 20 | 30 | Addition |
| Cyan Schleim | `slime.png` | 2 | 4 | 1 | 0 | 40 | 30 | Addition, subtraction |
| Magenta Schleim | `slime.png` | 3 | 6 | 2 | 0 | 80 | 30 | Addition, subtraction, multiplication |
| Grüner Schleim | `slime.png` | 4 | 8 | 2 | 0 | 100 | 30 | Addition, subtraction, multiplication, division |
| Schleim | `slime.png` | 5 | 10 | 3 | 0 | 100 | 30 | Addition, subtraction, multiplication, division |
| Roter Schleim | `slime.png` | 6 | 12 | 4 | 0 | 100 | 30 | Addition, subtraction, multiplication, division, division remainder |
| Goblin-Späher | `goblin_knife.png` | 1 | 2 | 1 | 0 | 20 | 30 | Addition |
| Goblin-Soldat | `goblin_dagger.png` | 2 | 4 | 1 | 0 | 100 | 20 | Addition, subtraction, multiplication, division |
| Goblin-Wache | `goblin_spear.png` | 3 | 6 | 2 | 1 | 80 | 30 | Addition, subtraction, multiplication |
| Goblin Gladiator | `goblin_sword_plate_shield.png` | 4 | 6 | 2 | 1 | 100 | 15 | Addition, subtraction, multiplication, division |
| Goblin-König | `goblin_king_red.png` | 4 | 10 | 3 | 1 | 100 | 15 | Addition, subtraction, multiplication, division |
| Goblin-Räuber | `goblin_sword_chain_mail.png` | 5 | 10 | 3 | 2 | 100 | 30 | Addition, subtraction, multiplication, division |
| Goblin-Kriegsherr | `goblin_ice_sword_chain_mail.png` | 6 | 12 | 4 | 2 | 100 | 30 | Addition, subtraction, multiplication, division, division remainder |
| Skelett (`skeleton_swordless`) | `skeleton_swordless.png` | 3 | 4 | 1 | 0 | 100 | 30 | Addition, subtraction, multiplication, division |
| Skelett (`skeleton`) | `skeleton.png` | 5 | 4 | 2 | 0 | 200 | 20 | Addition, subtraction, multiplication, division |

Omitted values use the `EnemyStats` defaults: `damage = 1`, `armor = 0`, and `max_number = 100`.
