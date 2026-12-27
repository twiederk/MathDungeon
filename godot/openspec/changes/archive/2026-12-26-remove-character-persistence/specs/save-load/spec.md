# Spec Delta

## ADDED Requirements

### Requirement: Character state is not persisted
The system SHALL keep character state in memory only. It SHALL NOT read, create, update, list, or delete character save files, including files left by earlier versions.

#### Scenario: Existing character file
- **WHEN** the application starts with an existing character save file
- **THEN** it leaves the file unchanged and does not load it

#### Scenario: Character changes during a run
- **WHEN** health, stats, equipment, goods or companions change
- **THEN** no character save file is created or modified

## REMOVED Requirements

### Requirement: Character save location
**Reason**: Characters are no longer persisted.
**Migration**: Existing character files remain untouched and are ignored.

### Requirement: Saved character data
**Reason**: Characters are no longer persisted.
**Migration**: Character data remains in memory for the current run.

### Requirement: When saving happens
**Reason**: Character changes no longer trigger saves.
**Migration**: Character changes apply only to in-memory state.

### Requirement: Loading and defaults
**Reason**: Saved characters are no longer loaded.
**Migration**: Start a fresh procedural character for each run.

### Requirement: Default character
**Reason**: Startup no longer reads or creates a default save.
**Migration**: A usable character is initialized in memory.

### Requirement: Character selection and reload
**Reason**: There is no saved character to reload or select.
**Migration**: The menu retains the in-memory character until a new run starts.

### Requirement: Generic mode character
**Reason**: Generic characters are no longer saved.
**Migration**: A fresh in-memory procedural character is created on each successful run start.
