# Save and Load Spec Delta

## MODIFIED Requirements

### Requirement: Character state is not persisted
The system SHALL keep character state in memory only. It SHALL NOT read, create, update, list, or delete character save files, including files left by earlier versions.

#### Scenario: Existing character file
- **WHEN** the application starts with an existing character save file
- **THEN** it leaves the file unchanged and does not load it

#### Scenario: Character changes during a run
- **WHEN** health, stats, equipment or goods change
- **THEN** no character save file is created or modified
