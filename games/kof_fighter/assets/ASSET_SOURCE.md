# kof_fighter asset sources

This game is a KOF'97-style 1v1 fighter built with data-driven design patterns
distilled from the reverse-engineered kof97react project. The gameplay remains
code/data driven; character presentation now uses OpenGameArt fighter sprites
with the procedural skeleton kept as a fallback.

## Character sprites

- Name: Animated Stick Figure Character 2D Free CC0
- URL: https://opengameart.org/content/animated-stick-figure-character-2d-free-cc0
- Mirror: https://rgsdev.itch.io/animated-stick-figure-character-2d-free-cc0
- License: CC0, as stated on the OpenGameArt asset page.
- Usage: Shared fighter frame set for the player and enemy. The scene tints the
  same stickman frames blue/red so both duelists stay readable.
- Local frame directory: `assets/fighters/stickman/`
- Key frames used by KOF move mappings:
  - `fighter_Idle_0001.png` through `fighter_Idle_0008.png` for idle.
  - `fighter_run_0017.png` through `fighter_run_0024.png` for movement.
  - `fighter_jump_0043.png` through `fighter_jump_0047.png` for jumps.
  - `fighter_hit_0048.png` through `fighter_hit_0051.png` for hit stun.
  - `fighter_combo_0064.png` through `fighter_combo_0082.png` for punches,
    specials, and super poses.
  - `fighter_air_attack_0062.png` and `fighter_air_attack_0063.png` for kicks
    and rising attacks.

## Rendering notes

`KofPoseAnimator` loads the PNG sequence at runtime with
`Image.load_from_file()`, maps KOF move ids to small frame groups, and hides the
fallback Line2D skeleton when the sprite frames are available.
