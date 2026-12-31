# Remi Studio Light: only what makes games

From a sentence to a running game: `SKILL.md`. Commands: `node studio.mjs` (the same tools over MCP: `mcp.mjs`).

- Never write into this folder while making a game. Write into the game's folder.
- A game has its own `AGENTS.md`: what to change where, and its full tool list (`node tools/godot/cli.mjs list`).
- A kind of 2D game that `start_game` does not have: `game_plan` gives its plan and prompt. 2D pictures from a 3D body: `sprites`.
- Handbook: read sections, never whole chapters (tool `handbook`). The tables below are what it looks in.
- Chapters name example games and pictures of the full studio (GhostChatDev/remi-2d-and-3d-studio). They are not here. Nor are `game_kit`, `make_image`, `playtest` and PROJECT-INSTRUCTIONS.md, which some of them name: use `start_game`, `sprites`, `check_game`.
- Changing this studio: change the full one, then `node tools/make_light.mjs --from <it>`. Only the files in `OWN` of that script are written here.
