# Tasks

## 1. Plan boss floors without generating content

- [ ] 1.1 Add stable boss-floor identity and quest metadata to the dungeon plan; add GUT tests proving planned boss floors are represented without generating floor layouts, ordinary enemies, or items.

## 2. Register and link run-wide boss quests

- [ ] 2.1 Register one quest and achievement for every planned boss when a procedural run starts, and verify with GUT that all planned quests are visible before any boss floor is generated.
- [ ] 2.2 Link each generated boss to its pre-created floor identity and verify with GUT that defeat awards the existing bonus once, revisits preserve completion, and no duplicate quest is added.

## 3. Add run-wide floor-clear quests

- [ ] 3.1 Create one clear quest per planned floor with distinct German floor-specific title and hint; verify with GUT that the current dungeon exposes seven floor quests and three boss quests, and that quest counts follow a different plan's size and boss roster.
- [ ] 3.2 Track each generated floor's enemy total separately from unknown unvisited totals, and verify with GUT that unvisited quests stay open without counts, generated empty floors complete, and partial and completed progress persists independently across visits and resets for a new run.
- [ ] 3.3 Make every quest row accessible when the list exceeds the panel height; verify with GUT and a game UI check that the first and last of ten quests can be reached and existing classic quest behavior remains intact.
- [ ] 3.4 Run the focused quest, achievement, dungeon-plan, and procedural-world GUT tests; verify the full affected behavior passes together.
