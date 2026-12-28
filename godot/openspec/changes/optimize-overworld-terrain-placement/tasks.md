# Tasks

## 1. Establish terrain behavior

- [ ] 1.1 Add focused GUT coverage for configured bounds and reproducible biome layout with fixed seeds, using Arrange-Act-Assert with a single act statement; run the affected tests against the existing generator.
- [ ] 1.2 Inspect the tileset's water and transition tiles and record which direct placements preserve compatible terrain metadata and boundaries.

## 2. Refactor and verify

- [ ] 2.1 Replace suitable terrain-connect placement with `set_cell` and classify positions into mutually exclusive final-biome arrays, preferably before placement; one or multiple TileMapLayers may be used. Preserve noise thresholds and full world bounds, and run the terrain GUT tests.
- [ ] 2.2 Add and run focused GUT tests confirming the four terrain arrays are disjoint, cover the configured bounds and respect the existing thresholds, including threshold boundaries; use Arrange-Act-Assert with a single act statement.
- [ ] 2.3 Verify representative water, grass, hills and mountains transitions and map edges visually for multiple fixed seeds; adjust placement or layers if needed.
- [ ] 2.4 Run the procedural overworld GUT tests, including entrance and dungeon-return scenarios, and verify movement, borders and camera limits remain correct.
- [ ] 2.5 If useful, compare generation timings between MathDungeon implementations at the same seed and dimensions; report the result without a flaky timing assertion.
