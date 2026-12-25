#!/usr/bin/env bash
# Rebuilds Ubermoc-Forever-Paths (the walking maps and the route finder behind the quest trail) from Shortest Path Forever, GPL-3.0-or-later.
# Needs a checkout: UBF_SPF, default "<research folder>/shortest-path-forever" (git clone https://github.com/cjber/shortest-path-forever).
# The files are copied as they are but for one change: their global table gets a name of our own, so both addons can be on together.
# Ours, not touched here: the .toc, Start.lua, Finish.lua.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
research=${UBF_RESEARCH:-$(dirname "$(git -C "$here" rev-parse --path-format=absolute --git-common-dir)")/Project Support/Ubermoc-Forever - WoW Research and Tools}
spf=${UBF_SPF:-$research/shortest-path-forever}
out="$here/Ubermoc-Forever-Paths"
[ -f "$spf/Routing/Path.lua" ] || { echo "No Shortest Path Forever checkout at $spf (set UBF_SPF)"; exit 1; }
mkdir -p "$out"; rm -rf "$out/Nav" "$out/Data" "$out/Routing"; mkdir -p "$out/Nav" "$out/Data" "$out/Routing"
cp "$spf"/Nav/* "$out/Nav/"
# Routes, Transports, Portals and Taxi: the boats, zeppelins, the tram, the portals and the flights (Crossing.lua)
for f in RoadCells RoadEdges Heights IdleSpawns SpellTargets Routes Transports Portals Taxi; do cp "$spf/Data/$f.lua" "$out/Data/"; done
for f in PathCeiling PathGrid Path PathJobs Floor Band; do cp "$spf/Routing/$f.lua" "$out/Routing/"; done
cp "$spf/Journey/MapPoint.lua" "$out/Routing/"
cp "$spf/LICENSE" "$out/LICENSE"
grep -rl ShortestPathForeverPathData "$out" --include='*.lua' | tr '\n' '\0' | xargs -0 sed -i 's/ShortestPathForeverPathData/UbermocForeverPathData/g'
commit=$(git -C "$spf" rev-parse HEAD); version=$(git -C "$spf" log -1 --format=%s)
cat > "$out/SOURCE.txt" <<T
The files in Nav, Data and Routing are from Shortest Path Forever by cjber and contributors:
https://github.com/cjber/shortest-path-forever, commit $commit ($version).
License: GNU General Public License, version 3 or later (LICENSE in this folder). What it was built from is listed in its THIRD_PARTY.md.
Changed for Ubermoc Forever by tools/build_paths.sh: the global ShortestPathForeverPathData is called UbermocForeverPathData.
Start.lua, Finish.lua and the .toc are Ubermoc Forever's own.
T
echo "built $out from $commit: $(du -sh "$out" | cut -f1)"
