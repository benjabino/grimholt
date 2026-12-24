# Grimholt

A dark Norse action RPG for iPhone. Godot 4.7, landscape. Four classes, 36 abilities, four areas, five bosses, parties of up to four over Game Center.

## Sending a build to TestFlight
Actions > Grimholt iPhone build > Run workflow. Nothing is ever sent by a push.
It needs four repository secrets: TEAM_ID, ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_P8.

## Where things are
- `data.gd` numbers and words, `prog.gd` heroes, items and saves, `level.gd` maps, `world.gd` the game itself, `ui.gd` every screen
- `net.gd` a party (Game Center), `shard.gd` + `server/` the shared open world (off until `server.txt` holds an address)
- `shaders/` light, ground and all spell effects
- `ios/plugins/gc` the Game Center piece, built by the workflow
- `tools/` makes every picture and sound: `python3 tools/bake.py`, `extra.py`, `icons.py`, `slab.py`, `icon.py`, `sound.py`
- `test/bot.gd` test robots: `--test=ci`, `play`, `shots`, `moves`, `net`, `mmo`
