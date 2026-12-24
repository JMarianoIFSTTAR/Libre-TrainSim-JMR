# Animation System (Godot 4.7 fork)

> **Fork note.** This doc was written 2026-12-23 against the JMR fork. Script
> paths, node names and animation timings below were read from the actual
> sources (`Wagon.gd`, `Player.gd`, `door_state.gd`, `JFR1_Red.tscn`); nothing
> was invented. The "Known issues" section lists audit findings with locations,
> not fixes that have already been applied.

The game uses three independent animation areas:

| Area | Tool | Files |
|------|------|-------|
| Passenger doors | `AnimationPlayer` (one `anims/open` track), state machine `DoorState` (RefCounted) | `Data/Scripts/Wagon.gd`, `Data/Scripts/Enums/door_state.gd`, train `.tscn` files |
| Pantograph | `AnimationPlayer` (`anims/Up`, played forward/backward) | `Data/Scripts/Wagon.gd`, `Data/Scripts/Player.gd` |
| Signal aspects (Hp/Vo) | `AnimationTree` + `AnimationNodeStateMachine` via `travel()` | `Resources/SignalTypes/Hp/Form/*`, `Vo/Form/*` |

---

## 1. Passenger doors

### Scene layout (per wagon)

Each wagon embeds two `AnimationPlayer` nodes under `$Doors`, named
`DoorLeft` and `DoorRight`. Each player has **one** animation, `open`
(e.g. `JFR1_Red.tscn`, `anims/open = SubResource(8/9)`).

The door panels are sibling `MeshInstance3D` nodes of the players (not
children); the animation drives each panel through a relative
`NodePath("DoorR1:translation")` value track:

- `0.0 – 1.0 s` — lift the panels on the Z axis (1.51 -> 1.57 m)
- `1.0 – 4.0 s` — slide the panels sideways on the X axis (closing the gap)

So the full open/close cycle is **4.0 s** and is defined purely by the
animation. There is no per-train "door closing time" attribute anymore.

### State machine — `DoorState` (`Data/Scripts/Enums/door_state.gd`)

`DoorState` is a `RefCounted` (not a Node). States:

```
CLOSED -> OPENING -> OPENED -> CLOSING -> CLOSED
                 \-> HALTED (documented, never used in code)
```

- `Wagon.gd` keeps two instances: `door_left`, `door_right`
  (Wagon.gd:15-16).
- `Wagon.register_doors()` connects each player's `animation_finished`
  signal to `door_state._on_animation_transition_finished()`
  (Wagon.gd:242-243).
- On `animation_finished("open")` the matched state is committed:
  `OPENING -> OPENED`, `CLOSING -> CLOSED` (door_state.gd:86-92).
- `state_changed` is emitted on every transition.
- The pathfinding (`Person.gd:179-181`) only boards when the matching
  door side `is_opened()`.

### Call chain

```
Player.open_left_doors/close_left_doors/...
  -> Wagon.open_left_doors() ...
     -> _open_side_doors(door_left, $Doors/DoorLeft)
        -> _animate_side_door(anim, player.get_node("Sound/DoorsOpen"))
           -> anim.play("open") | anim.play_backwards("open")
```

`_animate_side_door` (Wagon.gd:246-257) is guarded by
`if not animation.is_playing()`. The playing animation "open" is replayed
backwards to close, so a single track doubles as open+close.

### Known issues (from the audit)

| # | Severity | Issue | Location |
|---|----------|-------|----------|
| A1 | High | `force_close_doors()` sets the state to CLOSED **without** playing the close animation -> visual/state desync (doors look open, state says closed). Used by both tutorials (`SignalTutorialScript.gd:25`, `SafetyTutorialScript.gd:31`), debug key (Player.gd:396) and Player.gd:1807. Self-aware TODO at Wagon.gd:290. | Wagon.gd:292-294 |
| A2 | Medium | `assert(false, ...)` in `_animate_side_door` (Wagon.gd:256) plus `assert` in `DoorState.open()/close()` (door_state.gd:47,58) abort the scene in debug builds on double-request. The state comments document OPENING->CLOSING / CLOSING->OPENING, which the code never uses. | Wagon.gd:246-257, door_state.gd:45-60 |
| A3 | Medium | While OPENING or CLOSING it is impossible to reverse: close requires `is_opened()`, open requires `is_closed()`. With a 4 s animation a wrong button press locks the door for the whole cycle. | Wagon.gd:260-271 |
| A4 | Low | `player.get_node("Sound/DoorsOpen")` is resolved on every call with no guard before `_animate_side_door` (the null check happens inside, on the argument). | Wagon.gd:262,269 |
| A5 | Low | The HALTED state ("power cut-off / pantograph down") is documented but never entered by any code — dead feature. | door_state.gd:18-22,67-68 |

