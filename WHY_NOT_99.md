# Grimholt: the percentages we can’t move, and why

December 25, 2026

**Update, 3 PM the same day.** The newest score is **75%** again. Sound rose from 65 to 68 and Music from 63 to 68. Movement slipped from 69 to 68 and Originality from 71 to 70, which is within the noise. All models are frozen, so every "draw" item below is off the table. After that score, and not scored yet:

- a stunned boss falls onto his own weapon and heaves instead of leaning back
- enemies hold the raised weapon a beat longer, then strike fast
- warning rings that touch share one edge
- you flash red when hit, and show through trees and big enemies
- the music dips under heavy blows
- a dead boss's attacks die with him

## The short answer

The latest score is **75%**, and four parts hold it there: Music 68, Sound 68, Movement 68 and Originality 70.

- **The four stuck parts are not enough on their own.** If all four rose to 85, the total would be about 79.
- **99 is not a realistic number on this scale.** The critic’s 100 means level with the genre’s very best, and 85 means a really good commercial release. An average of 99 would need all 14 parts to match games made by large teams over years.
- **Three of the four share one cause.** Every sound, tune and movement is made by code. Nobody has performed, recorded or animated anything, and the critic can tell.
- **Low 80s is a fair next target.** Going well past that most likely needs recorded sound or music, hand animation, or both.

## Every score, part by part

| Part | Latest | Lowest | Highest |
| --- | --- | --- | --- |
| Depth | 84 | 79 | 84 |
| Items and loot | 82 | 80 | 84 |
| Monsters and bosses | 78 | 73 | 79 |
| Lighting and colour | 78 | 75 | 78 |
| Menus and readability | 77 | 71 | 77 |
| World art | 75 | 74 | 78 |
| Combat effects | 75 | 71 | 78 |
| Characters | 74 | 70 | 78 |
| Hit feedback | 74 | 72 | 78 |
| Pacing | 74 | 64 | 75 |
| **Originality** | 70 | 66 | 71 |
| **Movement and animation** | 68 | 66 | 69 |
| **Sound effects** | 68 | 62 | 68 |
| **Music** | 68 | 60 | 68 |

The total over those five scorings was 74, 71, 71, 75 and 75. Two scorings of almost the same build can differ by 2 to 4 points, so a one-point rise means nothing.

## The four stuck percentages

### Music: 68, between 60 and 68

**Why it is stuck**

- Every instrument is a formula. The breath, bow noise and timing of the lyre, fiddle, flute and horn are all imitated, not played.
- Loops are short. Lands run 40 to 71 seconds, and boss tracks 27 to 38 seconds. Boss fights can last longer than their track, so players hear it repeat mid-fight.
- Each land has a single tune, played twice per loop with the second pass thicker.
- The critic can’t hear. It reads pictures of the sound, and so do I, so nobody working on it knows if a tune is good.

**What I tried:** a melody per land, one shared theme, drums that come in during fights, a tempo and key for each boss, fuller second passes, quieter bass. The score went 65, 62, 60, 63, 68. The last rise came with tracks two to three times as long and a second tune for each.

**Do next**

1. Have a person listen to all 15 tracks and mark keep, fix or replace. This has never been done.
2. Record or commission real playing for the main tune and the first boss, then compare.
3. If it stays made by code: 2 to 3 minutes per land, with a quiet middle and a second tune.

**Files:** `tools/music.py`, `snd.gd`

### Sound effects: 68, between 62 and 68

**Why it is stuck**

- All of the roughly 270 effects are made from noise and tones. Steel, leather, bone and voices are the hardest things to fake this way.
- Different weapons still sound too alike. The critic keeps asking for a body of its own for each.
- Fights are dense. When everything is loud, no single blow stands out, and there is no quiet before a boss’s big attack.
- Recorded sound packs are ruled out unless they are clearly better, so the biggest jump is off the table.

**What I tried:** several versions of each sound, a harder front edge, less mud, steel in the hits, a new bow, blows that push the rest of the mix down, two rounds of balance changes. The score went 68, 62, 62, 65, 68. The last rise came with a sound of its own for each weapon and a breath of quiet before big attacks.

**Do next**

1. Record about 30 real sounds on a phone: chopping wood, a knife on a pan, wet cloth, boots in gravel, grunts. Layer them under the current ones. They would be yours alone, with no pack involved.
2. Drop the ambience and music for half a second before each boss’s signature attack.
3. Give each of the 8 weapons its own body sound, so they can be told apart with eyes closed.

**Files:** `tools/sound.py`, `tools/tight.py`, `snd.gd`

### Movement and animation: 68, between 66 and 69

**Why it is stuck**

