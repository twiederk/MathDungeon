# Spec Delta

## MODIFIED Requirements

### Requirement: Dialog presentation
The system SHALL pause world simulation while the quiz is open, show the enemy's name and stats, and keep the answer field focused.

#### Scenario: Opening
- **WHEN** the dialog opens for an enemy
- **THEN** the game display state becomes quiz dialog, the enemy's configured name is shown above the health meter, enemy hit points, max hit points, damage and armor are shown, and the health display updates as the enemy is hurt
