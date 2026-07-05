# kof_fighter asset sources

This game is a KOF'97-style 1v1 fighter built with data-driven design patterns
distilled from the reverse-engineered kof97react project. The MVP uses
procedurally drawn stick-figure skeletons (see `scripts/pose_animator.gd`) so no
external art is required to run; the `KofPoseAnimator.set_sprite_pack()` seam is
reserved for a later task that swaps in OpenGameArt CC0 sprite sheets without
touching the fighter code.

## Planned CC0 sources (not yet wired in)

The following OpenGameArt CC0 packs are candidate sprite sources for the
post-MVP "vector -> sprites" swap task:

- Name: Animated Stick Figure Character 2D Free CC0
- URL: https://opengameart.org/content/animated-stick-figure-character-2d-free-cc0
- Author/uploader: (see asset page)
- License: CC0, as stated on the OpenGameArt asset page.
- Usage: Base idle/walk/jump/attack frames for the hero skeleton replacement.

- Name: CC0 Resources (8-bit beat-em-up character sprite sheet)
- URL: https://opengameart.org/content/cc0-resources
- Author/uploader: (see asset page)
- License: CC0, as stated on the OpenGameArt asset page.
- Usage: Alternate pixel-art fighter sprites for a second character.

- Name: Fighting Game Pixel Art Sprite Pack with Sample Code (CC0)
- URL: https://www.reddit.com/r/gameassets/comments/fhho9x/fighting_game_pixel_art_sprite_pack_with_sample/
- Author/uploader: (see post)
- License: CC0, as stated in the post.
- Usage: 3-character pack with 8 animation sets each, candidate for full move
  coverage (idle/walk/jump/crouch/punch/kick/hit/block).

## MVP rendering

All MVP visuals are drawn at runtime by `KofPoseAnimator` (a stick-figure
skeleton of Line2D nodes). No image files are shipped with the MVP.
