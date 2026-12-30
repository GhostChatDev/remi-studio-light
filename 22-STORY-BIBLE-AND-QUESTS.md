# 22. Story bible and quests: theme, arcs, villains, quests, side stories, and one full example

For 2D and 3D games. Read [06-STORY-AND-WORLD.md](06-STORY-AND-WORLD.md) first: story shapes, tone, the empty world bible and naming. This chapter is for games where players should still think about the story a week later. The example at the end is real: it is the story of the proof game `proof/relay-yard/`, and you can play it.

## 1. How much story does this game need?

| Level | What it means | Words in total | Use it for |
|---|---|---|---|
| 0. Mood | A place and a feeling, no text | 0-50 | arcade, puzzle, party |
| 1. Reason | Why the hero goes, one ending | 200-1,000 | platformers, shooters, roguelites |
| 2. People | 3-6 characters who change, choices | 2,000-15,000 | adventures, metroidvanias, farming |
| 3. Story first | The story is the game | 20,000-80,000 | RPGs, narrative adventures |

Pick the level in the brief. 1,000 words is about 5 minutes of reading. Level 3 is months of writing: never pick it for a first game.

## 2. Theme: one question the whole game asks

A theme is a **question with two good answers**, not a lesson. "Is friendship good?" has one answer, so there is no story in it. "Do you keep what warms you, or give it to someone you can't see?" has two.

1. Write the question in one line.
2. The hero starts on one side. The strongest other character stands on the other side, and is partly right.
3. Every quest, area and boss asks the question again from a new angle.
4. The main **mechanic** asks it too. If the question is about giving light away, the player should carry light and lose it by giving it.

**Test:** if you can swap your theme for another game's and nothing changes, it isn't in the game yet.

## 3. Characters who change

An arc is a character changing what they believe because of what happened. 06 gives you want, need and flaw. Add three lines:

- **The lie:** what they wrongly believe at the start ("if I ask for help, I'm a burden").
- **The proof:** the moment the game shows them it is false, in play, not in a speech.
- **The cost:** what they give up to act on the truth. No cost, no arc.

| Arc | Start | End | Good for |
|---|---|---|---|
| Growth | believes the lie | acts on the truth | most heroes |
| Fall | half knows the truth | chooses the lie | villains, tragic rivals |
| Steady | already knows | changes the others | mentors, silent heroes |

A **silent hero** has no arc of their own: put the arc in the person they help.

**Villains.** Write the villain's plan as if they were the hero of the game: what they want, why it is reasonable, what they already lost. Then give them one line that they never cross. Show the villain's work in the first 10 minutes, the villain in person before the halfway point, and let them win once. The final fight should ask the theme's question.

**Relationships.** For each pair who meet more than twice, write what each wants from the other and what they won't say. That unsaid thing is where the good lines come from.

## 4. The plot as a chain

Between any two beats you should be able to say "**therefore**" or "**but**". If you can only say "and then", cut one of them.

> The lamp is failing, **therefore** the keeper needs the key, **but** the key holds only one night, **therefore** someone will go without.

Beat sheet (share of play time):

| Beat | When | The question to answer |
|---|---|---|
| Hook | first 60 seconds | Why keep playing before any explanation? |
| Normal world | to 5% | What could be lost? |
| It breaks | 10% | Why can't the hero say no? |
| First real choice | 25% | What door closes behind them? |
| Midpoint | 50% | What did we have wrong? |
| Low point | 75% | What does the hero lose because of their flaw? |
| Climax | 90% | Which side of the question do they act on? |
| Last picture | end | How does it mirror the first picture? |

**Plant and pay.** Everything important in the last quarter is seen in the first half, once clearly and once in passing. Keep a list in WORLD.md: planted in, paid in.

## 5. Quests

A quest is a small story with a verb in it. Write it on one card:

```
QUEST: {name}
Who asks, and what they don't say:
What the player does (a verb from the game, not "talk to"):
The turn (what we learn halfway that changes the job):
The choice (if any), and who pays for each side:
What is different in the world afterwards (something you can see):
Reward (item + one line of story):
Flags: {set by this quest} / {read by later quests}
```

Rules:
- **Every quest has a turn.** "Fetch 5 herbs" becomes a quest when the third herb grows on a fresh grave.
- **At most 3 things of the same kind** to collect in a story quest.
- **Say the goal in under 8 words** on screen: "Bring back the lamp key."
- **The world changes.** A light on, a door open, a person moved. If nothing can be seen, it didn't happen.
- **The quest never breaks:** the player may do the steps early, late, or never talk to the giver. Test all three (the proof game does).
- Small game: 1 main line of 5-8 quests and 3-6 side stories. A side story is 5-15 minutes and about one person.

