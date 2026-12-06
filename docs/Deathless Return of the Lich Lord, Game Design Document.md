# Deathless: Return of the Lich Lord, Game Design Document

Nov 29, 2026 · @Xeth Waxman

## Design pillars

These are the decisions already made, and every system in this document has to serve them. Story detail lives in the story bible; this document covers how the game plays.

- **Form.** High fantasy, isometric graphics, pause-able real-time combat with a party, in the style of Dragon Age.
- **Death is the resource.** The Lich Pool, fed by the deaths of sentient creatures, is both the necromancer's health and their magic.
- **Skills are found, never learned.** Abilities come from scrolls, rituals and powerful items.
- **Every run is different.** Skills, locations and more are randomized on each playthrough, to reward experimenting over min-maxing.
- **The player defines the necromancer.** Name, appearance, gender, race, class backstory and archetype (Lich Priest, Lich Mage or Lich Knight) are chosen at the start.
- **Choices have consequences.** The player chooses a motivation, and their actions decide how the world treats them.
- **The ritual is the objective.** The necromancer works toward an ascension ritual that needs items, typed sacrifices and the deaths of their own cult.

Anything marked *Proposed* below is a suggestion awaiting your decision.

## Discovery and randomization

Each playthrough reshuffles what the necromancer can find and where, while the story, the map and the cast stay fixed.

### What changes and what stays

| Fixed in every run | Randomized in every run |
| --- | --- |
| The story, its chapters and its ending | Whether a given skill appears at all |
| The world map | Where each skill-granting scroll, ritual or item is found |
| Quest items | How many uses a scroll skill has |
| Certain skills tied to an origin or story moment | The specific items and sacrifice types the ascension ritual demands |
| The seven core companions and when they join | Loot, side locations and enemy groups (proposed) |

The Apostate's race is also randomized once per playthrough, from the four playable races and the five half-breed pairings, so how much his death feeds differs between runs.

No skill is guaranteed to be generated in any given playthrough. Skill-granting items are separate from quest items, which are always present.

Some skills are in the same place in every run. For example, a player who chooses an upper-class human Lich Knight may be given a family sword that becomes their lichblade. Not every combination of archetype and backstory receives an origin item.

The ascension ritual's specific demands are randomized, so the main quest itself differs between runs: one run needs a priest's death, another a murderer's.

### Three ways to gain a skill

The three sources differ in how long a skill lasts and how it is upgraded. Items can be upgraded most freely, so the most powerful abilities are attached to items.

| Source | When the skill is available | How long it lasts | How it is upgraded |
| --- | --- | --- | --- |
| Scroll | While the scroll is carried on the belt | Each use damages the scroll. Scrolls allow 5 uses by default, randomized between 3 and 7. | Never. Each scroll has a fixed skill and level. |
| Ritual | Always | Perpetual | By finding an upgrade scroll, or a further ritual that upgrades or alters the skill |
| Powerful item | While the item is equipped or worn | As long as the item is kept | By performing a ritual on the item |

### Scroll rules

- **Wear.** A scroll damaged beyond use is gone, and so is its skill, unless the same scroll is found again.
- **Levels.** A scroll is found as a skill at a set level. The necromancer can carry Drain Life level 1 and Drain Life level 3 at the same time, as separate scrolls.
- **Capacity.** The necromancer can keep as many scroll skills as they can carry. The belt sets the maximum number of scrolls.

Ritual skills never need to be swapped out, since they are always available.

### Belts

The belt decides how many scrolls the necromancer can carry, and better belts are a reward in their own right.

- **Starting belt.** Holds 2 scrolls.
- **Found belts.** Belts that hold more are found through exploration or combat.
- **Magical belts.** Some are extremely powerful, such as a belt that adds +1 level to any scroll it holds, or +1 to each scroll's uses.
- **Lich Mage origin belt.** The Lich Mage receives a belt in their origin story with 3 scroll spots and +1 use per scroll.

### Guardrails

Randomness needs limits, or some runs will be unplayable and others trivial.

