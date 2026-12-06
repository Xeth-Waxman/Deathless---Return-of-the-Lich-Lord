# Deathless: Prototype and Build Plan

Nov 30, 2026 · @Xeth Waxman

## Recommendation

Build in Godot 4 on the Mac, written in GDScript by AI agents, with the game's rules kept separate from the graphics, and start with a single fight that proves the Lich Pool loop.

- **Engine.** Godot 4. Its project files are plain text, it runs from the command line, it costs nothing, and it runs natively on the Mac.
- **Platform.** Mac first, Windows second. Both are desktop targets that Godot exports to from one project.
- **Team.** One person directing a workforce of AI agents. You decide what the game should do and judge it by playing; the agents write, test and review all the code.
- **First slice.** One room, one fight, placeholder art. Casting spends the Lich Pool, kills refill it at the race rates, and a companion can be knocked out, revived while knocked out, or raised after dying.
- **Order of work.** Rules and combat first, then skills and randomization, then companions, then the world, then the ritual and reputation. Story content comes last.

This plan is written for a builder with almost no coding experience. Every step is designed so that progress can be judged without reading code.

## Engine choice

Godot 4 is the best fit for this project, mainly because of how it works with an AI coding agent. Unity is a sound second choice. Unreal is the wrong tool here.

|  | Godot 4 | Unity 6 | Unreal Engine 5 |
| --- | --- | --- | --- |
| Cost | Free and open source, with no fees or royalties | Free under $200,000 of revenue and funding; above that, Pro at $2,310 per seat per year | Free to use; 5% royalty on lifetime gross revenue above $1 million |
| Current version | 4.7, with 4.7.2 released in August 2026 | Unity 6 | Unreal Engine 5, with Unreal Engine 6 announced |
| Languages | GDScript or C# | C# | C++ and Blueprints |
| Project files | Plain text scenes and resources that an AI agent can read and edit | Text files, but written for the editor more than for people | Mostly binary assets; Blueprints cannot be edited as text |
| Fit for an isometric party game | Good; light, fast to iterate, built-in navigation | Very good; the most tutorials, tools and bought-in assets for this genre | Capable but heavy; aimed at high-end 3D |
| Main drawback | Smaller asset marketplace, and less advanced 3D rendering | Editor-centred workflow, and licence terms that have changed before | Steep learning curve, slow iteration, and a poor match for AI-written code |