**Choices.** Both sides must be defensible, both must cost something, and the result shows within 5 minutes plus once more at the end. Never mark one as good. 2-3 big choices beat 30 small ones: every choice doubles what you must write and test, unless the paths join again. Let them join, and let **people remember** instead: a flag and one changed line cost almost nothing and feel huge.

## 6. Telling it without talking

Use the cheapest tool that works, from the top:
1. **Play:** the player does it.
2. **Place:** a table set for two with one plate dusty.
3. **Behaviour:** a guard who turns away when you pass.
4. **A line** of dialogue.
5. **A note** to read. At most 60 words, written by someone who wanted something, never a history lesson.
6. **A cutscene**, when the player must see it and could miss it.

Lore is what the characters disagree about. If everyone in the world agrees on a fact, it doesn't need writing down.

## 7. Worked example: the bible of *Relay Yard*

```
# WORLD: Relay Yard            Level 2 (people), one scene, about 5 minutes

## The world in 3 sentences
A line of small yards runs from the hills to the sea, and each one catches light and passes it on.
The keepers never see the boats they save. Winters are getting longer and there is less to pass.

## Theme (a question)
Do you keep what warms you, or give it to someone you can't see?

## Tone: cold, dry, tender          Rating: everyone

## Rules of this world
Light can be carried, stored and spent, never made. Machines do the job they were given, for ever.
Never: magic words, chosen heroes, anyone evil.

## Places
The yard: moss green and stone grey, one warm window. Feeling: someone still sweeps here.
Marrow Point: never seen, only a dark line past the wall. Feeling: someone is out there.

## Characters
ODRUN, the keeper. Voice: dry, short, looks away from anything kind.
  Want: get the light to the coast.     Need: to be looked after too.
  Lie: "Cold is for people with nothing to do."
  Won't say: the boat is his daughter's, and they don't speak.
  Shape: square, low, one warm colour (the lamp on his belt).
THE WALKER, the player. No name, no lines except choices. Steady arc: changes Odrun, not themself.
THE SWEEPER, the hazard. A cleaning machine that still tidies away anything that stands still.
  It is the theme in a machine: it gives and gives and never asks who for.
THE FOX, a friend. Follows whoever carries light. No lines.

## The chain
The lamp is failing, therefore Odrun needs the key, but the sweeper guards it, therefore he asks
a stranger, but the key holds one night, therefore boat or yard goes dark.

## Quest: The lamp key
Asks: Odrun. Doesn't say: whose boat it is, until you hold the key.
Does: jump the sweeper, carry the key.       Turn: "My daughter's boat."
Choice: send it (he goes cold) or keep it (the boat waits for morning). Nobody dies either way.
Seen afterwards: night falls, the gate lamp lights. Sent: the boat lights up. Kept: nine lamps on the wall.
Flags: asked, place, kind, key, send, keep.
  kind -> he admits he will be cold, so the same choice now weighs more.

## Endings (3)
Send:  "Odrun stands in the dark yard and counts to a hundred. At ninety, a horn answers."
Keep:  "Odrun drags a second chair beside the lamp and leaves it empty, facing the sea."
Never spoke to him: "You are over the hill before anyone can say thank you."

## Planted -> paid
"Boats come home" (what is this yard?) -> the horn / "You look cold" -> "If that key leaves, I will be."
```

Look at what it does **not** have: a villain, a prophecy, a war. One want, one price, one person who won't say the thing. Start this small.

## 8. Story checklist

- [ ] The theme is a question, and a smart friend could argue either side.
- [ ] The first minute has a reason to keep going, with no explanation.
- [ ] Every beat joins the next with "therefore" or "but".
- [ ] Each named character wants something, hides something and sounds different with the names covered.
- [ ] Each quest has a verb, a turn and something you can see afterwards.
- [ ] Each choice costs something on both sides.
- [ ] The last picture answers the first.
- [ ] A person who skips all text can still finish and still knows where to go.
- [ ] Every name was searched (10). Nothing comes from another game, film or book.

## Ready prompt (step 0, story part)

```
Build it: write the story bible for {GAME}. No code.
Read 06, 22 and GAME-BRIEF.md. My idea: {2-3 lines}. Story level: {0 / 1 / 2 / 3}.
1. Give me 3 themes, each as a question with two good answers, and say which mechanic asks it. I pick one. Stop and wait.
2. Fill WORLD.md in the shape of the worked example in 22 section 7: world, theme, tone, rules, places, characters (want, need, lie, won't say, shape), the chain with "therefore" and "but", quest cards, endings, planted and paid.
3. Run the checklist in 22 section 8 on it and tell me honestly which lines fail.
```