- **Archetype pools.** Each archetype has a set number of skills unique to it, alongside skills usable by all three.
- **Randomized within limits.** No individual skill is guaranteed, but the randomization always stays inside guardrails that keep every run playable.
- **Story skills.** Most skills are randomized, but some are unlocked by completing the story.
- **Level requirements.** Some skills require the necromancer to be a certain level.
- **Unidentified finds (proposed).** Some discoveries are unknown until used or identified, which gives the Lorekeeper companion a job.
- **Run seeds (proposed).** Each run is generated from a seed that players can share, so a friend can attempt the same world.

## Growth

The necromancer has a single pool, the Lich Pool, that is both their health and their ability to use magic. Using magic costs life, and deaths restore it.

### The feeding rules

| Who dies | Growth |
| --- | --- |
| An exact match to the necromancer's race or half-breed pairing | 100% |
| A partial match: a half-breed sharing the race, or a pure member of either parent race | 75% |
| A half-breed sharing only one parent race with a half-breed necromancer | 50% |
| Any other sentient creature | 25% |

A willing death is worth five times its normal growth. Among companions, only the Apostate's death counts as willing, and the Thrall's death feeds nothing. A companion raised with Raise Dead is unwilling and feeds half its normal growth (half the usual rate for its race) when it dies, either by being killed while raised or at the end of that battle. The Apostate is the exception (see Reviving a companion). Centaurs, merfolk and giants count as sentient alongside the four playable races.

### One pool for health and magic

Every spell is paid for in life, and every death nearby pays some back. A necromancer who casts heavily is close to death until something dies, which makes aggression the way to stay alive.

A skill cannot be cast if the necromancer does not have enough life to pay for it.

The cost is drawn from the Lich Pool when the cast starts, so a cast that is interrupted has still been paid for.

The maximum size of the Lich Pool rises with level. Buffs and debuffs can raise or lower it temporarily.

### Levels

The necromancer also gains levels through experience points, on a scale typical of role-playing games. Some skills require a minimum level.

### Death and checkpoints

When the necromancer dies, the game reverts to the last checkpoint, with the experience the player had when it was saved.

Checkpoints are set at fixed locations. Most are milestones within quests. In the open world they are specially designated save sites.

### Feeding in the open world and in battle

The Lich Pool behaves differently in the open world and in battle.

- **Background deaths.** In the open world a background death level keeps the necromancer fed. After winning a battle, the Lich Pool is restored to full.
- **Battles deplete.** The Lich Pool is drawn down during battle sequences, where casting costs life and only deaths in the fight pay it back.
- **Distance.** In the open world, the farther away a death is, the less it counts.
- **Regions.** The Lich Pool expands in parts of the world populated mostly by the necromancer's own race, and shrinks where few of that race live. For a half-breed, regions of either parent race expand it.

### Consequences to design around (proposed)

- **The exile.** A continent with no one on it means no background deaths and a pool at its smallest, which fits the withered start of chapter one.
- **The rift.** Rift creatures unmake their victims, so fights against them restore nothing during the battle. Territory the rift has emptied should also have a low background death level.
- **Race and geography.** The regional rule makes the map play differently for each race. Where the necromancer is strong depends on who lives there.

## Combat

Every fight is a wager on the Lich Pool: casting spends life, kills pay it back, and winning restores the pool to full.

### The core loop

The danger sits inside the fight, because the necromancer must kill fast enough to fund their own spells. Kills pay back at the feeding rates, so the make-up of the enemy matters. A fight against the necromancer's own race pays the most, a mixed group pays less, and rift creatures pay nothing.

### The three archetypes in play (proposed)

| Archetype | How they spend the pool | How they stay alive |
| --- | --- | --- |
| Lich Priest | Life to raise the dead | Minions take the hits, and each enemy killed is a new body to raise |
| Lich Mage | Heavy, constant spending on direct damage | Kills must come quickly; the highest risk and the highest output |
| Lich Knight | Little on attacks, more on self-strengthening magic | Weapon blows are free, so the pool mostly serves as health |

### Basic attacks

