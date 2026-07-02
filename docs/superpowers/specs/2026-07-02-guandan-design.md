# Guandan Design

## Goal

Build a playable single-player Guandan game for the Godot 2D game collection. The player sits at the bottom of the table and plays with three AI opponents. The first version should feel like a classic Chinese online card room, with a green table, four seats, visible hand cards for the local player, card backs for AI players, turn prompts, and simple action buttons.

## Scope

Version 1 focuses on a complete playable round rather than full tournament-level rules.

Included:

- Four players using two standard decks including jokers.
- The local player plus three AI players.
- Fixed partnerships: bottom player and top AI are one team; left and right AI are the other team.
- Dealing all 108 cards, 27 cards per player.
- Level display, starting at rank `2`.
- Turn-based play with select, play, pass, hint, and restart actions.
- Core hand recognition and comparison.
- AI that can follow a trick or start a trick with a legal hand.
- Ranking players as they empty their hands.
- Team outcome and a simple level-up result at the end of a deal.

Deferred:

- Tribute, return tribute, and anti-tribute.
- Advanced heart-level wild-card optimization.
- Online multiplayer.
- Chat, emotes, account systems, and matchmaking.
- Saved progress across launches.

## Rule Model

The game uses common Guandan foundations:

- Two decks are shuffled together for 108 cards.
- Four players each receive 27 cards.
- The current level rank starts at `2`.
- Rank ordering treats the current level rank as higher than `A` and lower than jokers for comparison.
- Jokers rank above ordinary cards, with red jokers above black jokers.
- Players play clockwise.
- If a player starts a trick, they may play any recognized hand.
- Other players must either pass or play the same comparable hand type with a higher main rank, except bombs and special bombs can beat ordinary hands.
- When all other active players pass, the last successful player starts the next trick.
- A player who empties their hand receives the next finishing place.
- The deal ends when three players have finished or when the remaining player is determined.

## Supported Hand Types

Version 1 supports these hand types:

- Single card.
- Pair.
- Triple.
- Triple with pair.
- Straight of at least five cards, excluding jokers and duplicate ranks.
- Consecutive pairs of at least three pairs.
- Consecutive triples of at least two triples.
- Bombs of four or more cards with the same rank.
- Straight flush of at least five cards.
- Four jokers as the strongest bomb.

The first version treats the heart-level card as an ordinary level card. It is displayed distinctly so the interface leaves room for later wild-card support, but it is not used as a universal substitute in hand recognition.

## Comparison Rules

Rules are centralized in a `guandan_rules.gd` module so UI and AI code do not duplicate card logic.

Comparison behavior:

- Same ordinary hand types compare by main rank and must have the same structural length where applicable.
- Bombs can beat ordinary non-bomb hands.
- Larger bombs beat smaller bombs by card count first, then rank.
- A straight flush beats ordinary bombs below the configured threshold and loses to stronger special bombs.
- Four jokers beat every other hand.
- Illegal selections cannot be played and should show a concise feedback message.

For version 1, the exact straight-flush-versus-bomb threshold will be explicit in the rules code and tests. The recommended rule is: straight flush beats ordinary five-card-or-smaller bombs, while six-card-or-larger bombs beat straight flushes.

## AI Behavior

AI should be predictable and fast enough to make the table feel alive.

When following a trick:

- Generate legal candidate hands that match or beat the current table hand.
- Prefer the lowest hand that can beat the current hand.
- Avoid bombs unless no ordinary response exists or the current hand is already a bomb.
- Pass when no legal response is available.

When starting a trick:

- Prefer low singles, pairs, or triples.
- Prefer combinations that reduce hand size without spending bombs early.
- Use bombs only when the AI has no smaller useful opening.

This is intentionally not expert-level. It should produce a playable game, not a perfect opponent.

## Interface

The scene should be a single Godot 2D table under:

- `games/guandan/scenes/Main.tscn`
- `games/guandan/scripts/main.gd`
- `games/guandan/scripts/card_model.gd`
- `games/guandan/scripts/guandan_rules.gd`
- `games/guandan/scripts/ai_player.gd`

The table layout:

- A restrained green felt background fills the viewport.
- Four seat areas surround the center table.
- The bottom hand is shown face up in a fanned horizontal row.
- AI hands use card backs and count labels.
- The center shows the latest played cards and player name.
- A compact top HUD shows current level, active player, team status, and result text.
- A right-side action strip contains play, pass, hint, and restart buttons.

Interaction:

- Clicking a bottom card toggles selection and raises the card visually.
- `Play` validates the selected cards and either commits the move or shows an error.
- `Pass` is disabled when the player is opening a new trick.
- `Hint` selects the smallest legal response when following, or a simple low opening when leading.
- `Restart` deals a fresh game.

The visual style should evoke older Chinese online card rooms such as Lianzhong: readable card faces, green table, clear seats, and functional controls. It should not rely on external copyrighted artwork.

## State Flow

The main game state has these phases:

- `DEALING`: create and shuffle the deck, assign hands, reset ranking and trick state.
- `PLAYER_TURN`: wait for local player selection.
- `AI_TURN`: resolve one AI action after a short delay.
- `TRICK_CLEAR`: clear center cards and pass control to the trick winner.
- `ROUND_OVER`: show final ranking and team result.

Important state data:

- `players`: four player records with name, team, hand, seat, and finished place.
- `current_player_index`.
- `current_level_rank`.
- `last_play`: the active hand to beat.
- `last_play_player_index`.
- `passed_player_indices`.
- `finished_order`.
- `selected_card_indices`.

## Testing

Automated tests should cover the riskiest logic before implementation:

- Deck construction creates 108 cards and two copies of each standard card plus jokers.
- Sorting respects level rank ordering.
- Rule recognition identifies each supported hand type.
- Illegal hands are rejected.
- Same-type comparison works for singles, pairs, straights, consecutive pairs, and bombs.
- Bomb hierarchy handles ordinary bombs, straight flush, and four jokers.
- AI can produce a legal follow-up hand or pass.

Static project tests should also confirm:

- Guandan scene and scripts exist.
- The main scene references the expected script.
- The main script exposes play, pass, hint, restart, deal, and AI-turn functions.
- `project.godot` points to `games/guandan/scenes/Main.tscn` while this game is under development.

Manual verification:

- Run the static test suite.
- Run Godot headless for script parsing.
- Launch the game and play at least one deal through local player and AI turns.

## Non-Goals

- Perfect competitive Guandan AI.
- Full official tournament rule coverage.
- Animated avatars or social-room features.
- Networked multiplayer.
- Mobile-specific touch optimization.

## Success Criteria

The first version is successful when:

- A user can launch the game and immediately play Guandan against three AI players.
- The local player can select cards, play valid hands, pass when allowed, and use hints.
- AI players take turns without blocking the game.
- The game detects finishing order and shows a team result.
- The table looks like a classic online card room rather than a generic debug UI.
- Automated tests cover the card model, rule comparison, and expected scene/script structure.
