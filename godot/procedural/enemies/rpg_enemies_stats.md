# Procedural Enemy Stats

Base stats from the resources in `res://procedural/enemies` and `res://procedural/enemies/goblins`.

| name | level | max_hit_points | damage | armor | max_number | time_limit | arithmetic |
|---|---:|---:|---:|---:|---:|---:|---|
| Gelber Schleim | 1 | 2 | 1 | 0 | 20 | 30 | Addition |
| Cyan Schleim | 2 | 4 | 1 | 0 | 40 | 30 | Addition, subtraction |
| Magenta Schleim | 3 | 6 | 2 | 0 | 80 | 30 | Addition, subtraction, multiplication |
| Grüner Schleim | 4 | 8 | 2 | 0 | 100 | 30 | Addition, subtraction, multiplication, division |
| Schleim | 5 | 10 | 3 | 0 | 100 | 30 | Addition, subtraction, multiplication, division |
| Roter Schleim | 6 | 12 | 4 | 0 | 100 | 30 | Addition, subtraction, multiplication, division, division remainder |
| Goblin-Späher | 1 | 2 | 1 | 0 | 20 | 30 | Addition |
| Goblin-Soldat | 2 | 4 | 1 | 0 | 100 | 20 | Addition, subtraction, multiplication, division |
| Goblin-Wache | 3 | 6 | 2 | 1 | 80 | 30 | Addition, subtraction, multiplication |
| Goblin Gladiator | 4 | 6 | 2 | 1 | 100 | 15 | Addition, subtraction, multiplication, division |
| Goblin-König | 4 | 10 | 3 | 1 | 100 | 15 | Addition, subtraction, multiplication, division |
| Goblin-Räuber | 5 | 10 | 3 | 2 | 100 | 30 | Addition, subtraction, multiplication, division |
| Goblin-Kriegsherr | 6 | 12 | 4 | 2 | 100 | 30 | Addition, subtraction, multiplication, division, division remainder |
| Skelett (`skeleton_swordless`) | 3 | 4 | 1 | 0 | 100 | 30 | Addition, subtraction, multiplication, division |
| Skelett (`skeleton`) | 5 | 4 | 2 | 0 | 200 | 20 | Addition, subtraction, multiplication, division |

Omitted values use the `EnemyStats` defaults: `damage = 1`, `armor = 0`, and `max_number = 100`.