- **Burn Soul.** Whatever the archetype, the Lich Lord's basic attack is Burn Soul. It is free: it costs no life from the Lich Pool.
- **A melee weapon.** Every archetype also carries a basic melee weapon, so the Lich Lord has some protection up close. The Lich Priest and the Lich Mage carry a staff; the Lich Knight carries a longsword, which is more powerful than the staff.
- **Weapon swings are free.** A swing of the basic weapon costs no life. Abilities that add effects to the weapon come later, mainly for the Lich Knight.
- **The player chooses.** The game never picks between Burn Soul and the weapon by distance; the player decides which to use.
- **Strength by archetype.** Burn Soul is most powerful for the Lich Mage, less for the Lich Priest and least for the Lich Knight. The weapon is the reverse: most powerful for the Lich Knight and least for the Lich Mage, so the same staff hits harder in a Lich Priest's hands than in a Lich Mage's.
- **Casting Burn Soul.** Burn Soul takes 0.5 seconds to cast, which gives the player a reason to weigh it against the weapon. Being hit during the cast interrupts it, and the character starts the cast again. Giving the same attack order again does not restart a cast that is already under way. The 0.5 seconds is a starting value, to be tuned for balance, and scrolls, artifacts and the like may change it later.
- **Burn Soul's range.** Burn Soul reaches far, 20 metres to start with, so the Lich Lord can usually cast it without walking closer first. It still needs a clear line of sight.

### Starting balance targets

These are starting values, to be tuned once the balance simulation exists.

- A level 1 human necromancer kills a level 1 human melee enemy with three hits of Burn Soul.
- A level 1 human necromancer kills a level 1 human caster enemy with two hits of Burn Soul.
- Until archetypes are in the game, these targets apply to the Lich Lord in the test fight.
- The test fight, played simply (Burn Soul chosen, each party member sent at the nearest enemy, and hidden enemies walked straight to, which a real player could not do), is won with the Lich Lord ending on about half health: between 40% and 60%. In this fight the orc-blooded enemies were made tougher (more health) rather than harder-hitting to reach this. Once kills feed the Lich Pool, this target will need restating.

### Height

- **Every character has a sex (for the necromancer, the gender the player chooses) and a height.** Height is drawn at random from a bell curve (a normal distribution) for the character's race and sex, using the playthrough's seed, so the same seed always gives the same heights. Choosing the necromancer's sex is therefore a strategic choice as well as a personal one.
- **The curve.** About two in three people are within 4% of the middle height; nobody is more than three times that (about 9 inches for a human man) from the middle. A fight's data file may fix a character's height instead, for example for a companion.
- **Middle heights (starting values, to be tuned):**

| Race | Male | Female |
| --- | --- | --- |
| Human | 6'0" (1.83 m) | 5'6" (1.68 m) |
| Elf | 5'10" (1.78 m) | 5'6" (1.68 m) |
| Orc | 7'6" (2.29 m) | 7'0" (2.13 m) |
| Halfling | 5'0" (1.52 m) | 4'8" (1.42 m) |
| Half-breeds | Halfway between the two parent races | Halfway between the two parent races |

- **Eyes.** A character's eyes are at 93% of their height. Sight is measured from the eyes.

### Sight

- **A straight line between the eyes.** Two characters see each other when the straight line from one's eyes to the other's passes over every wall and block in the way. Every wall and block has a height. Where each character stands matters: a 7'6" orc close to a 6' wall can look over it at a halfling standing well back, but not at one hugging the wall, and not from far back.
- **Sight works both ways.** The same line is used in both directions, so if one character can see another, the other can see them.
- **Nothing goes through walls.** A character can attack only someone they can see, whether with a weapon or a spell. Ordered to attack someone they cannot see, they walk until they can.
- **Following a target out of sight.** An attacker whose target slips behind a wall follows them round it. Until they see the target again they cannot strike, and they cannot see anyone else hidden there either, so following a target out of sight risks an ambush.
- **Each character sees only for themself.** One party member cannot act on what another sees, unless a spell or artifact allows it later. The player, commanding the whole party, sees on screen every enemy that at least one party member can see; an enemy nobody in the party can see is not shown and cannot be targeted.
- **Enemies.** An enemy goes for the nearest party member it can see. An enemy follows its target out of sight like anyone else. An enemy that sees nobody and has no target waits where it is.

### Raised dead

