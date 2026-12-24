# Tasks

## 1. Plan boss floors without generating content

- [ ] 1.1 Add stable boss-floor identity and quest metadata to the dungeon plan; add GUT tests proving planned boss floors are represented without generating floor layouts, ordinary enemies, or items.

## 2. Register and link run-wide boss quests

- [ ] 2.1 Register one quest and achievement for every planned boss when a procedural run starts, and verify with GUT that all planned quests are visible before any boss floor is generated.
- [ ] 2.2 Link each generated boss to its pre-created floor identity and verify with GUT that defeat awards the existing bonus once, revisits preserve completion, and no duplicate quest is added.
- [ ] 2.3 Run the focused quest, achievement, dungeon-plan, and procedural-world GUT tests; verify the full affected behavior passes together.
