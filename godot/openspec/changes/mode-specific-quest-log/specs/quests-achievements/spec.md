# Spec Delta

## MODIFIED Requirements

### Requirement: Quest log
The system SHALL show the seven standard quests only in classic gameplay. Procedural gameplay SHALL show the current-floor-clear objective and generated boss quests for the current run, with no classic quests. Classic quests SHALL use linked achievement status and progress; generated boss quests SHALL complete when their linked achievements unlock; the floor-clear objective SHALL use current-floor status and progress. Progress SHALL be capped at target, with bars/counts only for targets above 1.

#### Scenario: Classic quests in classic gameplay
- **WHEN** the quest log is opened during classic gameplay
- **THEN** it shows the seven classic quests and no procedural objectives

#### Scenario: Procedural floor objective
- **WHEN** the quest log is opened during procedural gameplay
- **THEN** it shows the current floor's clear objective and no classic quests
- **AND** the floor objective remains open until all enemies on that floor are defeated

#### Scenario: Generated boss quest visibility
- **WHEN** a procedural floor is generated with a BOSS-category enemy
- **THEN** a name-specific generated boss quest is shown in addition to the floor-clear objective
- **AND** the quest is linked to that boss's achievement instead of a generic per-floor boss objective

#### Scenario: Generated boss quest remains after revisiting
- **WHEN** a generated boss is defeated and its floor is revisited during the current run
- **THEN** its generated quest remains listed as completed without creating a duplicate quest or reward

#### Scenario: Floor without a boss
- **WHEN** a procedural floor is generated without a BOSS-category enemy
- **THEN** no new generated boss quest is added for that floor

#### Scenario: Capped progress
- **WHEN** the player has collected 15 Eyes of Ender during classic gameplay
- **THEN** the "Aktiviere das Endportal" quest (target 12) reports progress 12 of 12

#### Scenario: Quest completion
- **WHEN** the "nether" achievement is unlocked during classic gameplay
- **THEN** the "Betritt den Nether" quest is completed