- **A permanent skill.** Raise Dead is always available and sits outside the randomized skills.
- **Raise Dead level 1.** Every archetype has this spell. It raises a basic army of up to three, in addition to the companions.
- **Raise Dead level 2.** The Lich Priest has this spell. It raises stronger zombies, up to four, in addition to the companions.
- **Cost.** Raising a body costs life once, with no ongoing cost.
- **Duration.** All raised dead are lost at the end of the battle. That includes raised companions, who die at that point, with the Apostate as the only exception. The Thrall cannot be raised at all.
- **Possible additions.** A few special characters discovered in combat may be added later.

### Fallen companions

A companion who falls is knocked out first. If they stay knocked out for 3 turns, they die. A turn is 5 seconds of real-time play, so the window is 15 seconds. Their death fuels the necromancer, except the Thrall's, which feeds nothing, and the companion is lost for the rest of the campaign. The Apostate is the exception: he returns after the battle (see Reviving a companion).

A companion's death never counts as willing and never feeds five times, whatever their approval. The Apostate is the only exception (see Reviving a companion).

### Reviving a companion

A knocked-out companion can be revived, and a dead companion can be raised for the rest of the battle.

| Method | Result |
| --- | --- |
| Revival Flask | Used on a knocked-out companion, who is revived. Nobody dies, so it does not fill the Lich Pool. |
| Revive Scroll | Used on a knocked-out companion, who is revived. Nobody dies, so it does not fill the Lich Pool. |
| Raise Dead spell | Can be cast only on a dead companion, one whose knock-out has run out. It cannot be cast on a knocked-out companion. They return as a raised-dead zombie with all their skills and experience, count as an unwilling sacrifice, and are lost at the end of the battle. They die when they are killed while raised, or at the end of that battle if they survive it. That death feeds the necromancer half their normal growth, meaning half the usual rate for their race. |

Two companions are exceptions to the Raise Dead rule.

- **The Thrall** cannot be raised during battle and is never counted as a sacrifice. The necromancer must restore him while he is knocked out, or he is lost. His death feeds the necromancer nothing.
- **The Apostate** is always counted as a willing sacrifice, unless the story sets specific exceptions. As a willing sacrifice, his first death in a battle feeds five times his normal growth. That death happens when his 3-turn knock-out runs out. Raise Dead can then be cast on his body. He was a Cantor of the Hollow Choir, but his partial unmaking does not reduce what his death feeds, and the half-growth rule for raised companions does not apply to him. He can be raised only once per battle. If he is killed again while raised, that second death feeds nothing and he stays down for the rest of the battle. As his special ability he returns to his normal state after the battle, whether or not he was raised. His attacks are weaker to compensate. In effect he is a life battery for the necromancer.

### Party control (proposed)

- **Size.** The necromancer plus three companions, with a Lich Priest's raised dead as extra bodies.
- **Pause.** The player can pause at any moment to give orders to each character.
- **Tactics.** Companions follow behavior settings the player chooses, so the player need not direct every action.

### Controls and camera

- **Selecting.** Left-clicking a member of the party selects them.
- **Moving.** The player selects a character, then right-clicks a spot on the ground to send them there. Characters walk around walls and obstacles. A spot that cannot be stood on or reached sends them as close as they can get.
- **Attacking.** Right-clicking an enemy sends the selected character to attack it. They walk into reach and keep attacking until it dies or they get a new order.
- **Seeing behind walls.** Where a wall or block stands between the camera and a living character, the character shows through it as a see-through outline, red for enemies and their own colour for the party, and can still be clicked there. Enemies are only drawn at all while a party member can see them (see "Sight"). The bodies of the dead show no outline.
- **Names and heights.** Each character's name, race and height (in feet and inches) float above them.
- **Pausing.** The Space bar pauses and resumes the fight. While paused no time passes, but orders can still be given. Every fight starts paused, so the player can look around and give orders first.
- **Choosing an attack.** For the Lich Lord, key 1 picks Burn Soul and key 2 picks the weapon, so the Lich Lord starts every fight as a caster. A companion's first attack is on key 1. The character keeps using the chosen attack on their target until it dies or the player picks another. Every fight starts with key 1 chosen. Letting the player arrange these keys is planned for later.
- **Skills and items.** The keys after these (3 onward) cast the selected character's skills. F uses a Revival Flask on the selected companion.
- **Camera angle.** The camera is fixed. It looks in from one corner, down at about 25 degrees from the horizontal (a little flatter than a strict isometric view), and never rotates.
- **Panning.** W, A, S and D pan the camera across the map, at the same speed on screen in every direction. Panning stops before the view drifts off the edge of the map.
- **Zoom.** The mouse wheel, a two-finger trackpad scroll or a pinch zooms. The view the game opens with is the furthest out the camera goes. Zoomed fully in, everything looks twice as big.

