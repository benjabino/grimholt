# Grimholt: start here

An original Norse co-op action RPG for iPhone, landscape, made in Godot 4.7. Four classes, 36 abilities, four lands, five bosses, an endless dungeon ladder, parties of up to four through Game Center. It is live on TestFlight.

What is holding the score down, and what was already tried, is in `WHY_NOT_99.md`. Read this page first, that one second.

## Open it
- **On Windows or Mac:** install Godot 4.7 (standard version), Import, pick `project.godot`, press play. Mouse is your thumb. The first import takes a few minutes.
- **On Linux, for an agent:** `bash tools/qa/setup.sh`, then `export GODOT=...` as it prints.

## Where everything lives
| File | What is in it |
| --- | --- |
| `data.gd` | Every number and word: classes, abilities, monsters, bosses, lands, quests, gods |
| `prog.gd` | Heroes, items, workshop, Godblood, saves |
| `level.gd` | Making the lands and dungeons |
| `world.gd` | The game itself: moving, fighting, monsters, bosses, drops, drawing the world |
| `ui.gd` | Every screen and everything drawn on top of the fight |
| `net.gd`, `gc.gd`, `ios/plugins/gc/` | Parties, chat, voice, trading, Game Center |
| `cloud.gd`, `ios/plugins/gc/cloud_core.h`, `ios/iCloud_schema.ckdb` | Open parties, the market and reports, kept in Apple's iCloud. Hidden until `ios/cloud.txt` holds the container name |
| `store.gd`, `ios/plugins/gc/store_core.h` | The full-game purchase. Asleep until `ios/store.txt` holds the product name; until then nothing is locked |
| `snd.gd` | The live sound mix |
| `main.gd` | Start, saving, going from place to place |
| `shaders/` | Light, ground, heroes' armour colours, all spell effects |
| `art/`, `snd/` | Finished pictures and sounds. Never edit by hand, they are made by `tools/` |
| `tools/bake.py` and friends | Draws all art. `bash tools/one.sh PART` redraws one sheet and puts it in the game |
| `tools/allsound.sh` | Makes every sound and all music again. Use this, not the single scripts, or old music comes back |
| `test/bot.gd` | Robot players |
| `tools/qa/` | Checks, filming, pictures of sound |
| `store/` | App Store text, privacy policy, age rating answers, review notes |
| `server/`, `shard.gd` | A shared open world for 10 to 50 players. Switched off, not needed |

## Check your work
| Command | Takes | Tells you |
| --- | --- | --- |
| `bash tools/qa/parse.sh` | 10 to 60 s | Every script still reads. Run after every edit |
| `bash tools/qa/run.sh --test=ci` | 1 to 2 min | All 36 abilities and their 72 splits work |
| `bash tools/qa/check.sh` | 8 to 15 min | Everything: abilities, buttons, portal, loot, reach, parties |
| `bash tools/qa/run.sh --test=war --cls=warrior --d=1,10,20` | 2 min | Kills a minute, deaths and lost life in the endless dungeons |
| `bash tools/qa/run.sh --test=reset` | 10 s | A new save generation wipes once and keeps a copy |
| `bash tools/qa/run.sh --test=hall` | 30 s | Pictures of every boss hall |
| `bash tools/qa/play.sh warrior 120` | 10 to 20 min | A robot plays the whole story: levels, deaths, drops |
| `bash tools/qa/deal.sh` | 1 min | Two friends trade, call one off, one blocks the other |
| `bash tools/qa/run.sh --test=shelf --cloud=/tmp/shelf` | 1 min | Market, party list and reports, with a folder playing iCloud |
| `bash tools/qa/run.sh --test=taste` | 1 min | The first Godblood, and all 32 board tasks |
| `bash tools/qa/run.sh --test=sale` | 1 min | The purchase, with nothing charged |
| `bash tools/qa/run.sh --test=lord` | 1 min | Every boss runs into a pillar, kneels, gets up |
| `bash tools/qa/clip.sh a --cls=archer --area=0 --lv=5` | 1 to 3 min | Films a fight with sound |
| `python3 tools/qa/film.py a 8 20 1` | 5 s | 20 frames in a row round the hero, for judging movement |
| `bash tools/qa/shots.sh warrior 0` | 4 min | Stills of town, fights, a dungeon, the boss and every menu |
| `python3 tools/qa/loud.py a` then `soundpic.py a 8 .2 12` | 10 s | Loudness and a picture of the sound |
| `bash tools/qa/critic_pack.sh` | 25 min | Plays, films and photographs everything the critic looks at, into one folder with its brief |
| `tools/qa/critic_brief.txt` | | The exact brief the critic scores from. Keep its “True facts” paragraph up to date |

Scripts write to `/tmp/grimholt` unless `OUT` says otherwise (`export OUT=...`).

## The ability web

One round stone for everybody, 553 places. Four heroes sit around it (warrior, rogue, archer, sorcerer), 129 places each, and every hero grows outward from a start of their own. The middle has 37 places that belong to nobody (`MID`, group 96) and opens every other start. It is cut into the same stone as the other menus. It must not look like a real tree (no bark, no leaves) and it must not look like wood. Both were tried or came close, and Spencer didn't like it.

