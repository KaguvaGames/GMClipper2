# Notes for developers

## Where things are

E = `source/GMClipper2_gml/extensions/GMClipper2`, S = `E/source`.

| | |
|---|---|
| `S/spec.gmidl` | the functions. extgen makes `S/code_gen`, the script `GMClipper2_API` and most of `E/*.yy` from it |
| `S/src/core/cl_shape.*` | shapes, booleans, offsets, Minkowski, triangles, vertices, the file format. No GameMaker in it |
| `S/src/core/cl_math.cpp` | sin, cos, atan2, acos and log of our own (fdlibm's polynomials), so that every platform gets the same bits |
| `S/src/native/GMClipper2_native.cpp` | the functions of the spec: checks of arguments, buffers, handles, errors |
| `S/third_party` | Clipper2 2.0.1 and earcut.hpp 3.2.4, with small patches ([VERSION.txt](../source/GMClipper2_gml/extensions/GMClipper2/source/third_party/VERSION.txt)), and `gmclipper2_names.h` |
| `tools/web` | the same C++ as WebAssembly: `build_wasm.sh` (emsdk on the Mac), `bridge.js`, `make_web.py` -> `E/GMClipper2.js` |
| `scripts/GMClipper2_Tools` | the functions with arrays, buffers, vertex buffers and optional arguments |
| `scripts/scr_cl_*`, `objects/obj_cl_app` | demo, measurements and self-test. `tools/gen_demo_yy.py` makes their .yy files |
| `tests/core_test.cpp` | the C++ alone, with one checksum of all its results |

## How it works

- **Whole numbers.** Shapes keep `Paths64` in steps of 1/scale pixel (1000 by default). Clipper64 is exact on whole numbers, so
  the same input gives the same bytes on every processor. Only adding circles, rotating, offsetting round corners and the
  double functions compute with fractions.
- **The same bytes everywhere:** everything is compiled with `-ffp-contract=off` (`/fp:precise` on Windows). Without it, ARM
  processors join a multiplication and an addition into one step and round differently. Clipper2's `std::sin`, `cos`, `acos`
  and `atan2` were replaced by `gmclip::det_*`, as the system libraries differ in the last bit. `std::sort` of the
  intersections became `std::stable_sort`, and earcut uses `stable_sort` too.
- **Simple shapes.** A shape remembers whether its closed paths are simple (no overlaps or crossings). Every result is; paths you
  add make it not simple, and then each question (area, point test, triangles, combining) works on a union of it by its fill rule.
  `clipper_shape_union_self` stores that union.
- **Filled Minkowski.** Clipper2's `MinkowskiSum` of closed paths gives only the band the outline sweeps. We add the interior of
  `path`, moved by the pattern's first point, and take the union.
- **Triangles** come from earcut (on the whole-number coordinates, so they are exact), not from Clipper2's triangulation, which
  is still a beta and hung on random shapes in GMProcGen.
- **Results of the extension** (paths, triangles, vertices, files) are made first and held; GML asks for the size, makes a buffer
  of it, `__clipper_held_read` fills it, and `buffer_set_used_size` marks it full. extgen's arrays have a 16-bit length, so
  everything large goes through buffers.
- **Names.** GMProcGen has a Clipper2 and an earcut of its own. On iOS all extensions land in one program, so
  `gmclipper2_names.h` renames the namespaces `Clipper2Lib` and `mapbox` to `gmcl2_*`. It is included before everything else.
- **The file:** "GCL2", version 1, scale (f64), fill, simple, counts, then the points as int64, and a CRC-32 at the end.
  Everything is checked before memory is taken. A file of another scale is converted when it is loaded.

## Build

| | |
|---|---|
| glue code, after a change of the spec | `tools/mac/extgen.sh` (also puts the HTML5 fixes back) |
| Windows | `tools/windows/cl_build.ps1`; with Igor and the self-test: `cl_task.ps1` |
| Linux | `tools/linux/cl_build.sh` on the Ubuntu machine (22.04 area for its older glibc); with the self-test: `tools/linux/run_linux.sh` (compiles the game on the Windows PC, runs it in the Ubuntu desktop with `lxrun`) |
| macOS, with the self-test | `tools/mac/cl_run_mac.sh` |
| Android | `tools/windows/cl_android.ps1` (CMake), or `tools/windows/cl_android_ndk.sh` (only an NDK), then `cl_apk.ps1` |
| iOS | `tools/mac/cl_ios_build.sh`, then `cl_ios_sim.sh` |
| HTML5 | `tools/web/build_wasm.sh`, then `run_web.sh` |

Never run `gm-cli resourcetool` on the project. Igor builds a copy, never this folder.

## Test

- `bash tests/run.sh [rounds]` and `SAN=1 bash tests/run.sh` (address and undefined behaviour sanitizers): the C++ alone. With
  300 rounds the checksum must be `7e3d2e5a47e8ac69`, with 2000 `dcb7a9b6d50e90ef`, on every platform.
- The demo tests itself with `GMCLIPPER2_AUTOTEST=1`, `-autotest` or `?autotest=1` (and the configuration `Autotest`, for
  phones): every function, wrong input, damaged files, random shapes, 32 checksums of results, then a picture of each page, then
  every button of every page pressed once. It writes `gmclipper2_autotest_log.txt`; its last line is `RESULT=PASS` or `FAIL`.
- `GMCLIPPER2_SPEED=1`, `-speed` or `?speed=1`: only the measurements, with 60 rounds. Let nothing else run.
- The checksums are in `cl_known()`, the number of checks in `CL_CHECKS`. A run that leaves something out is no pass.

## A newer Clipper2

Replace the files in `S/third_party/Clipper2`, apply the patches listed in `VERSION.txt` again (the include of
`gmclipper2_names.h`, the `det_*` functions, `stable_sort`, no `triangulation.h`), note the version and sha256, then run all
tests. A newer Clipper2 can put points in another order or place: take the new checksums from the log of one platform, and all
others must agree with them.

## Traps that cost time

- GML has no `1e20`: write `power(10, 20)` or the digits.
- `[$"text"]` is read as a struct accessor `[$`. Write `[ $"text"]`.
- `f()[1]` doesn't compile in 2024.14: put the result in a variable first.
- GameMaker's `<` is false for numbers closer than 0.00001 (its epsilon): `abs(a - b) < 0.000000001` is never true. Use `<=`.
- An extension function called with too few arguments compiles; the missing ones arrive as something that is not a number.
- `buffer_get_size` of a buffer just deleted fails: read it first.
- GameMaker 2024 gives handles for vertex buffers, so `vb >= 0` is no test: use `clipper_failed(vb)`.
- extgen calls a GMIDL argument `other` reserved: it is called `from` here.
- The Mac mini has no Rosetta, so x86_64 can't be tested there; the iOS simulator runtime that names a phone model
  (`iOS-27-2-iPhone19-4`) can't make a simulator of another model: `cl_ios_sim.sh` picks the plain one.
