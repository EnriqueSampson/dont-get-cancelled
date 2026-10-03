# Inscryption, for reference

An internal design note: what Inscryption has, so we can see what to borrow. It is the developer's favourite game, and our frame (a desk, a wall of sets, a voice that runs the game) already owes it a lot. Paraphrased from play, from interviews with Daniel Mullins about the game's game-jam origin ("Sacrifices Must Be Made", Ludum Dare), and from beginners' guides and wikis read in October 2026. Nothing here goes into the game as it is: no names, no art, no text. The point is the shapes.

## How it is put together

- **One card game inside another game, inside a story.** Act 1 is a roguelike deckbuilder played across a table from Leshy in a dark cabin. Act 2 is a top-down collecting game across four card games. Act 3 is a different card game run by a robot. Around all of it is a found-footage story about the game itself. Each act re-teaches the player, and the shock of the rules changing is part of the fun.
- **The interface is the fiction.** There is no menu screen in a fight: the cards are on a table, health is a pair of brass scales, lives are candles, consumables are objects you pick up, and the opponent is a pair of eyes and hands in the dark who narrates, cheats and puts on masks for his bosses.
- **You can stand up.** Between turns in Act 1 you can get up from the table and walk round the cabin, an escape room: a safe, a clock, paintings, a wardrobe. Solving its puzzles hands you cards that break the card game's rules, and the room is where the story starts to leak.

## Act 1, the part that is a roguelike

**A fight.** Four lanes a side. You play creatures into lanes; each turn every creature attacks the lane opposite, and damage that isn't blocked goes onto **the scales**. Health is not a number per side but one tug of war: get the scale to tip five points your way and you win, five the other way and you lose. Overkill matters (a 4-damage hit with 1 point to go still tips 4), and a losing fight can be pulled back.

**Paying for cards.**

- **Blood:** most strong cards cost one to three sacrifices. You kill your own creatures on the board to play them. Cards are both your army and your fuel.
- **Bones:** every creature that dies gives a bone; some cards cost bones instead. Losing creatures is a resource, not only a loss.
- **The squirrel deck:** beside your deck is an endless side deck of free, weak squirrels. You draw from one or the other each turn, so there is always fodder to sacrifice, and the choice of which deck to draw from is a decision every turn.

**Sigils.** Each creature card carries up to a few icons with a rule: flies over blockers, attacks two lanes, comes back when it dies, leaves a copy, gives bones, can't be blocked, and so on. Around 60 of them. A card is stats plus sigils, and most of the depth is sigils combining.

**The map** is a short branching path of nodes, chosen a step at a time:

| Node | What it does |
|---|---|
| Card choice | Pick 1 of 3. Some nodes show the cards; others only show their cost, or their tribe, so you choose blind by a property. |
| Campfire | Buff one card's attack or health, again and again if you like; each time after the first there's a chance a survivor eats the card. **Push your luck on your own deck.** |
| Sacrifice stone | Destroy one card and pass its sigils to another (our stitching, from here). |
| Mycologists | Two copies of the same card fuse into one with both their stats. |
| Woodcarver | Build a totem: a head (a tribe) and a base (a sigil). Every card of that tribe gains that sigil for the rest of the run. |
| Trader | Pelts from the trapper buy cards from a better pool. |
| Items | Consumables, three slots: cut an enemy card off the board, skip their turn, pull one of your own teeth to tip the scale 1 point, and so on. |
| Rare card choice | After a boss. |

**Losing.** Two candles. Lose a fight and a candle goes out; lose with none left and the run is over. So one bad fight costs something without ending everything.

**Your deaths become cards.** When a run ends, you make a **death card**: you pick a cost, stats and sigils from among the cards you had, and give it a name. Later runs can find your death cards on the map. Your own history turns into content, and some of the best cards in the act are ones you made.