- Poses are typed in as numbers and drawn by code. Nobody has animated them, so weight and follow-through are guesses.
- There are no drawn reactions. A struck monster shows the first frames of its death for a moment. A struck boss only flashes, and his body never moves.
- When a boss is broken to his knees, he is also shown in the first frames of his death, not kneeling and breathing.
- Boss deaths are drawn from only 2 directions out of 8.
- Frame counts are low: 6 standing, 10 to 12 walking, 10 to 12 attacking.

**What I tried:** new bodies, steps matched to ground speed, real attack poses, a second swing for every hero, a bow draw, a lunge, monsters that circle and feint, bosses that flash when struck. The score went 68, 66, 67, 69, 68.

**Do next**

1. Draw three new boss actions: struck, kneeling while breathing, getting up.
2. Draw one struck pose per monster and champion.
3. Draw boss deaths from all 8 directions.
4. Check every change frame by frame at 30 a second. A slower strip hides the problem.

**Files:** `tools/gore.py`, `tools/builds.py`, `tools/bake.py`, `Mob.key` and the body drawing in `world.gd`

### Originality: 70, between 66 and 71

**Why it is stuck**

- You asked for Diablo II’s mood without copying it. The critic marks down anything that looks borrowed, and it named four things as openly Diablo II: the two globes, the campfire hero screen, the gambler and the grid bag.
- The new ideas arrive late. Godblood, the strongest one, only appears after the story ends.
- The task board is mostly kill counts, like every other game in the genre.

**What I tried:** a Norse world and names of its own, Godblood in place of runes, giant landmarks, a different quest order per land, duels, cursed chests, stones that sing. The score went 66, 66, 68, 71, 70. Godblood can now be tasted after the first boss, and half the tasks are no longer kill counts.

**Do next**

1. Replace the globes with something Norse, such as drinking horns or carved stones that fill.
2. Give the hero screen its own scene, such as a longship or a mead hall.
3. Let players taste Godblood once in the first land.
4. Swap half the kill-count tasks for things only this world has.

**Files:** `ui.gd` (`hud`, `title`, `create`), `data.gd` (tasks, quests)

## Reasons that hold the whole score down

- **One critic scores 14 things from recordings.** It sees robot-played clips and stills, never touches the game, and can’t hear. A great feel in the hand earns nothing.
- **The score wobbles.** With 2 to 4 points of noise, a real improvement of one point can’t be seen, so good and bad changes look the same.
- **New features cost points before they earn any.** The build with the workshop, party quests and Godblood dropped the total from 74 to 71. A round of fixing brought it to 75.
- **Fixing one thing breaks another.** Making good items rarer stretched some boss fights to 8 minutes, which hurt Pacing until boss life was cut.
- **No measurements from a real phone.** Frame rate, battery, vibration and voice chat are untested by me. Only players can report on them.
- **Robots are not players.** They tell me a hero can finish the story, not whether it is fun.

## Rules for whoever picks this up

**Do**

- Hold one button to attack, tap abilities, tap loot to pick it up.
- Show a small timer on anything that fires by itself.
- Keep danger red and low, and the player’s own fire gold.
- Make what blocks you match what you see.
- Write quests in plain words: what to do and where.
- Film before and after each change, and show pictures before an update.
- Change one stuck percentage at a time, so the next score means something.

**Don’t**

- Send a build to TestFlight without a fresh yes from Ben.
- Put Apple keys anywhere except the repository’s secrets.
- Bring back automatic skills, automatic pickup, the “% better” number or the “best” button.
- Copy Diablo II’s things. Only its mood is wanted.
- Let anything look machine-made.
- Download sound packs without asking Ben.
- Add new features to raise the score.

## Getting a new agent working

Give it the project zip and this message, with one of the four parts filled in:

```
Unzip Grimholt and read START_HERE.md, then WHY_NOT_99.md.
Your only job is: Movement and animation (69%).
Work through its "Do next" list in order. Touch only the files listed for it.
Before you change anything, film the game as it is now.
After each change, run tools/qa/parse.sh and film the same fight again.
Show me before and after pictures. Never send anything to TestFlight.
```

The four parts mostly live in different files, so two agents can work at once if they take different parts. Movement and Originality both draw on screen, but one stays in `world.gd` and the art tools and the other in `ui.gd` and `data.gd`. Music and Sound effects share `snd.gd`, so give both to the same agent.

## What only Ben can unblock

- [ ] Listen to the 15 music tracks with headphones and mark each keep, fix or replace.
- [ ] Decide whether recorded sound is allowed: your own phone recordings, a paid musician, or neither.
- [ ] Decide whether to pay an animator for boss reactions, or stay with art made by code.
- [ ] Say whether the globes, campfire screen, gambler and grid bag can change. They cost Originality points, but they are also part of the mood you asked for.
- [ ] Report from real phones: smoothness, heat, vibration and voice chat.
