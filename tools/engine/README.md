# Our own web engine: how the two small templates in tools/web are made

A web template is the engine itself, compiled for a browser. The official one holds everything the engine can do. `tools/web/web_2d.zip` and `web_3d.zip` are the same engine, same version, without the parts that no game of ours uses. **You need this page only to make them again**: after a step to a new engine version, or when a game wants a class that is out. To use them, see `studio.gd -- web`.

## Files
| | |
|---|---|
| `profiles.json` | What is left out, each line with its reason. After a reason may stand words that name no class but need that part too |
| `build_web.py` | Checks the tools, copies the source, compiles, packs, writes the json. Changes nothing outside `--work` and `--out` |
| `measure.cjs`, `bench/` | Compares templates in a real browser: sizes, start, steps per second; finds out which classes one lacks |
| `../web/web_2d.json`, `web_3d.json` | Made by both: version, commit, switches, sizes, and what is `gone` |

## Make them again
```
git clone --depth 1 --branch 4.7.2-stable https://github.com/godotengine/godot ../godot      # or any fork
python3 -m venv ../tools && ../tools/bin/pip install scons
git clone https://github.com/emscripten-core/emsdk ../emsdk && ../emsdk/emsdk install 4.0.20 && ../emsdk/emsdk activate 4.0.20
python3 tools/engine/build_web.py check --scons ../tools/bin/scons --emsdk ../emsdk
python3 tools/engine/build_web.py build 2d --source ../godot --work ../work --scons ../tools/bin/scons --emsdk ../emsdk
node tools/engine/measure.cjs tools/web/web_2d.zip --full <official web_nothreads_release.zip> --write
python3 -m unittest discover tools/engine/tests && proof/run-tests.sh test_web_template
```
- `--dry-run` prints the exact command and runs nothing.
- Linux and macOS. The 2D one took about 12 minutes on 4 cores; the time of the 3D one was not written down.
- **The version must be that of the editor that exports.** A new engine version: put the compiler its official template names at the start into `EMSCRIPTEN` in `build_web.py`.
- `LICENSE.txt` and `COPYRIGHT.txt` in `tools/web` come from the root of the source: copy them again too. The engine asks that they go along with it.

## Bring a class back
Delete its line in `profiles.json`, build both, measure with `--write`. Until then the game takes the official template: `studio.gd -- web full`.

## What was tried
Measured with `measure.cjs --again 2` in Chromium on a computer without a graphics card, while others worked on it: so the columns can be compared with each other, not with a phone.

| Template | Zip, MB | On the line, gzip | On the line, brotli | Start, s | Rules, steps a second | 2D bodies | 3D bodies |
|---|---|---|---|---|---|---|---|
| `web_2d.zip` | 6.6 | 6.8 | 4.7 | 0.9 | 283 | 407 | none |
| `web_3d.zip` | 7.8 | 8.2 | 5.5 | 0.9 | 283 | 403 | 456 |
| the official one, without threads | 10.3 | 10.2 | 6.9 | 1.6 | 281 | 402 | 455 |

- Both zips are packed once more, tighter, after the build: `repack.py`. The files in them are the same; a copy of the whole studio is 0.7 MB smaller by it.
- Remi Studio (`web/remi`) runs on `web_2d.zip`: its whole visit in a real browser is green with it, on desk and phone size.
- What a game needs and a template lacks is asked before the export (`web.gd`, `missing`). In Remi Studio that found a line that a browser would only have told in its console.
- All ten games of `proof/arcade` were exported with `web_3d.zip`, begun and played for some seconds each in Chromium: none wrote an error, and their pictures were looked at.
- Not tried: Safari, Firefox, a real phone, a real graphics card.