**Bosses** are Leshy wearing a mask, each with a gimmick and two phases: the Prospector turns your cards to gold, the Angler hooks them across to his side, the Trapper sets traps and then, as the Trader, deals cards across the table for pelts, and Leshy himself plays a moon across every lane. Each changes what a good deck is for that fight.

**Leshy, the game master.** He describes your map, plays characters in events, bends rules when he likes, comments on your choices and is rattled when you cheat. Some cards talk (the Stoat, the Stinkbug, the Stunted Wolf): they give hints, complain and react to being sacrificed.

## Later acts and the meta

- **Four card games, four economies.** Act 2's four scribes each have a resource: blood (beasts), bones (the dead), energy (technology) and mox gems (magick). Mixing them in one deck is allowed and awkward. Act 3's robot builds a whole run on energy and on making cards from parts.
- **Making cards.** In Act 3 you assemble cards: a body, then sigils from a pool, sometimes at random. Player-made cards are the expressive peak of the game.
- **Kaycee's Mod** (a free update) turned Act 1 into a standalone roguelike with a challenge ladder: you switch on challenges (fewer candles, boss rules on every fight, starting with less) to unlock more, Slay the Spire's ascension in another skin.

## What makes it work (the shapes)

1. **One meter both sides fight over.** The scales make every point matter to both players at once, and make comebacks visible.
2. **Cards are fuel.** Blood and bones turn "what can I afford to lose" into the main decision. A loss feeds you.
3. **A free side deck** removes dead turns without removing decisions.
4. **Push your luck outside the fight.** The campfire is the same thrill as the fight's, in the deck-building part.
5. **Permanent, visible changes to cards** (sigil transfers, fused duplicates, totems for a whole tribe, campfire buffs) make the deck yours.
6. **Your own past as content** (death cards, cards that remember you).
7. **A host who is a character** and reacts to what you do, including to you breaking his rules.
8. **The room as a second game** with puzzles that pay into the first.
9. **Soft failure** (candles) inside a run, hard failure at the end of it.
10. **The rules change under you** (bosses, masks, acts), so mastery of one rule set is never the end.

## What to borrow, and how it would look here

| Inscryption | For Don't Get Cancelled |
|---|---|
| The scales (one shared tug of war) | A **ratings war** episode: a rival desk (Dana's) and yours on one meter, every hit tipping it. A boss night, or a format. |
| Blood (sacrifice to play) | A second price for the strongest cards. The showstoppers could cost a contestant's fame, a point of trust, or a card burned from the hand, not only airtime. |
| Bones (losses pay) | A death or an escape leaves something behind: a card, a prop, airtime next room. Shock fatigue is the only thing a death leaves today. |
| The squirrel deck | A free, weak side card every room (a "filler segment": 1 damage, cost 0), so a bad draw is still a hand. |
| The campfire | **Punching up a card** backstage: +1 damage a go, and each go after the first risks the card being cut from the deck. Our core thrill, in the shop. |
| Mycologists | Two copies of one card fuse into one stronger card (a stitch of a card with itself). |
| Totems | A **department banner** for the season: every card of one kind (water, bleeding, exact damage...) gets one rule. Build-arounds by kind. |
| Items | **Production tools**: three slots of one-shot props for the showrunner (a second take on the last roll, a commercial break that ends the room and keeps your airtime, a rewrite that swaps a card in hand). |
| Candles | A season you can miss one target in: the network gives you a **warning** before it cancels you. The Stay of Execution node is this already; the base game could have one. |
| Death cards | **In memoriam.** A star who dies in a season can come back as a card made from them, named for them, in later seasons. Your seasons write the card pool. |
| Talking cards | Contestants who talk to you through the cards: a star's own card that comments. |
| Leshy's masks | The finale as a **mask** the System puts on, with two phases (the rule changes after the third room). |
| The cabin | Standing up and walking round the control room (the parking lot): puzzles in the room that pay into the season. |
| Kaycee's challenges | A **sweeps ladder**: switch on hardships for more royalties and unlocks (see `LOOP_REVIEW.md`). |
