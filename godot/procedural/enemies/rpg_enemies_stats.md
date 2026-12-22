# Procedural Enemy Stats

Base stats from the resources in `res://procedural/enemies` and `res://procedural/enemies/goblins`.

Within `res://procedural/enemies/goblins`, NORMAL goblin scenes and sprite sheets use `<race>_<weapon>_<armor>_<shield>`, omitting equipment segments that are absent (for example, `goblin_spear` and `goblin_sword_chain_mail`). BOSS goblin scenes and sprite sheets use `<race>_boss_<level>` (for example, `goblin_boss_3`). Stats resource filenames do not have to follow either convention.

| name | resource | category | sprite sheet | level | max_hit_points | damage | armor | max_number | time_limit | arithmetic |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---|
| Gelber Schleim | `slime_yellow_stats.tres` | NORMAL | `slime.png` | 1 | 2 | 1 | 0 | 20 | 30 | Addition |
| Cyan Schleim | `slime_cyan_stats.tres` | NORMAL | `slime.png` | 2 | 4 | 1 | 0 | 40 | 30 | Addition, subtraction |
| Magenta Schleim | `slime_magenta_stats.tres` | NORMAL | `slime.png` | 3 | 6 | 2 | 0 | 80 | 30 | Addition, subtraction, multiplication |
| Grüner Schleim | `slime_green_stats.tres` | NORMAL | `slime.png` | 4 | 8 | 2 | 0 | 100 | 30 | Addition, subtraction, multiplication, division |
| Schleim | `slime_stats.tres` | NORMAL | `slime.png` | 5 | 10 | 3 | 0 | 100 | 30 | Addition, subtraction, multiplication, division |
| Roter Schleim | `slime_red_stats.tres` | NORMAL | `slime.png` | 6 | 12 | 4 | 0 | 100 | 30 | Addition, subtraction, multiplication, division, division remainder |
| Goblin-Späher | `goblin_knife_stats.tres` | NORMAL | `goblin_knife.png` | 1 | 2 | 1 | 0 | 20 | 30 | Addition |
| Goblin-Soldat | `goblin_dagger_stats.tres` | NORMAL | `goblin_dagger.png` | 2 | 4 | 1 | 0 | 100 | 20 | Addition, subtraction, multiplication, division |
| Goblin-Wache | `goblin_spear_stats.tres` | NORMAL | `goblin_spear.png` | 3 | 6 | 2 | 1 | 80 | 30 | Addition, subtraction, multiplication |
| Goblin Gladiator | `goblin_sword_plate_shield_stats.tres` | NORMAL | `goblin_sword_plate_shield.png` | 4 | 6 | 2 | 1 | 100 | 15 | Addition, subtraction, multiplication, division |
| Goblin-König | `goblin_boss_3_stats.tres` | BOSS | `goblin_boss_3.png` | 3 | 10 | 3 | 1 | 100 | 15 | Addition, subtraction, multiplication, division |
| Goblin-Räuber | `goblin_sword_chain_mail_stats.tres` | NORMAL | `goblin_sword_chain_mail.png` | 5 | 10 | 3 | 2 | 100 | 30 | Addition, subtraction, multiplication, division |
| Goblin-Kriegsherr | `goblin_ice_sword_chain_mail_stats.tres` | NORMAL | `goblin_ice_sword_chain_mail.png` | 6 | 12 | 4 | 2 | 100 | 30 | Addition, subtraction, multiplication, division, division remainder |
| Goblin-Hauptmann | `goblin_boss_5_stats.tres` | BOSS | `goblin_boss_5.png` | 5 | 14 | 4 | 2 | 100 | 20 | Addition, subtraction, multiplication, division |
| Goblin-Fürst | `goblin_boss_7_stats.tres` | BOSS | `goblin_boss_7.png` | 7 | 18 | 5 | 3 | 100 | 20 | Addition, subtraction, multiplication, division, division remainder |
| Goblin-Ritter | `goblin_morning_star_plate_stats.tres` | NORMAL | `goblin_morning_star_plate.png` | 7 | 14 | 4 | 2 | 100 | 25 | Addition, subtraction, multiplication, division, division remainder |
| Skelett (`skeleton_swordless`) | `skeleton_swordless_stats.tres` | NORMAL | `skeleton_swordless.png` | 3 | 4 | 1 | 0 | 100 | 30 | Addition, subtraction, multiplication, division |
| Skelett (`skeleton`) | `skeleton_stats.tres` | NORMAL | `skeleton.png` | 5 | 4 | 2 | 0 | 200 | 20 | Addition, subtraction, multiplication, division |

Omitted base values use the `EnemyStats` defaults: `level = 1`, `category = NORMAL`, `max_hit_points = 1`, `damage = 1`, `armor = 0`, `arithmetic = Addition`, `max_number = 100`, and `time_limit = unset`.

Hard-mode overrides explicitly set in the resources are listed below. An unset hard-mode field falls back to its base value.

| resource | hard_max_hit_points | hard_max_number | hard_time_limit |
|---|---:|---:|---:|
| `slime_yellow_stats.tres` | 3 | 40 | 30 |
| `slime_cyan_stats.tres` | 5 | 50 | 30 |
| `slime_magenta_stats.tres` | 7 | 60 | 30 |
| `slime_green_stats.tres` | 9 | 70 | 30 |
| `slime_stats.tres` | 11 | 80 | 30 |
| `slime_red_stats.tres` | 13 | 100 | 30 |
| `skeleton_swordless_stats.tres` | 3 | 40 | 30 |
| `skeleton_stats.tres` | 3 | 40 | 30 |
| `goblin_knife_stats.tres` | 3 | 40 | 30 |
| `goblin_dagger_stats.tres` | 3 | 40 | 30 |
| `goblin_spear_stats.tres` | 7 | 80 | 30 |
| `goblin_sword_plate_shield_stats.tres` | 3 | 40 | 30 |
| `goblin_boss_3_stats.tres` | 3 | 40 | 30 |
| `goblin_sword_chain_mail_stats.tres` | 11 | 100 | 30 |
| `goblin_ice_sword_chain_mail_stats.tres` | 13 | 100 | 30 |
