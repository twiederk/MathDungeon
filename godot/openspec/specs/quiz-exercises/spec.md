# Quiz Exercises Specification

## Purpose
Defines the question/answer exercises (arithmetic, number riddles, vocabulary, German word forms) that the player must solve during an enemy encounter, and how the quiz dialog selects, presents and checks them.

## Requirements

### Requirement: Exercise structure
The system SHALL represent every exercise as a question text and an expected result string, and an answer SHALL be correct only if it equals the result string exactly.

#### Scenario: Exact match
- **WHEN** the player submits text equal to the exercise result after trimming surrounding whitespace
- **THEN** the answer is treated as correct

#### Scenario: Non-matching or empty answer
- **WHEN** the submitted text differs from the result (comparison is case-sensitive)
- **THEN** the answer is treated as incorrect
- **WHEN** the trimmed text is empty
- **THEN** nothing happens (no penalty, no check)

### Requirement: Exercise type selection per enemy
The system SHALL create each exercise by picking one entry at random from the encountered enemy's arithmetic type list (the hard-difficulty list if hard mode is active and that list is non-empty) and invoking the matching generator.

#### Scenario: Multiple types configured
- **WHEN** an enemy lists several arithmetic types
- **THEN** each new exercise uses a randomly chosen type from that list

#### Scenario: Maximum number passed through
- **WHEN** the type is addition, subtraction, division, digit sum or next number
- **THEN** the enemy's maximum number (hard value on hard difficulty) bounds the generated numbers

### Requirement: Addition, subtraction and next-number exercises
The system SHALL generate German-language questions "Was ist das Ergebnis von A + B?", "... A - B?" and "Was ist die nächste Zahl nach N?" with non-negative results within the maximum number.

#### Scenario: Addition
- **WHEN** an addition exercise is created with maximum M
- **THEN** A is in 0..M, B is in 0..(M−A), and the result is A+B (never above M)

#### Scenario: Subtraction
- **WHEN** a subtraction exercise is created with maximum M
- **THEN** the minuend is in 1..M, the subtrahend is in 0..minuend, and the result is non-negative

#### Scenario: Next number
- **WHEN** a next-number exercise is created with maximum M
- **THEN** the number is in 0..M and the result is number+1

### Requirement: Multiplication and division exercises
The system SHALL generate multiplication ("A * B"), exact division ("A : B") and division-with-remainder exercises.