## The ascension ritual

The ritual must be performed in a long-forgotten crypt buried beneath the capital's seat of power, and every sacrifice must be made as part of the ritual itself.

### The tracker (proposed layout)

One screen, the Rite, shows three tracks that fill as the game goes on.

| Track | What it shows | How it fills |
| --- | --- | --- |
| Relics | A slot for each required item, with a clue to its whereabouts | Each relic is a quest. A run draws its required set from a larger fixed pool. |
| Sacrifices | The required types and counts, such as three priests or one murderer | Each victim is taken alive and travels with the party as a captive |
| The cult | A meter of followers pledged to die | By the path the player committed to: willing followers, or five times as many unknowing ones |

### Rules

- **One path.** The player must commit to the willing path or the unknowing path. The two cannot be mixed.
- **When the path is chosen.** The choice comes when the cult's leadership proclaims the necromancer its true leader. That is after the first recruitment and before the march on the capital.
- **No early sacrifices.** Nothing can be sacrificed beforehand, so captives must travel with the party until the ritual.
- **Captives have stories.** Travelling with the victims is a chance to explore each one's backstory. The player may be offered the choice to release a victim and pursue another of the same type.
- **Captives can be lost.** A captive can die or escape. An escape can be the plot of a quest, particularly when it results from the player's earlier choices.
- **Captives and the alliance.** When the necromancer allies with the world, the player decides what to do with the captives: lie to the allies about their purpose, recruit them, or release them.
- **Ritual deaths do not feed the Lich Pool.** A sacrifice's energy goes to the ascension ritual and not to the necromancer.

### Supporting design (proposed)

- **Revealed in stages.** The necromancer's memory of the ritual is as scattered as their skills, so each chapter uncovers more of the requirements.
- **Capture.** Combat needs a way to take a target alive, and the party needs a camp where captives are held.
- **Reputation.** How a victim is obtained affects reputation. A condemned murderer bought from a jail costs little, and an abducted priest costs a lot.
- **Trust and fear.** Trust produces followers willing to die. Fear produces numbers who do not know what they joined.
- **Carry-over.** The ritual is never performed, so the work should pay off in the finale. Relics become weapons against the rift, the cult joins the allied army, and the captives and followers gathered to die are still alive at the end.

## Reputation

The world judges the necromancer on two independent public measures, fear and trust, and the lies the necromancer tells are tracked and can be exposed.

### Fear and trust

| Measure | What it means | What raises it | What it buys |
| --- | --- | --- | --- |
| Fear | How dangerous the world believes the necromancer is | Massacres, public sacrifices, letting companions die | Easier conquest, tribute, and recruits who ask no questions |
| Trust | How far the world believes the necromancer's word | Kept promises, spared towns, released captives | Followers willing to die, and more allies in chapter three |

The two move independently. High fear with high trust is a tyrant who keeps bargains. High fear with low trust is a monster.

### Secrets

Every significant lie becomes a secret that the game tracks.

- **Gain.** A lie earns trust the necromancer has not earned honestly.
- **Exposure.** A secret can be exposed by someone who knows the truth, such as an escaped captive.
- **Cost.** Exposure costs more trust than the lie gained, and the factions that were deceived remember it.

### Faction standing

Each faction also holds its own opinion of the necromancer, at one of four levels: hostile, wary, allied or sworn. The story bible lists the seven major and six minor factions.

