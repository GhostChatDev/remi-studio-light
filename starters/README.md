# Starters: what `tools/studio.gd -- new <kind>` makes a game from

`side-action/` is a whole small game without its kits. The command copies it, fills the blanks, adds the kits and imports the result, so that it can be played at once; `check` in the new game then runs all its tests. `proof/run-tests.sh test_starters` does both for every kind here.

**A kind that is a thin layer:** `"from": "side-action"` in its `starter.json` lays its files over that one; `"without"` names files of it that this kind does not take. `endless-run/`, `run-shoot/`, `castle/`, `duel/` and `jazz/` (a boss on the beat) are made so. `town/` lies over `adventure/` in the same way: its `game/town.json` is made from a sentence by its own `tools/place.gd` (`studio.gd -- place "..."`). Its own classes have names of their own (`GameRun`, `RunBot`), and its `data.gd` holds only names that the one of `side-action` has too: Remi Studio carries all kinds in one web game.

**A new kind** is a new folder with:

| File | What |
|---|---|
| `starter.json` | `{"says": "one line for the list", "kits": ["action", "sound", "test"]}`. Kits that these need (their `kit.json`) come along by themselves. `"slow": ["test_x"]`: tests of a minute or more, which `check` runs only when they are named. `"long": ["test_x"]`: tests of many seconds, with which it begins. Those of a kit stand in its `kit.json`. `"template": ["pic"]`: this start is finished and gets a ready game on GitHub, with these kits more |
| `project.godot`, `export_presets.cfg`, `.gitignore`, `CLAUDE.md` | as in `side-action` |
| `AGENTS.md` | at most 3,000 characters: commands, what to change where, which sections to read for the next jobs, rules |
| `TEAM.md` | how several agents work on one big job: own files, one list, one who joins. The same text in every start |
| `game/data.gd` | every number, word and the room, in one place |
| `game/hero_body.gd`, `game/foe_body.gd`, `art/` | the look of both as data for `kit/draw`, and the sheets baked from it. `test_rules` wants them to belong together: after a change bake again (the first lines of `hero_body.gd` say how) |
| `game/place.gd`, `art/place*` | the lit place behind the walls as data for `kit/stage`, and what is baked from it, a second. `test_rules` wants them to belong together too |
| `game/tune.txt`, `game/tune.res` | the tune, and what `kit/sound/tools/make_sounds.gd` makes of it |
| `tests/test_play.gd`, `tests/test_rules.gd` | a bot reaches the goal with the buttons of a player; the rules hold however the numbers change |
| `tests/yard.gd` | a room for practice: the tests of the hero, his weapons and his blows play in it, so a new `ROOM` never turns them red |
| `tools/look_stage.gd`, `tools/film.gd` | the place where moves are filmed, with a foe in reach; pictures for whoever can't play |

Blanks in text files: `{{title}}` the name as typed, `{{name}}` the same for inside quotes, `{{id}}` only a-z and 0-9, `{{studio}}` the way from the game to this repo.

Along with these the command copies `tools/godot`, `tools/pictures`, `tools/apps/games*` (makes apps of the game, 08 section 10) and itself, so a game needs no studio beside it. A person may begin in a repository that GitHub just made: README, licence and .gitignore stay theirs.

Keep it small. Somebody who has never seen it must be able to change the hero, the foe and the room at once.

`from=remi.json` at the end of the command makes `side-action` with all that was chosen in Remi Studio (`web/remi`); `tools/remi.gd` writes it in. Each of its changes looks for one exact line of the starter and says so when that line is gone.

**Working on a starter:** it has no `project.godot` that runs here, because its kits are missing. Make a game (`new side-action /tmp/try "Try"`), change it there, copy `game/`, `art/`, `tests/` and `tools/` (without `studio.gd`) back, then run the test above. That test also changes what people change first (`WISHES` in `proof/arcade/tests/test_starters.gd`: a longer chain, a higher jump, a larger picture) and wants everything green: a rule may ask for good feel, never for the numbers we began with.

## Templates: our games as ready starts

A starter with `"game": "<name>"` in its `starter.json` lays `proof/arcade/games/<name>/` as it is into `games/` of the new game, behind a first page with the keys and PLAY (`fighter/`, which all the others are made `from`). `"whole": "proof/<name>"` takes a whole small project. There too: `"where"` (the table of its AGENTS.md), `"read"` (sections), `"3d"`, `"songs"` (the tunes of the kit sound it plays; the others are left out), `"alone"` (tests that can not run beside one another). What a copy of the studio as one file lacks, `new` fetches from GitHub, of the same commit. `test_starters_templates*.gd` makes and opens every one of them, and the page "Templates and tools" (`web/remi/tools/templates.js`) offers each to download, showing no game. `"label"`: what the kind is called there. A template shows no name of our example on its title screen: `"plain"` lists `[file, the words there, ours]`, with `{{TITLE}}` for the new game's name (`launcher.gd` has `title_name()` for code). `new` is red when the words there are gone.

## The ready game that people copy with one tap

Each finished start has a repository of its own on GitHub, marked there as a template. `godot --headless -s tools/template.gd -- side-action ../side-action-game "My Game"` makes its files: the game of `new`, the kit for a drawn hero, a README for people (`TEMPLATE.md`), the commit of this studio in `studio.json`, no word of this machine, all tests green. It pushes nothing. After a change of a start make it again in a new folder and bring the files there with a normal pull request; `studio.json` shows how old a template is. `proof/run-tests.sh test_template` looks after it.