#### Scenario: Multiplication
- **WHEN** a multiplication exercise is created by the quiz dialog
- **THEN** both factors are in 0..10 and the result is their product (the enemy's maximum number is not used)

#### Scenario: Exact division
- **WHEN** a division exercise is created with maximum dividend M
- **THEN** the divisor is 1..10, the quotient is at least 1 (up to M÷divisor), the dividend is divisor×quotient, and the result is the quotient

#### Scenario: Division with remainder
- **WHEN** a remainder exercise is created
- **THEN** the divisor is 1..10 and the dividend is 1..divisor×10
- **AND** the result is "Q" if there is no remainder, otherwise "Q Rr" (e.g. "7 R2")

### Requirement: Times-table and digit-sum exercises
The system SHALL ask for complete small times-table rows and for digit sums.

#### Scenario: Times table
- **WHEN** a times-table exercise is created
- **THEN** the question is "Wie lautet die Ner Reihe des kleinen Einmaleins?" for N in 1..10
- **AND** the result is the ten products N·1..N·10 separated by single spaces

#### Scenario: Digit sum
- **WHEN** a digit-sum exercise is created with maximum M
- **THEN** the number has between 3 and M digits, is shown in formatted form, and the result is the sum of its digits

### Requirement: Number riddles
The system SHALL generate "Meine Zahl ..." riddles of seven kinds chosen uniformly at random, each with a single numeric answer.

#### Scenario: Riddle kinds
- **WHEN** a number riddle is created
- **THEN** it is one of: next tens number above a number (100–990); half of an even number minus 2..10; half of an even number (400–1000); one more than the largest 1-, 2- or 3-digit number (answers 10, 100, 1000); a number with three equal digits in a hundred-range (111…999); one less than 10, 100 or 1000; a number between hundreds having only a one and a ten (111, 211 … 911)

### Requirement: English vocabulary exercises
The system SHALL ask for translations from word lists loaded from text files, either all vocabulary or colors only, depending on the enemy's arithmetic type.

#### Scenario: Direction of translation
- **WHEN** a vocabulary exercise is created
- **THEN** with about 90% probability it asks "Wie lautet das englische Wort für: <German>?" expecting the English word
- **AND** with about 10% probability it asks "Wie lautet das deutsche Wort für: <English>?" expecting the German word

#### Scenario: Empty dictionary
- **WHEN** no vocabulary was loaded
- **THEN** the question is "Keine Vokabeln verfügbar" with an empty result

### Requirement: German word-form exercises
The system SHALL ask German grammar questions drawn uniformly from four categories loaded from data files.

#### Scenario: Categories
- **WHEN** a German word-forms exercise is created
- **THEN** it is one of: verb forms (er/sie/es present, or plural past of an infinitive), past participle after "ich habe", noun singular→plural or plural→singular, or a free-form question/answer pair from the word-form file

### Requirement: Quiz dialog correct-answer flow
The system SHALL damage the enemy when the player answers correctly and then continue or end the fight.

#### Scenario: Correct answer, enemy survives
- **WHEN** the answer is correct and the enemy still has hit points
- **THEN** the correct-answer counter of the game session increases, the enemy takes the current character's damage (reduced by armor, minimum 1), and a new exercise is shown prefixed with "Richtig!!!"

#### Scenario: Correct answer defeats enemy
- **WHEN** the answer is correct and the enemy's hit points reach 0
- **THEN** the enemy's score is added, the defeat is tracked for achievements, the enemy is removed and the dialog closes
- **AND** defeating the "Ender Dragon" switches to the victory dialog

### Requirement: Quiz dialog wrong-answer, timeout and game over
The system SHALL punish incorrect answers and timeouts by damaging the player with the enemy's damage value.

#### Scenario: Wrong answer
- **WHEN** the answer is incorrect and the player survives
- **THEN** the player loses the enemy's damage in hit points and the same exercise is repeated with "Nicht ganz. Versuch es nochmal:"

#### Scenario: Time limit
- **WHEN** the enemy has a time limit
- **THEN** a progress bar fills over that time and, when it expires, the player takes the enemy's damage and a new exercise appears prefixed "*** Zeitlimit überschritten ***" with the timer restarted
- **WHEN** an enemy has no time limit
- **THEN** the progress bar is hidden and no timer runs

#### Scenario: Player dies
- **WHEN** the player's hit points reach 0 from a wrong answer or timeout
- **THEN** the answer input is hidden and the message "Du hast alle Lebenspunkte verloren." is shown, with a name-entry button if the score is a highscore, otherwise a button back to the start menu

### Requirement: Surprise attack
The system SHALL give the player a free hit when an encounter is a surprise attack.

#### Scenario: Surprise attack survives
- **WHEN** the dialog opens with a surprise attack
- **THEN** the enemy takes 1 damage (reduced by armor, minimum 1) and the question is prefixed with "!!!ÜBERRASCHUNGSANGRIFF!!!"

#### Scenario: Surprise attack kills
- **WHEN** the surprise damage reduces the enemy to 0 hit points
- **THEN** the enemy is defeated immediately and the dialog never becomes visible

### Requirement: Dialog presentation
The system SHALL pause world simulation while the quiz is open, show the enemy's name and stats, and keep the answer field focused.

#### Scenario: Opening
- **WHEN** the dialog opens for an enemy
- **THEN** the game display state becomes quiz dialog, the enemy's configured name is shown above the health meter, enemy hit points, max hit points, damage and armor are shown, and the health display updates as the enemy is hurt
