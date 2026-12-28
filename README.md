# GMClipper2

[Clipper2](https://github.com/AngusJohnson/Clipper2) for GameMaker: cut, join, grow and shrink 2D shapes, and draw them. Every
function starts with `clipper_`.

- **Booleans:** union, intersection, difference and xor of shapes with holes, by any of Clipper2's fill rules.
- **Grow and shrink** by pixels, with square, bevel, round or miter corners; **outlines** of lines with butt, square or round
  ends: roads, borders, glows, the room a unit needs.
- **Minkowski** sums and differences, **simplify**, **remove crumbs**, fast **rectangle clipping**, move, scale and rotate.
- **Ask:** area, point inside, bounds, polygons with their holes.
- **Draw:** triangles (earcut) and ready vertex buffers with colour and texture coordinates.
- **Save:** exact bytes with a check sum, the same on every platform.
- **For games:** carve and paint circles and paths (destructible ground, fog of war), merge many shapes.

```gml
// Create: ground with a hill
ground = clipper_shape_from_path([0, 400, 300, 300, 640, 380, 640, 720, 0, 720]);
vb = clipper_shape_to_vertex_buffer(ground, #8a5a3b);

// an explosion
clipper_shape_carve_circle(ground, mouse_x, mouse_y, 40);
vertex_delete_buffer(vb);
vb = clipper_shape_to_vertex_buffer(ground, #8a5a3b);

// Draw
if (!clipper_failed(vb)) vertex_submit(vb, pr_trianglelist, -1);

// standing on it?
on_ground = clipper_shape_contains_point(ground, x, bbox_bottom + 1);
```

![Meteors cut craters into layered ground, in the demo](docs/pictures/meteors.jpg)

[The guide](docs/GUIDE.md) explains every function, with recipes. [Notes for developers](docs/HANDOFF.md) say how it is built
and tested.

## When to use it

**A good choice for:**

- Ground that explosions cut away, with real holes that the game can ask about.
- Joining, growing and outlining shapes: roads, borders, glows, and the room that a unit needs.
- Checking many points in large shapes: 2,000 points took 27 ms on our Windows PC, against 1.8 seconds in plain GML.

**Better with something else:**

- Simple areas: point_in_rectangle, point_in_circle and point_in_triangle are built in.
- Fog or craters that are only a picture: drawing on a surface with a blend mode is enough and needs no shapes.
- Games that already use GMProcGen: it has the basic functions to join, cut and grow shapes.

## How it works

Shapes keep their points as whole numbers of 1/1000 pixel (Clipper2's `Clipper64`), so results are exact and the same on every
platform. `clipper_set_scale` changes the step. For one-off sums with fractions, `clipper_boolean_paths` and
`clipper_offset_paths` use Clipper2's double precision (`ClipperD`) without shapes.

Paths are flat GML arrays `[x0, y0, x1, y1, ...]`, or buffers of `f32`, `f64` or `s32` for large shapes.

## Speed against plain GML

Middle value of 3 rounds in milliseconds, from the demo's self-test (the page "Speed" runs 15 on your device; `GMCLIPPER2_SPEED=1`
runs 60). VM builds, not YYC.

| | Windows PC<br>(i7-7700HQ) | Mac mini (M1) | iOS simulator<br>on the Mac | Android emulator<br>(arm64) on the Mac | Edge without a window,<br>software drawing |
|---|---:|---:|---:|---:|---:|
| 2000 points inside a polygon of 1000 points? GML ray crossing | 1841.9 | 772.1 | 1070.9 | 828.5 | 817.3 |
| the same, `clipper_shape_contains_point` | 26.8 | 5.6 | 20.1 | 88.6 | 33.2 |
| Triangles of a star of 300 points, GML ear clipping | 77.4 | 32.2 | 50.2 | 37.3 | 116.4 |
| the same, `clipper_shape_get_triangles` | 0.95 | 0.43 | 0.60 | 0.74 | 1.6 |
| Area of a polygon of 1000 points, 100 times, GML shoelace | 86.8 | 33.5 | 49.1 | 38.9 | 101.6 |
| the same, `clipper_shape_area` | 0.25 | 0.15 | (15.0) | (9.7) | (19.8) |
| 100 craters into ground of 1000 points, `clipper_shape_carve_circle` | 46.4 | 19.9 | 38.8 | 35.9 | 125.3 |
| Union of 200 circles, `clipper_shape_union_self` | 4.0 | 1.8 | 4.6 | 11.1 | 39.9 |

In brackets: measured on a shape that was not yet clean (simple), so each call of `clipper_shape_area` cleaned it first. The
demo now cleans it once with `clipper_shape_union_self`, as the guide recommends, which took the Mac from 7.0 to 0.15 ms. GML has no way to do the last two. Linux in its virtual machine ran 2 to 3 times slower than the PC it runs on, so it has no column. Emulators and simulators are slower than
the phones they stand for, and the PC and the Mac had other work at the same time: compare inside one column.

## Results of the tests

The demo tests itself: every function, wrong arguments, damaged files, random shapes, and 32 checksums of results (paths,
triangles, vertex bytes, saved files). Then it takes a picture of each page and presses every button once.

| Platform | Checks passed | Failed | Buttons pressed | Where |
|---|---:|---:|---:|---|
| macOS arm64 | 217 | 0 | 30 | a real Mac mini (M1), runtime 2024.14.4.268 |
| iOS arm64 | 217 | 0 | 30 | the simulator (iOS 27.2) on the Mac |
| Android arm64 | 217 | 0 | 30 | the emulator on the Mac (Android 15) |
| HTML5 (WebAssembly) | 217 | 0 | 30 | Edge without a window, on a Windows laptop |
| Windows x64 | 217 | 0 | 30 | a real PC (Windows 10), runtime 2024.14.4.268 |
| Linux x64 | 217 | 0 | 30 | Ubuntu in a virtual machine on the Windows PC; the library is built on 22.04 |

The 32 checksums were taken on macOS and are the same on every platform above: x86_64 machine code (Visual C++ on Windows, clang on Linux), arm64
from two compilers (Apple's for macOS and iOS, the Android NDK's), and WebAssembly.

- **The C++ alone:** 128 checks and one checksum of all results over 300 rounds of random shapes, the same on macOS arm64,
  Linux x64 and in WebAssembly (node). Also with the address and undefined behaviour sanitizers.

**Never tried:** the Android libraries for x86_64 and 32-bit ARM and the Intel half of the macOS library (built, but
they ran nowhere), real phones and tablets, Firefox, Safari and Chrome, games compiled with YYC.

## Install

Copy these into your project: the extensions `GMClipper2` and `ExtensionCore`, and the scripts `GMClipper2_API`,
`GMClipper2_Tools`, `ExtensionCore_api` and `ExtensionCore_exports`. GameMaker 2024.14.

With the game, give the text of [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt).

It adds to a game:

| | |
|---|---|
| Windows | 0.27 MB |
| macOS (Intel and Apple) | 0.75 MB |
| Linux | 0.44 MB (glibc 2.34 or newer: Ubuntu 22.04 and later) |
| iOS | 0.55 MB (the framework, zipped) |
| Android, for each kind of processor | 0.84 to 1.07 MB |
| HTML5 | 0.13 MB, 0.09 MB as it is sent (gzip) |

## Limits

- Coordinates are rounded to 1/1000 pixel. A shape rotated a little every step drifts: rotate a copy of the original.
- Round corners and circles are polygons, with an error of at most 1/4 pixel unless you ask for fewer segments.
- A shape built from your own paths is cleaned for each question. Call `clipper_shape_union_self` once if you ask it often.
- Functions of the extension itself need all their arguments (the ones in `GMClipper2_Tools` have optional ones).
- No work in the background: everything happens in the call. Large unions of many thousands of points take milliseconds.
- Not included from Clipper2: its triangulation (a beta; earcut is used instead), Z values, and the `PolyTree` as a tree: you
  get polygons with their holes, and an island in a hole is a polygon of its own.

## Other extensions

YoYo Games has no Clipper extension, and we found no GameMaker extension that binds Clipper or Clipper2. We looked in December
2026 at YoYo's repositories on GitHub and with web searches, so one may exist. Nearby:

- **GMClipper** by ricmoo on GitHub is an unrelated Objective-C project with a similar name, not for GameMaker.
- On itch.io there are paid GML polygon cutters for one job each, written in GML.
- Our own **GMProcGen** overlaps: its `procgen_shape_*` functions also use Clipper2 and earcut (booleans, growing,
  shrinking, simplifying, triangles). GMClipper2 adds the rest (Minkowski, polytrees, double precision, carve and paint
  helpers, outlines, line buffers). Each keeps Clipper2 in its own namespace, so both work in one game.

## Demo

[source/GMClipper2_gml/GMClipper2.yyp](source/GMClipper2_gml/GMClipper2.yyp): meteor night, destructible ground, fog of war, growing
and outlines, a boolean playground, speed and the self-test. Every page has a "Back to menu" button.

**Meteor night** (`scr_cl_night`): click, and a meteor cuts its crater. `clipper_shape_get_polygons` finds the parts that hang on nothing; they
fall, and a union joins them to the ground where they land. The layers, the grass and the glowing edges are the shader `shd_cl_night`, part of the
demo. `GMCLIPPER2_SHOW=1` saves it as pictures, 30 for each second, in the folder `show` of the save folder.

| | |
|---|---|
| ![Fog of war](docs/pictures/fog.png) | ![Grow, shrink and outline](docs/pictures/offset.png) |
| ![Union, intersection, difference, xor](docs/pictures/boolean.png) | ![Speed](docs/pictures/speed.png) |

## Support

GMClipper2 is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

[LICENSE](LICENSE): free, also in games that you sell, with the credit line "Uses GMClipper2 by Kaguva Games". Clipper2 is
used under the Boost Software License, earcut.hpp under the ISC License: [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt).
Their authors have nothing to do with GMClipper2 and don't recommend it.