| What | Where |
| --- | --- |
| What sits on each path | `TREE` in `data.gd`. Places 0 to 9: ability, 2 passives, ability, passive, keystone, then the second branch: passive, ability, passive, keystone |
| How each ability splits | `TW` in `data.gd`. `x_` multiplies a number, `a_` adds to it, anything else replaces it |
| Powers where two paths meet | `MEET` in `data.gd` |
| The rings: three small bonuses and a large one | `WHEEL` (what they are) and `WHEELS` (which ones each side has) in `data.gd` |
| The bargains at the edges | `PACT` in `data.gd` |
| The endless one at the start (Cornerstone) | `HEART` in `data.gd`, 2% damage and 1% life a rank in `stats` in `prog.gd` |
| Where things sit and what comes after what | `ASH`, `PAR`, `WAT`, `OAT`, `CROSS`, `NEED` in `data.gd` |
| The rules | `leaf`, `beside`, `why_not`, `learn`, `stuck`, `unlearn`, `skt` in `prog.gd`. In a node's `b`, 24 more is the next hero's side |
| What the large bonuses do in a fight | `tips` and every `S.keys.has(...)` in `world.gd` |
| The weave (25% for using another path than last time) | `weave` in `world.gd`, `WEAVE` in `data.gd` |
| The picture | `python3 tools/web.py` after moving anything in `ASH`. Icons: `python3 tools/icons2.py` |

Tests: `--test=climb` works it with fingers alone, `--test=ash` takes pictures, `--test=tips` (add `--wheels=1`) tries every power against the same crowd, `--test=moves --tw=1` films every split. The robots spend points by `--build=pure`, `two`, `wide` or `far`.

## Nothing without a job

Every stat, object and mark in the game does something for the player. Keep it that way. A few that are easy to miss: the floor of a room says what is in it (rune ring: champions, gold tiles or rug: treasure, blood: a big pack), a boss floor lights up before his biggest attack, guarded stones give a minute of power when broken, and the third blow of the held attack is the heavy one.

## Do
- Hold one button to attack. Abilities are tapped. Anything that fires by itself shows a small timer.
- Loot is picked up by tapping it, never by walking over it.
- Keep the fight clear: warnings and enemy fire red and low, the player's own fire gold.
- What blocks you must match what you see. Sizes are in `level.gd` (`prop`, `block`) and `world.gd` (`wide`).
- Show pictures of a change before it goes in an update.
- Quest text in plain words: what to do and where.
- Film before and after, and look at both.

## Don't
- Don't send a build to TestFlight without a fresh yes from Ben. Pushing code never sends one.
- Don't put Apple keys anywhere but the repository's secrets.
- Don't add automatic skills, automatic pickup, a "% better" number or a "best" button. All were asked to be removed.
- Don't touch the models. Items, heroes, monsters, bosses and scenery are frozen as they are (Ben, December 25). Moving the pictures in code is fine, redrawing them is not.
- Don't copy Diablo II. Its mood is wanted, its things are not (runes became Godblood for that reason).
- Don't let anything look machine-made. That is the one thing that ends the project.
- Don't download sound packs. Ben is worried they will sound cheap; ask first.
- Don't add features to raise the score. New features brought it down (74 to 71) until they were polished.
- Don't raise a score by changing the critic's brief.

## Traps that have already cost hours
- A new picture sheet must be added to the list in `world.gd`, `_ready`. Otherwise it is invisible, with no error.
- Values out of a Dictionary or Array need a written type (`var x: float = d.x`), or the script does not load.
- In a one-line `for a in b: x(); y()`, `y()` is inside the loop. A one-line `if a: if b: x()` followed by `else` belongs to the inner `if`.
- The iPhone draws with a different renderer than this computer. Test shaders on both (`--rendering-driver vulkan --rendering-method mobile`).
- The screen is 852 by 393 points. Text under 11 points cannot be read on a phone.
- Fewer drops make bosses last longer. After any change to loot or damage, run `play.sh` for two classes.
- Boss life in the endless ladder is multiplied by 3 in `spawn` (`world.gd`); story bosses are not.
- Saves from the last TestFlight build must still open. Add new fields through `P.fix`.
- `think`, `steer` and drawing run every frame on a phone. No new arrays or dictionaries there.

## Starting everyone over

Raise `GEN` in `prog.gd` by one. On first open, each phone copies its old save to `grimholt_before_N.json`, then begins empty. Settings, the phone's id and the block list stay. Raise `VER` in `net.gd` too, so heroes from before the reset cannot trade with the new ones.

## How strong heroes feel

- `D.mass(level)`: how much life an ordinary enemy keeps. It falls from 1 at level 7 to 0.36 at level 45, while packs grow to match. Experience, gold, drops and fury per kill shrink with it.
- `D.RUSH`: kill streaks and the speed they give.
- `D.STEP` and `D.FEAT`: what the held attack learns at weapon mastery 5, 10, 15 and 20.
- Past level 60, `par` counts levels that give 2% damage and 1% life each.

## Where the story makes you stop and grow

Spencer asked for points where you have to run dungeons first, unless you bring a stash of great gear.

- `D.QUP`: how much experience the main quest gives in each land. It leaves you about three levels short of each boss on purpose.
- `D.HOLLOWXP`: what one hidden dungeon of your size is worth, 0.42 of a level.
- `D.gap`: being more than one level short costs 9% of your damage and adds 13% to theirs for each level. Off in the endless dungeons.
- A story boss heals fully when everyone has died or left. Before this, dying over and over beat any boss.
- When you are short, the arrow and the quest line point to the nearest hidden dungeon (`short`, `tat` in `world.gd`).
- To check: `--test=play --rush=1` goes straight at every boss, and `--twink=22` gives that robot perfect level 22 gear. The first should be slower than playing normally, the second much faster.

## Voice chat

`ios/plugins/gc/vox.h` is the whole of it: one Apple voice unit for the microphone and for friends. 0 is off, 1 is listening, 2 is talking. You hear your party from the start; your own microphone opens only when you tap Talk. The first version used `AVAudioEngine`, which restarted itself about seven times a second on every phone and never sent anything. Don't go back to it. The test that proved it runs on GitHub, on the `voicetest` branch, on a simulated iPhone.
