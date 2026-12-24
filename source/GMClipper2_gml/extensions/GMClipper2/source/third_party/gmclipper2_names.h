// GMClipper2: our copy of Clipper2 and earcut live under names of their own, so that another extension with its own copy (GMProcGen
// has one) cannot clash with ours in one program (iOS links every extension into the game). Included by clipper.core.h and
// earcut.hpp, before anything else of theirs.
#pragma once
#define Clipper2Lib gmcl2_Clipper2Lib
#define mapbox gmcl2_mapbox
#include "cl_math.h"
