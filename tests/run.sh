#!/bin/bash
# Builds and runs the tests of src/core (Linux or Mac). SAN=1: with the address and undefined behaviour checks. run.sh [rounds of random shapes]
set -e -o pipefail
cd "$(dirname "$0")/.."
S=source/GMClipper2_gml/extensions/GMClipper2/source
O=$(mktemp -d); trap 'rm -rf "$O"' EXIT
CXX=${CXX:-clang++}
F="-O2 -g -ffp-contract=off"; [ -n "$SAN" ] && F="-O1 -g -ffp-contract=off -fsanitize=address,undefined -fno-sanitize-recover=undefined"
INC="-I$S/src/core -I$S/third_party -I$S/third_party/Clipper2/include -I$S/third_party/earcut"
export F INC O S CXX
printf '%s\n' $S/third_party/Clipper2/src/*.cpp | xargs -P 4 -I{} sh -c '$CXX -std=c++17 $F -w $INC -c $1 -o $O/$(basename $1).o' _ {}
printf '%s\n' $S/src/core/*.cpp tests/core_test.cpp | xargs -P 4 -I{} sh -c '$CXX -std=c++17 $F -Wall -Wextra -Wshadow -isystem $S/third_party/Clipper2/include -isystem $S/third_party/earcut $INC -c $1 -o $O/our_$(basename $1).o' _ {}
$CXX $F $O/*.o -o $O/core_test
"$O/core_test" ${1:-2000}
