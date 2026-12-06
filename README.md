# Deathless: Return of the Lich Lord

*A high-fantasy party RPG in the spirit of Dragon Age, told from the other side of the war.*

> They could not kill you. Every death around you made you whole again. So they sent you to the edge of the world, where no one dies.

## The legend

Two centuries ago, a necromancer was one battle from ruling the world of **Ysmere** and becoming a god.

That war, the **War of the Graves**, swept across the **Hearthlands**. The dead rose and marched, and nation after nation fell. The kingdoms that stood against it, the **Pact of Crowns**, won the final battle. Even then, their victory was incomplete. The necromancer could not be killed, because every humanoid death heals them and restores their youth. No prison could hold them either.

So the victors did the only thing they could. They banished the necromancer to the **Deathless Shore**, an empty continent with no one left to die. They ringed it with an armada, the **Vigil of Salt**, which keeps a hundred miles offshore. That is far enough that no death can reach the exile, and close enough to sink any escape. The necromancer was left to wither.

The world gave them a name, the **Lich Lord**, and then, slowly, it forgot them.

## The return

Nearly two hundred years later, the earth breaks open.

A great earthquake kills millions, and on the Deathless Shore the necromancer revives. The same quake raises a chain of islands out of the sea, the **Drowned Stair**, a road of stone from the place of exile to the inhabited world.

The Lich Lord begins the march back to power. Waiting for them is **the Kept**: a peasant cult that kept their name alive through two centuries of exile.

Their goal is the one they were denied: **ascension**. The ritual must be performed in a forgotten crypt beneath **Concord**, the capital, the seat of the Pact of Crowns. It demands lost relics, chosen sacrifices, and a cult that will die for it, knowingly or not.

## The Great Wound

But the world they return to is not the one they left.

Between the Lich Lord and the throne, a rift has opened in the world: **the Great Wound**. Horrors spill from it, from vermin up to vast avatars of the seven sins (Sloth, Gluttony, Greed, Envy, Wrath, Lust and Pride). They do not kill their victims. They **unmake** them, and an unmade person leaves no death behind, nothing for a necromancer to feed on.

A cult has gathered to welcome it. **The Hollow Choir** began as mourners singing over graves the Lich Lord had emptied. They came to believe the only true rest is to be unmade, with no body left to raise and no soul to bind. The necromancer's war created them.

No one can rule a world that is being erased. So the conqueror must turn to the people they came to conquer, and lead them against the Wound. In the end they close it, at a price only they can pay.

## Who you are

You are the necromancer. You choose your name, your race (human, elf, orc, halfling, or one of the half-breeds that the world treats as outcasts), and the social class you were born into more than two centuries ago. Your class decides your bond to the cult that waits for you. You also choose how you fight:

- **Lich Priest:** raises armies from the dead and fights through them.
- **Lich Mage:** destroys with instant blasts and slow, creeping death.
- **Lich Knight:** a front-line fighter who pours dark magic into their own body.

Seven companions may join you, each drawn from a different part of the world's history:

- **the Thrall**, your undead lieutenant and only company through the long exile;
- **the Blockade Officer**, who spent a career guarding what they thought was a myth;
- **the Last Witness**, who saw the war as a child and is now dying of old age;
- **the High Devotee** of your cult;
- **the Warband Chief**, to whom you are only a legend;
- **the Apostate**, who fled the Hollow Choir halfway through being unmade;
- **the Veteran**, an elf who fought you in person and has never forgiven you.

## How it plays

- **Death is your only resource.** Your health and your magic are one pool, the **Lich Pool**. It fills when people die near you, and the horrors of the Great Wound starve it, because what they unmake leaves no death behind. A death that is offered willingly is worth five times as much.
- **Power is found, never learned.** You do not level up into new spells. You discover your skills in scrolls, rituals and powerful items. Which powers exist, and where they are hidden, change on every playthrough.
- **Pause-able real-time combat.** You see the battlefield from a fixed overhead camera and lead a party of companions. You can stop time at any moment to give orders.
- **Fear and trust.** The world remembers what you do. Factions, companions and common people respond to how much they fear you and how much they trust you, and your lies can be exposed.

## Status

Early development. Built in Godot 4, for Mac first and then Windows. So far there is an empty test room, the camera and the turn clock that every rule is timed by.

## For developers

The design documents in `docs/` are the source of truth. `CLAUDE.md` describes how the project is built and tested.

```bash
./tools/run_tests.sh          # run every automated test
./tools/check_game_starts.sh  # confirm the game starts without errors
./tools/run_game.sh           # play it
```