- **Major factions.** Each one counters a single avatar of sin. An allied faction weakens that avatar's effect, and a sworn faction cancels it. A wary or hostile faction gives nothing.
- **Minor factions.** Each offers a standing advantage, such as scouting, supplies or sea passage.
- **Rivalries.** Three pairs of factions are hard to hold together, so no single playthrough gets every benefit.
- **Starting standing.** The class backstory gives a head start with one or two factions. A half-breed starts ahead with the outcast camps and behind with everyone else.

### The epilogue

Reputation changes how the world remembers the necromancer and how the cult worships them after the ascension. The cult always worships. Reputation decides how, never whether.

## Companions

Companions use the same scroll, ritual and item system as the necromancer, but they have separate health and skill bars in place of a Lich Pool. Each companion's skill bar fills differently, according to their role.

- **Skill restrictions.** Some skills can be used only by the necromancer, and some only by specific companions.
- **Companion quests.** Each companion has their own quest chain. It reveals their backstory and motivations, and gives the player a chance to define the relationship further.

### The Thrall

The Thrall was the necromancer's only companion through the withering. He should be the most powerful companion and the one with the most compelling emotional attachment.

### The Last Witness: the Study command

Study is an order the player gives the Last Witness, like an attack. The Witness spends one turn observing a targeted enemy instead of acting, and gains Insight to spend on their skills.

- **One fact per study.** A single study never reveals everything. Each one uncovers one unknown fact about the target. Higher levels or the right items may raise that number.
- **Individuals differ.** Enemies of the same type have their own specialties, so studying a second enemy of a known type still has value. One thief may be skilled at backstabbing and another at traps.
- **Interruption (proposed).** If the Witness is hit while studying, the study fails and nothing is gained.
- **Diminishing returns (proposed).** A study that reveals something new fills more Insight than one that reveals nothing.

### Skill bars by role

| Companion | Bar | Fills when |
| --- | --- | --- |
| The Thrall | Resolve | He takes blows meant for the necromancer |
| The Blockade Officer | Command | Time passes with the party fighting together; faster when no one is down |
| The Last Witness | Insight | They study an enemy |
| The High Devotee | Devotion | Allies are wounded or fall; starts fuller the larger the cult is |
| The Warband Chief | Rage | He deals and takes damage |
| The Apostate | Void | The necromancer spends life from the Lich Pool; faster near rift creatures |
| The Veteran | Vigil | Undead are nearby, including the necromancer's own raised dead |

### Approval

Each companion has a personal approval score, separate from public reputation.

- **Leaving and betrayal.** A companion whose approval falls low enough may leave, or even betray the necromancer. It should be very difficult to finish the game without this happening at least once.
- **Willing deaths.** Approval does not make a companion's death willing. Among companions, only the Apostate's death counts as willing.
- **Secrets (proposed).** A companion with low approval who knows a secret is likely to expose it.

| Companion | Values (proposed) | Dislikes (proposed) |
| --- | --- | --- |
| The Thrall | Being treated as a person and not a tool | Being spent carelessly |
| The Blockade Officer | Order and plain dealing | Lies |
| The Last Witness | Truth about the past | Rewriting history |
| The High Devotee | The cult's welfare | Deceiving followers on the unknowing path |
| The Warband Chief | Boldness and strength | Hesitation |
| The Apostate | Defiance of the Null God | Any bargain with its cult |
| The Veteran | Restraint and protecting the innocent | Massacres and sacrifices |

### No romance

The necromancer is pursuing godhood, and romance with mortals is beneath them. Companions may fall in love with the necromancer, but that love is never returned.

### Quest chains, recruitment and the camp (proposed)

- **Quest chains.** Three stages each: a meeting, a test of the relationship, and a resolution. The resolution fixes the relationship as devoted, uneasy or broken. A devoted companion unlocks a skill only they can use.
- **Recruitment.** Most companions join through the main story. The Veteran joins the party in chapter three only if trust is high enough.
- **Temporary companions.** One per chapter from the other races. They have no approval score and no quest chain.
- **The camp.** A place between journeys where companions, captives and cult followers can be spoken to.

## Decisions needed

No decisions are open.

## Systems still to design

Every system on the original list now has a first design. What remains is tuning numbers and the items under Decisions needed.