---

## 2. Pantograph

### Player side (`Player.gd:1033-1059`)

- `pantograph`     — bool, up/down ("use this one to check if up").
- `pantographUp`   — bool, "is rising".
- `pantographTimer`, `pantographTime` (default 5 s).
- `check_pantograph(delta)` (called from `_process`, Player.gd:369):
  - toggle on input -> `pantographUp = !pantographUp`, resets timer;
  - while `pantograph != pantographUp`: count the timer; `pantograph` drops
    to `false` **immediately** when going down (Player.gd:1052-1053);
    after `pantographTime` `pantograph = pantographUp`.

### Wagon side (`Wagon.gd:200-211`)

`Wagon.check_pantograph()` runs from the wagon's own `_process` (only
`if pantographEnabled`). It edge-triggers the `$Pantograph/AnimationPlayer`
`"Up"` animation:

- raise: `if not lastPantographUp and player.pantographUp -> play("Up")`
- lower: `if lastPantograph and not player.pantograph -> play_backwards("Up")`

The `Up` animation (`JFR1_Red.tscn` SubResource 10) is 5.0 s long with the
actual lift timed at 4.5 s (rotation_degrees + translation tracks on the
three pantograph sub-meshes).

### Known issues (from the audit)

| # | Severity | Issue | Location |
|---|----------|-------|----------|
| B1 | High | Asymmetric triggering: raise follows `pantographUp`, lower follows `pantograph` — but `pantograph` is already `false` on the same frame the toggle goes down (Player.gd:1052-1053), and only snaps back to `pantographUp` after the 5 s timer. The wagon therefore starts the down animation immediately, while the player flag needs 5 s to confirm — there never was a "pause". | Player.gd:1050-1055, Wagon.gd:208-209 |
| B2 | Medium | `lastPantograph`/`lastPantographUp` (Wagon.gd:200-201) are never re-initialized if `pantographEnabled` toggles false->true mid-game: the first raise after enabling is not detected. | Wagon.gd:200-211 |
| B3 | Low | No fade and no explicit reset before `play("Up")` if the animation is mid-walk (relevant if `pantograph` is toggled during a raise). | Wagon.gd:205-209 |

---

## 3. Signal aspects — reference pattern (AnimationTree)

`HpForm.tscn` defines an `AnimationNodeStateMachine` with states
`Hp0/Hp1/Hp2`, 6 transitions and `start_node = Hp0`
(HpForm.tscn:102-110), accessed through
`AnimationNodeStateMachinePlayback`. `ScriptingHpForm.gd` drives it
_eventually_ with `anim_fsm.travel("Hp1"/"Hp2"/"Hp0")` — no polling, the
state machine lives in the scene and the script only requests targets.

This is the recommended pattern whenever an animation grows several
discrete states; the doors currently don't need it (single track replayed
backwards).

---

## 4. Train scene organisation (JFR1_Red.tscn / JFR1_Grey.tscn)

- Each train scene carries **8 duplicated animation sub-resources**
  (6 door tracks + 2 pantograph tracks) that are structurally identical
  and only differ by the base transforms of the panels. Factorable into a
  reusable "door" scene instantiated per side.
- Door tracks use relative `NodePath("DoorR1:translation")` on sibling
  meshes: works but is name-dependent and fragile.
- Door meshes are siblings of their `AnimationPlayer`, not children —
  harder to transform consistently.
- The example trains still use the legacy 3.x scene format
  (`format=2`, `type="Spatial"`); Godot 4.7 remaps at load, new trains
  should use native 4.x names (`Node3D`, `MeshInstance3D`, ...).

---

## Recommended priorities

1. Fix `force_close_doors()` (A1): play the close animation (or seek the
   end and stop) before committing CLOSED.
2. Replace the door `assert`s (A2) with `Log.warn(...)` + return — one
   single error channel for the codebase — and allow reversing
   OPENING<->CLOSING (A3).
3. Align the pantograph trigger on one flag (`pantographUp` only) and
   reset `lastPantograph*` on enable change (B1, B2).
4. Wire or remove HALTED (A5).
5. Factor door animations into a reusable wagon-door scene (reduces
   duplication across train `.tscn` files).
