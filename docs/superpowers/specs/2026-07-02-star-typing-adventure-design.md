# Star Typing Adventure Design

## Goal

Build a small Godot 4 typing practice game for children ages 7-10. The game teaches English keyboard letters and simple words through a friendly falling-star collection loop.

## Audience

The player is a young child who may still be learning key locations and short English words. The game should feel encouraging, readable, and forgiving. It should reward correct typing clearly without making mistakes feel harsh.

## Core Game Loop

Stars fall slowly from the top of the screen. Each star displays one target: either a single lowercase letter or a short English word.

The player types on the keyboard:

1. Typed characters appear in a current input display.
2. If the current input matches the start of any visible target, matching progress is highlighted.
3. When the current input equals a full target, that star is collected.
4. Collected stars increase score and combo, then disappear with a positive visual response.
5. Stars that reach the bottom reduce energy slightly and disappear.
6. When energy reaches zero, the round ends and a results panel appears.

The first screen should be the playable experience, not a marketing or instruction page.

## Difficulty Progression

Difficulty is mixed and score-based:

- Stage 1: single letters, such as `a`, `k`, `m`, `s`
- Stage 2: 2-4 letter words, such as `cat`, `sun`, `book`, `jump`
- Stage 3: 3-6 letter common words, such as `apple`, `happy`, `planet`

As score increases:

- Spawn interval decreases gradually.
- Falling speed increases gently.
- Maximum simultaneous stars increases from a small number to a moderate number.
- Longer words become more likely, but single letters can still appear as quick wins.

The progression should never become punishing. The target player should be able to survive long enough to practice.

## Game States

The game has three states:

- Start: shows the title and a clear play button.
- Playing: shows falling stars, current input, score, combo, energy, and accuracy.
- Results: shows final score, best combo, accuracy, and a retry button.

The game should be playable entirely by keyboard once started. Mouse or touch can also activate visible buttons.

## Input Rules

The first version accepts lowercase English letters only. Physical uppercase input should be normalized to lowercase.

- Letter keys append to current input.
- Backspace removes the last character.
- Enter can clear the current input if needed.
- Invalid keys are ignored.
- Correct partial matches highlight the matching target text.
- A completed target is resolved immediately.
- Wrong input is allowed briefly, but the input display gives a small shake or color feedback.

If multiple visible targets match the typed input, the game completes the lowest or most urgent matching star first.

## Scoring

Scoring should be simple:

- Single letter: 10 points
- Short word: 20-40 points based on length
- Longer word: 50+ points based on length
- Consecutive correct completions increase combo
- Missing a star resets combo

Accuracy is calculated from completed targets and typing errors. The results screen should show it as a friendly percentage.

## Visual Design

Use a bright children's game style with clear contrast:

- Deep blue starry background
- Large, readable target text
- Colorful star shapes made with Godot 2D nodes or simple drawn polygons
- Soft collection animation
- Calm feedback for mistakes

The UI should avoid dense explanations. Labels should be short, such as `Score`, `Combo`, `Energy`, `Great!`, and `Try again!`.

## Scene And Script Structure

Create a Godot 4 project with this structure:

- `project.godot`: Godot project file.
- `scenes/Main.tscn`: main game scene.
- `scenes/FallingWord.tscn`: reusable falling target scene.
- `scripts/main.gd`: game state, spawn loop, scoring, input, results.
- `scripts/falling_word.gd`: target display, falling motion, match highlight, collect and miss events.
- `scripts/word_bank.gd`: word lists and difficulty-based target selection.
- `assets/`: optional generated or hand-made assets if needed.

Keep scripts focused and small. The first version should use built-in Godot drawing and controls rather than requiring external art.

## Error Handling

The game should handle edge cases without crashing:

- No visible targets: continue spawning.
- Current input has no match: show gentle wrong-input feedback and allow correction.
- Window resized: UI and play area remain usable.
- Results retry: fully resets score, combo, energy, input, and active stars.

## Testing And Verification

Manual verification is enough for the first version:

- Open the project in Godot 4.
- Run the main scene.
- Confirm the start screen appears.
- Start a round and type several letters and words.
- Confirm correct matches collect stars and update score/combo.
- Confirm missed stars reduce energy.
- Confirm energy reaching zero opens the results panel.
- Confirm retry starts a fresh round.

If command-line Godot is available, verify the project can launch without script parse errors.

## Non-Goals For Version 1

- Online leaderboard
- User accounts
- Full localization
- Custom audio production
- Advanced lesson editor
- Mobile keyboard support
- Complex enemy or combat mechanics

