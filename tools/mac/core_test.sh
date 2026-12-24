#!/bin/bash
# From the laptop: sends the C++ sources to the Mac and tests it there
cd "$(dirname "$0")/../.."; S="source/GMClipper2_gml/extensions/GMClipper2/source/src source/GMClipper2_gml/extensions/GMClipper2/source/third_party"
tar cf - tests $S | ssh macmini 'mkdir -p ~/Github/GMClipper2 && cd ~/Github/GMClipper2 && rm -rf '$S' && tar xf -' && ssh macmini "SAN=$SAN bash ~/tools/heavy.sh bash ~/Github/GMClipper2/tests/run.sh $*"
