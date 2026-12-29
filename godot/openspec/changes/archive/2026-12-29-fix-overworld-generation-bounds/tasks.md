# Tasks

## 1. Code Changes

- [x] 1.1 Add @export var width and @export var height to overworld.gd
- [x] 1.2 Replace tile_map_layer.get_used_rect() with explicit width/height iteration in _generate_overworld_terrain()

## 2. Verification

- [x] 2.1 Run GUT tests to confirm no regressions
- [x] 2.2 Manual test: start a procedural run and verify terrain generates on empty TileMapLayer
- [x] 2.3 Manual test: verify world dimensions are editable in the Overworld scene editor