Sources: [Godot release blog](https://godotengine.org/blog/release), [Unity pricing updates](https://unity.com/products/pricing-updates), [Unreal Engine licensing](https://www.unrealengine.com/license).

### Why Godot wins for this project

- **Text all the way down.** Claude Code can create and change scenes, resources and scripts directly, with little need for hand work in an editor.
- **Command-line operation.** The project can be run and tested without opening the editor, so the agent can check its own work.
- **No licence exposure.** There is nothing to pay at any revenue level, and no terms that can change later.
- **Enough engine for the game.** A fixed isometric camera, pathfinding and a party of a dozen characters are well within its reach.

### Mac first

Godot's editor and exported games run natively on Apple silicon Macs, and the same project exports to Windows later. Sharing a Mac build with other people requires signing it through a paid Apple Developer membership.

Being featured by Apple cannot be planned on, but a native Mac build with good trackpad and controller support is the right starting point. An iPad version would suit a pause-able isometric game and is worth keeping possible.

### GDScript, not C#

Godot supports both its own language, GDScript, and C#. For a solo builder who does not code, GDScript is the better choice.

- **One thing to install.** GDScript needs only the standard Godot download. C# needs a separate edition of Godot plus the .NET tools, which is more to break and more to diagnose.
- **It runs everywhere Godot does.** C# projects support the desktop platforms, but their iOS support is experimental and they cannot export to the web. GDScript keeps an iPad version open. Source: [Godot C# documentation](https://docs.godotengine.org/en/stable/tutorials/scripting/c_sharp/index.html).
- **The cost is weaker error checking.** C# catches more mistakes before the game runs. The plan compensates by requiring typed GDScript throughout and a larger set of automated tests.

## The first playable slice

The first slice is one fight in one room with placeholder art, and its only job is to show whether the Lich Pool loop is fun.

### What is in it

- **The necromancer.** One archetype, the Lich Mage, since it spends the pool hardest.
- **The Lich Pool.** One bar for health and magic. A skill cannot be cast without enough life to pay for it.
- **Three skills.** A damage spell on a scroll with limited uses, a damage-over-time spell, and Raise Dead level 1.
- **Two companions.** The Thrall and the Apostate, with their Resolve and Void bars. Between them they exercise almost every revival rule. The half-growth rule for other raised companions waits until more companions join. The Apostate's race is randomized in the full game, but it is fixed in the slice.
- **Enemies of mixed race.** Enough variety to show the 100%, 75% and 25% feeding rates.
- **Pause and orders.** Pause at any time, give each character an order, and resume.
- **Knock-out and revival.** The 3-turn window at 5 seconds a turn, a Revival Flask used on a knocked-out companion, and Raise Dead cast on a dead companion.
- **Victory.** Winning restores the pool to full.
- **Fixed choices for the slice.** The necromancer is human. The Thrall is human (in life). The Apostate is an elf. The enemies are humans (fed at 100%), half-humans (75%) and orcs (25%), and include a human caster as well as melee fighters. A halfling enemy starts hidden behind the long block, and an orc stands behind it too tall to hide. Every character has a sex; the necromancer is male until there is a character-creation screen. The Thrall's Resolve bar and the Apostate's Void bar fill but do nothing yet; what they unlock is decided later.
- **Stand-in behaviour.** Until companion tactics are designed, enemies attack the nearest member of the party they can see (looking again every half turn), follow a target that slips out of sight, and otherwise wait. A companion with no orders goes after the nearest enemy they can see and keeps at it until it dies, then moves on to the next. The necromancer with no orders only fights back against an enemy within reach, without chasing it. Health, damage and attack speed are placeholder numbers in the fight's data file, to be tuned by play and simulation.

### What is left out

Story, dialogue, randomization, levels, the ritual, reputation, saving, sound and real art. Characters are coloured shapes on a flat floor.

### How to tell it is done

- [ ] A player can win the fight by killing fast enough to fund their spells.
- [ ] A player can lose by overspending the pool.
- [ ] Killing an enemy of the necromancer's race visibly restores more than killing another.
- [ ] The Apostate can die when his knock-out runs out, feed the necromancer at the willing rate, and then be raised once. A second death while raised feeds nothing, and he stays down for the rest of the fight.
- [ ] The Thrall is lost if he is not restored within 15 seconds, and his death feeds the necromancer nothing.
- [ ] The rules pass their automated tests from the command line.
- [ ] Someone other than the builder plays it and wants another go.

## Build order

Eight milestones take the project from an empty repository to the first complete chapter, each one adding a system and proving something before the next begins.

| Milestone | What gets built | What it proves |
| --- | --- | --- |
| 0. Foundations | Repository, rules library, test setup, and a Godot project that draws a room | The tools and workflow hold together |
| 1. Combat slice | The first playable slice described above | The Lich Pool loop is fun |
| 2. Skills and discovery | Scrolls with wear, ritual skills, item skills, belts, and seeded randomization | Random finds produce varied, playable builds |
| 3. Party | All seven companions with their skill bars, approval, and the Study command | Companions feel distinct and worth keeping alive |
| 4. World loop | Map travel, background feeding, regional pool changes, checkpoints and the camp | The game works between fights as well as during them |
| 5. Long-game systems | The ritual tracker, captives, fear and trust, secrets, and faction standing | Choices carry forward and collide later |
| 6. First full chapter | The origin sequence, the prologue battle and chapter one, playable start to finish | The game can be built to a finished standard |
| 7. Content production | Chapters two to four, the Hollow Choir and the seven avatars | Nothing new; this is the long stretch of making content |

The three archetypes arrive in stages: the Lich Mage in milestone 1, then the Lich Knight and Lich Priest in milestone 2.

Milestones 0 to 5 can all be done with placeholder art. Art, sound and writing become the main cost from milestone 6 onward.

## Technical foundations

Six architecture choices should be made before the first line of code, because each is expensive to retrofit.

- **Rules separate from the engine.** All game rules live in plain GDScript classes that know nothing about scenes, graphics or input. The visible game only draws the result and passes on the player's orders. The rules can then be tested and simulated from the command line.
- **A turn clock under real time.** The rules advance in 5-second turns, divided into smaller ticks for movement and animation. Durations, cooldowns and the knock-out window are all counted in turns; timings shorter than a turn, such as a 0.5-second cast, are counted in ticks.
- **Content as data.** Skills, enemies, items, belts and companions are data files checked against a schema, and never hard-coded. Adding a scroll should not require changing code.
- **Seeded randomness, in separate streams.** One seed per playthrough, with an independent stream for each system. Adding a new item then does not reshuffle enemy groups in existing seeds.
- **Deaths as events.** Every death publishes one event carrying who died, their race, whether it was willing and where. The Lich Pool, reputation, secrets and the ritual all listen for it.
- **Serializable state from day one.** The whole rules state can be saved and restored, since checkpoints, death and testing all depend on it.

### Balance by simulation

With the rules free of graphics, thousands of fights can be run automatically to tune numbers. The Apostate's value as a life battery, the scroll wear range and the feeding rates should all be set this way and not by feel.

## Working with Claude Code

The build moves from this chat to Claude Code, working directly in the game's folder on your Mac. You direct and judge; the agents do the coding.

### Your role

You never need to read or write code. Your job has four parts.

- **Decide.** Say what the game should do, in plain language, one small piece at a time.
- **Play.** Every finished task ends with a build you can open and try on your Mac.
- **Judge.** Say what felt right and wrong. "The fight is too easy" and "the Apostate did not get back up" are both useful reports.
- **Approve.** Accept the work, or have it undone. Nothing is kept unless you say so.

### The agent workforce

Different agents do different jobs, so that no agent marks its own work.

| Agent | Job |
| --- | --- |
| Planner | Turns a request into a short written plan and a list of checks, in plain language, for you to approve |
| Builder | Writes the code and the automated tests |
| Reviewer | A separate agent that has not seen the work being written. It checks the code against the plan and the design documents |
| Tester | Runs every automated test, then runs the game without a window to confirm it starts and a fight completes |
| Recorder | Updates the design documents and writes a plain-language summary of what changed |

### What replaces reading the code

- **Checks written as sentences.** Every rule has an automated test named in plain language, such as "a willing death feeds five times the normal amount". You read the list of sentences and whether each passed.
- **Replays.** The rules are deterministic, so every fight can be recorded and played back exactly. When something looks wrong, you send the replay and the agents can see precisely what happened.
- **A debug panel in the game.** It shows the Lich Pool, each feed as it happens and each turn of a knock-out, so you can watch the rules working.
- **Undo at every step.** Each task is saved separately. A task that makes the game worse is thrown away whole.

### Setting up

1. Create an empty folder on your Mac for the game and open it in Claude Code.
2. Ask Claude Code to install what it needs: Godot 4 and Git. It can do this itself and tell you if anything needs your approval.
3. Export the story bible, the game design document and this plan as Markdown and place them in a `docs` folder. They become the reference the agents build from.
4. Ask Claude Code to write a `CLAUDE.md` file recording the conventions: the folder layout, the rule that game rules never depend on graphics, how to run the tests, the agent roles above, and the settled names.
5. Start milestone 0, which ends with a window on your Mac showing an empty room.

### Suggested layout

| Folder | Contents |
| --- | --- |
| `docs` | The three design documents |
| `rules` | The game rules, with no graphics |
| `tests` | Automated tests and balance simulations |
| `content` | Data files for skills, enemies, items and companions |
| `game` | Scenes, input, camera and interface |
| `builds` | The latest playable Mac build |

### Working habits

- **One small task at a time.** Ask for a single rule or feature, with tests, and review it before moving on.
- **Plan before code.** For anything larger than a single rule, ask for a plan first and correct it.
- **Tests are the contract.** Each rule in the design document should have a test that states it, such as "a willing death feeds five times the normal amount".
- **Keep the documents current.** When a rule changes during building, change the design document in the same piece of work.

## Risks and decisions

The largest risk is scope: the design describes a game of the kind large studio teams spend several years making.

### Risks

| Risk | Why it matters | How the plan handles it |
| --- | --- | --- |
| Scope | Four chapters, seven companions with quest chains, thirteen factions and seven avatar fights are a very large amount of content for one person | Each milestone produces something complete and playable, and chapter one alone is a sensible first release |
| No one on the team reads code | Mistakes the agents make cannot be caught by inspection | A separate reviewer agent, tests written as sentences, replays, and undo at every step |
| Problems compound unseen | Code that works but is badly organized gets slower and riskier to change over time | A scheduled clean-up task after every milestone, done by an agent with fresh eyes |
| Art, sound and writing | AI assistance speeds up code far more than it replaces artists and composers | Placeholder art through milestone 5, then bought asset packs or commissioned work |
| Randomization against authored story | Random skills and ritual demands multiply the cases every quest must handle | Seeded runs, content as data, and automated simulation of many seeds |
| The feeding economy | Race rates, the willing bonus and the Apostate could trivialize or starve the player | Balance by simulation from milestone 1 |
| Windows comes second | A game built and played only on a Mac can hide Windows problems | Export a Windows build at every milestone from milestone 1, even if it is only tested briefly |

### Decisions needed before starting

- [x] Engine: Godot 4 with GDScript.
- [x] Platform: Mac first, then Windows.
- [x] Team: one person directing AI agents.
- [x] Art: 3D with a fixed isometric camera.
- [x] Apple Developer membership: already in place.
- [ ] Set the first release target: how much of the game must exist before it is first put in front of the public. Chapter one as a standalone game is the suggestion. Left open until milestone 6, since milestones 0 to 5 are the same whichever target is chosen.
