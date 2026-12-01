# Deathless: Return of the Lich Lord

## What the game is

A high-fantasy party RPG with 3D graphics, a fixed isometric camera and pause-able real-time combat, in the style of Dragon Age. The player is a near-god necromancer who was exiled for nearly 200 years. They come back to conquer the world, find it invaded by a rift that unmakes everything, and in the end die to close it. Death is the core resource: the Lich Pool is both the necromancer's health and their magic, and deaths around them refill it. Skills are found, never learned, and they are randomized on every playthrough. Built in Godot 4 with GDScript, Mac first, then Windows.

## Design documents (the source of truth)

All three live in `docs/`:

- `docs/Necromancer RPG Story Bible (working title).md`: the story bible (world, names, characters, factions, plot).
- `docs/Deathless Return of the Lich Lord, Game Design Document.md`: the game design document (how the game plays, rules and numbers).
- `docs/Deathless Prototype and Build Plan.md`: the build plan (engine, milestones, architecture, agent roles).

Anything marked *Proposed* in them is not yet decided. Do not build a proposed item as if it were settled without asking. If the documents contradict each other or the request, stop and ask the user.

## Who the user is and how to talk to them

The user directs the work and judges it by playing the game on this Mac. **They do not read code.** Every explanation to them must be in plain language: say what the game now does and how to see it in the game, never how the code does it. Do not show code, file diffs or stack traces unless asked. When you need a decision, describe the choices in terms of how the game plays.

## Architecture rules

- **Rules are separate from the engine.** All game rules live in `rules/` as plain, typed GDScript classes (`extends RefCounted` or `extends Resource`, with a `class_name`). Rules classes must not depend on scenes, nodes, graphics, input, audio, the scene tree, autoload singletons or `Engine`/`OS` timing. The visible game in `game/` only draws the rules' state and passes on the player's orders.
- **Static typing everywhere.** All GDScript must be statically typed: every variable, parameter and return type. `:=` is allowed where the type is obvious from the right-hand side. The project is set so an untyped declaration is a compile error. The test command loads every script in `rules/` and `game/` and fails on any script error, even in a script no other test uses.
- **A turn clock under real time.** Rules advance in 5-second turns, split into smaller ticks. Durations, cooldowns and the knock-out window are counted in turns.
- **Content as data.** Skills, enemies, items, belts and companions are data files in `content/`, checked against a schema, never hard-coded.
- **Seeded randomness in separate streams.** One seed per playthrough, an independent random stream per system.
- **Deaths as events.** Every death publishes one event carrying who died, their race, whether it was willing, and where.
- **Serializable state.** The whole rules state can be saved and restored.

## Tests

- **Every rule gets an automated test.** The test function name is a plain-English sentence stating the rule, prefixed with `test_` and written in snake_case, for example `test_a_willing_death_feeds_five_times_the_normal_amount`. The user reads the list of test names as the list of rules, so the name must state the rule, not the method being tested.
- Tests use GUT (Godot Unit Test) 9.7.1, installed in `addons/gut/`. Test files go in `tests/`, are named `test_*.gd`, and `extends GutTest`.
- The test command fails if any test is empty (checks nothing) or marked pending, so every name on the list is a rule that was really checked.
- Balance simulations also go in `tests/`.

## Commands

Run all automated tests (no window opens; exit code 0 means everything passed and no script had an error):

```bash
./tools/run_tests.sh
```

Check that the game starts without errors (runs it without a window for a few seconds):

```bash
./tools/check_game_starts.sh
```

Run the game in a window, to play it:

```bash
./tools/run_game.sh
```

Godot is installed at `/Applications/Godot.app`, and `godot` is on the PATH via Homebrew (`/opt/homebrew/bin/godot`), version 4.7.2 standard edition (not .NET). The scripts use `godot` unless the `GODOT` environment variable points elsewhere.

## Folder layout

| Folder | Contents |
| --- | --- |
| `docs` | The three design documents |
| `rules` | The game rules, with no graphics |
| `tests` | Automated tests and balance simulations |
| `content` | Data files for skills, enemies, items and companions |
| `game` | Scenes, input, camera and interface (`game/main.tscn` is the starting scene) |
| `builds` | The latest playable Mac build (contents not stored in Git) |
| `addons` | Third-party Godot add-ons (GUT). Do not edit. |
| `tools` | Command-line scripts for running tests and the game |

## Settled names (from the story bible)

Use these names exactly.

| What | Name |
| --- | --- |
| The world | Ysmere |
| The inhabited continent | The Hearthlands |
| The exile continent | The Deathless Shore |
| The island chain | The Drowned Stair |
| The capital | Concord |
| The alliance that won the war | The Pact of Crowns |
| The original war | The War of the Graves |
| The armada | The Vigil of Salt |
| The necromancer, as the world names them | The Lich Lord |
| The necromancer's cult | The Kept |
| The Null God's cult | The Hollow Choir |
| The rift | The Great Wound |

Other fixed terms: the Lich Pool; the archetypes Lich Priest, Lich Mage and Lich Knight; the races humans, elves, orcs and halflings; the seven avatars of sin (Sloth, Gluttony, Greed, Envy, Wrath, Lust, Pride). The companions are referred to by title (the Thrall, the Blockade Officer, the Last Witness, the High Devotee, the Warband Chief, the Apostate, the Veteran). The necromancer is "they"; the Thrall and the Apostate are "he".

## Agent roles

No agent marks its own work.

- **Planner, builder, recorder:** the main Claude Code session. It plans (for anything larger than a single rule, writes a short plain-language plan for the user to approve first), writes code and tests, updates the design documents, and writes the summary.
- **Reviewer** (`.claude/agents/reviewer.md`): a separate subagent that has not seen the work being written. It checks finished work against the plan, the design documents and these rules.
- **Tester** (`.claude/agents/tester.md`): runs every automated test and confirms the game starts.

## Definition of done (for every task)

A task is not finished until all of these are true:

1. All automated tests pass (`./tools/run_tests.sh`).
2. The reviewer subagent has checked the work and its findings are fixed.
3. The game starts and runs on this Mac (`./tools/check_game_starts.sh`, via the tester subagent).
4. The work is committed to Git with a plain-language message.
5. If a rule changed, the design document is updated in the same task.
6. The user gets a short plain-language summary: what changed, how they can see it in the game, and anything you are unsure about.

## Working habits

- One small task at a time. Ask for a plan approval before anything larger than a single rule.
- Each task is its own commit, so the user can have any task undone whole if they do not approve it after playing.
- Export a Windows build at every milestone from milestone 1 onward.
