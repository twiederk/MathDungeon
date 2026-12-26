# Spec Delta

## MODIFIED Requirements

### Requirement: Goods inventory
The system SHALL store goods in a list. Healing potions can be added only if the resource is of healing-potion type and are counted and consumed one at a time. Other goods (Enderauge, Feuerzeug) are added through equip_good; the character counts Eyes of Ender by id "eye_of_ender" and has a lighter if a good with id "lighter" exists. Inventory changes SHALL still be notified without dedicated Eye of Ender or lighter signals.

#### Scenario: Add non-potion as potion
- **WHEN** a non-potion good is passed to add_potion
- **THEN** it is rejected

#### Scenario: Eye of Ender count
- **WHEN** two Eyes of Ender are equipped
- **THEN** the eye count is 2 and inventory change is notified
