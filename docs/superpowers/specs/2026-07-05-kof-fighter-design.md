# KOF'97-style fighter — design spec

## Goal

Reproduce the engine architecture of `zzhouhe/kof97react` (M68K reverse
engineering of SNK's KOF'97 P1-ROM) as a Godot 4.7 1v1 fighter, then add the
content layer the original repo deliberately omits (motion inputs, power gauge,
AI, round/match flow). The MVP must be a playable, winnable best-of-3 match.

## Scope

In:
- 1v1 vs AI, best-of-3 rounds, KO/time-over resolution
- Tick-driven frame-data engine with hitstop (impact freeze)
- Data-driven moves (.tres-shaped Resources, KOF Mov bytecode analogue)
- Type-tagged hitboxes (BODY/ATTACK/THROW/CLASH) with per-frame active flags
- Motion input parsing (qcf/hcb-f + button), normals, specials, super
- Power gauge -> stocks -> MAX mode; super costs stock
- Procedural stick-figure renderer with a sprite-pack swap seam
- Effect factory (hit spark / block spark / screen shake / power-max aura)

Out of scope (post-MVP):
- OpenGameArt CC0 sprite swap (seam exists; task deferred)
- Block mechanics (crouch reduces hurtbox only)
- Throws, clashes, projectiles as separate entities
- Netcode / replays
- Second character (both fighters share the hero table)

## Design patterns distilled from kof97react

| # | KOF original | Godot implementation |
|---|---|---|
| 1 | One Object pool, update-by-level, draw-by-z | `KofFighter` entity; effects pooled under EffectSpawner |
| 2 | 6-byte Mov bytecode frame records | `FrameData` Resource (span/hitboxes/vel/sound/effect/cancel) |
| 3 | State = (ChCode, ActCode); change id resets cursor | `current_move_id` + `MoveInterpreter.play()` |
| 4 | Tick-driven SpanTime + FreezeDelay hitstop | `_physics_process` 60Hz; `hitstop_ticks` gates advance |
| 5 | Up to 4 type-tagged boxes, bitfield-active | `hitboxes: Array[HitBox]`, `HitBox.box_type` + `active` |
| 6 | RecoveryFlags cancel bitfield | `FrameData.cancel_flags` (NORMAL/SPECIAL/SUPER) |
| 7 | ExtendEffectRoutineTable | `EffectSpawner.spawn(id, pos, facing)` factory |
| 8 | POWER MAX visual only; logic in P2-ROM | `PowerGauge` Resource (gain/spend/is_max) |

The motion parser and AI are NOT in kof97react's P1-ROM (they live in the
unbundled P2-ROM), so those systems are implemented from scratch.

## Gameplay design

### Match flow (KofMatch)
`enum RoundState { INTRO, FIGHT, KO, TIME_OVER, ROUND_OVER, MATCH_OVER }`.
INTRO (1.6s, "Round Start") -> FIGHT (60s timer) -> KO or TIME_OVER (2-2.4s) ->
ROUND_OVER (2s, awards round) -> next round or MATCH_OVER (4s) -> restart.

### Fighter state (KofFighter)
Holds `MoveInterpreter`, `PowerGauge`, health/facing/combo_count. Per tick:
consume controller's `request_move` (with cancel-window check) -> interpreter
advances (hitstop-gated) -> apply frame velocity delta -> gravity -> clamp to
stage/floor -> drive the pose animator.

### Hit resolution (HitSystem)
Each tick, resolve_hits(attacker, defender): collect attacker's active ATTACK
boxes and defender's BODY boxes (with an implicit capsule fallback), AABB
overlap -> apply damage/knockback, hitstop on both, spark spawn, power gain,
combo track. `landed_targets` prevents multi-hit per move.

### Motion inputs (InputParser)
24-tick rolling direction history in numpad notation; `matches_motion()` walks
the motion's tail against the history (skipping neutrals). `direction_from_axes`
flips with facing so the same motion works both ways.

### Power gauge (PowerGauge)
0..100 gauge -> converts to 0..3 stock -> MAX mode at 3 stock + full gauge.
Gain on attack hit (6) / being hit (8). Supers spend 1 stock. Aura toggles on
MAX entry/exit.

### AI (AiController)
State machine re-evaluated every 0.4-0.9s: APPROACH/POKE/ATTACK/RETREAT/DEFEND/
ANTI_AIR, driven by distance, player's current move id, own health and power
stock. Reactions throttled (0.12-0.28s) so it isn't frame-perfect.

## Testing

Static contract tests in `tests/test_static_project.py` (`test_kof_fighter_*`)
assert: file existence, class_name declarations, exported fields, function
signatures, scene node presence, main_scene config. 98 tests total, all green.
Godot headless `--quit` confirms no parse/compile errors.
