# {{title}}

A small whole game that already plays, made with Godot {{godot}}: {{says}}
Take it, give it a hero, a place and a name of its own, and it is your game.

## Begin
1. Press **Use this template** above, then **Create a new repository**. The copy is yours.
2. Tell your AI (Ghost Code or another one) what the game shall be: "My game is called ... The hero is ... She runs, jumps and ..." You can give it a drawing of your hero too. It reads `AGENTS.md` first; there stands what to change where.
3. Ask for one thing at a time, and play after each.

## Play
Get [Godot {{godot}}](https://godotengine.org/download), open `project.godot` with it and press F5. The game shows you its buttons when you need them; keys and a controller work. In a shell: `godot` in this folder.

## Is it all still good?
`node tools/godot/cli.mjs studio check` (or `godot --headless -s tools/studio.gd -- check`) runs every test, a bot plays the game to its goal, and the last line says CHECK: PASS. It takes about a minute, on a busy machine more than two.

## Where it comes from
Made by Remi Studio, commit {{commit}} (also in `studio.json`). Pictures, tune and sounds are made by code. `kit/` holds tested building blocks: they stay as they are, your own rules live in `game/`.
