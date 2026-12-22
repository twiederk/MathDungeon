# Spec Delta

## MODIFIED Requirements

### Requirement: Quest log
The system SHALL show the seven existing quests only in classic gameplay. In procedural gameplay, it SHALL instead show a current-floor-clear objective and a boss-defeat objective only when the floor has a boss. Classic objectives use linked achievement status and progress; procedural objectives use current-floor status and progress.

#### Scenario: Classic quests in classic gameplay
- **WHEN** the quest log is opened during classic gameplay
- **THEN** it shows the seven classic quests and no procedural objectives

#### Scenario: Procedural floor objective
- **WHEN** the quest log is opened during procedural gameplay
- **THEN** it shows the current floor's clear objective and no classic quests
- **AND** the floor objective remains open until all enemies on that floor are defeated

#### Scenario: Boss objective visibility
- **WHEN** the quest log is opened on a procedural floor containing a boss
- **THEN** it shows a boss-defeat objective in addition to the floor-clear objective
- **AND** the boss-defeat objective is completed when that floor's boss is defeated

#### Scenario: No boss objective on ordinary floor
- **WHEN** the quest log is opened on a procedural floor without a boss
- **THEN** it does not show a boss-defeat objective

#### Scenario: Quest completion
- **WHEN** the "nether" achievement is unlocked during classic gameplay
- **THEN** the "Betritt den Nether" quest is completed

#### Scenario: Capped progress
- **WHEN** the player has collected 15 Eyes of Ender during classic gameplay
- **THEN** the "Aktiviere das Endportal" quest (target 12) reports progress 12 of 12
