#!/usr/bin/env bash
# See a hero of a pack move, from the project folder:
#   kit/pic/tools/see.sh res://art/hero sword_1,run             the pixel hero (72 px): film.png, facts.json, clip.mp4 in look_film/hero_sword_1/ ...
#   kit/pic/tools/see.sh res://art/hero sword_1 painted=300     the painted one
#   kit/pic/tools/see.sh res://art/hero sword_1 pixel=72 movie=0       more words go to kit/look/film.sh
# In a room with a foe, live, moved by the buttons:  kit/look/film.sh combo stage=kit/pic pack=res://art/hero
set -u
here=$(cd "$(dirname "$0")/../../.." && pwd)
godot=${GODOT:-godot}; pack=${1:?which pack?}; clips=${2:?which move?}; shift 2
size="pixel=72"; case ${1:-} in pixel=*|painted=*) size=$1; shift;; esac
cd "$here" && mkdir -p look_film/drawn && touch look_film/.gdignore || exit 2
printf '*\n' >look_film/.gitignore
[ -f .godot/global_script_class_cache.cfg ] || "$godot" --headless --import >/dev/null 2>&1
name=$(basename "$pack")
"$godot" --headless -s kit/pic/tools/hero.gd -- pack="$pack" clips="idle,$clips" "$size" out="res://look_film/drawn/$name" 2>&1 | grep -E '^HERO|ERROR|Parse'
[ "${PIPESTATUS[0]}" -eq 0 ] || exit 1
for clip in ${clips//,/ }; do
  kit/look/film.sh sheet="look_film/drawn/$name" clip="$clip" as="${name}_$clip" "$@" || exit 1
done
