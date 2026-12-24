# GMClipper2 guide

Every function of GMClipper2, by task. All start with `clipper_`. The ones in the script `GMClipper2_Tools` take GML arrays and
have optional arguments; the others are the extension's own and **need every argument** (GameMaker doesn't complain when one
is missing: it passes something that is not a number, and the call fails with `ClipperError.InvalidArgument`).

- [Shapes and paths](#shapes-and-paths)
- [Making shapes](#making-shapes)
- [Combining](#combining)
- [Growing, shrinking and outlines](#growing-shrinking-and-outlines)
- [Changing](#changing)
- [Asking](#asking)
- [Getting the paths out](#getting-the-paths-out)
- [Drawing](#drawing)
- [Saving](#saving)
- [Double precision without shapes](#double-precision-without-shapes)
- [Errors](#errors)
- [Speed](#speed)
- [Recipes](#recipes)

## Shapes and paths

A **shape** is a number (a handle) that holds paths. Make it with `clipper_shape_create` or one of the `clipper_shape_from_*`
functions, and destroy it with `clipper_shape_destroy` when it is no longer needed. Every function that returns a *new* shape
(`clipper_union`, `clipper_shape_copy`, `clipper_shape_stroke` ...) gives you one more to destroy.

A **path** is a flat array of points: `[x0, y0, x1, y1, x2, y2, ...]`, in room or GUI pixels. Closed paths (outlines of areas)
need at least 3 points and no repeated first point. Open paths (lines) need 2.

**Coordinates are whole numbers of 1/1000 pixel** inside the extension. That makes every result exact and the same on every
platform: a shape saved on Windows loads on a phone as the same bytes. `clipper_set_scale(steps_per_pixel)` changes it (1 to
1,000,000), but only while no shape exists. Coordinates must stay within ±4e15 / scale pixels: ±4 billion pixels by default.

**Which way a path goes** matters for holes. GMClipper2 follows Clipper2: a path whose area is positive is an outer path. On
GameMaker's screen (y down) that is **clockwise**. Results always have clockwise outer paths and counter-clockwise holes.
Rectangles, circles, ellipses and polygons are added clockwise too.

**The fill rule** (`ClipperFill`) says which parts of crossing or nested paths are inside. It matters only for paths you add
yourself; every result of the extension is *simple* (no crossings, no overlaps), so for those it makes no difference.

| ClipperFill | Inside is where ... | Use it for |
|---|---|---|
| `NonZero` (the default) | the paths around the point don't cancel out | adding areas: overlapping circles join |
| `EvenOdd` | an odd number of paths is around the point | a path inside another is a hole, whatever its direction |
| `Positive` | more clockwise than counter-clockwise paths | |
| `Negative` | the other way round | |

```gml
clipper_shape_set_fill(shape, ClipperFill.EvenOdd);
clipper_shape_get_fill(shape);
```

## Making shapes

| Function | |
|---|---|
| `clipper_shape_create()` | An empty shape. Returns it, or a negative ClipperError |
| `clipper_shape_from_path(points, [open])` | A shape with one path |
| `clipper_shape_from_paths(paths, [open], [fill])` | A shape with several paths (an array of flat arrays) |
| `clipper_shape_from_rect(x1, y1, x2, y2)` | A rectangle |
| `clipper_shape_from_circle(x, y, radius, [segments])` | A circle |
| `clipper_shape_copy(shape)` | A second shape with the same paths |
| `clipper_shape_add_path(shape, points, [open])` | Adds a path |
| `clipper_shape_add_paths(shape, paths, [open])` | Adds several |
| `clipper_shape_add_buffer(shape, buffer, [offset], [count], [number], [open])` | Adds a path of x, y pairs straight from a buffer. `number`: ClipperNumber.F32 (default), F64 or S32. `count` < 0: to the end of the buffer |
| `clipper_shape_add_rect(shape, x1, y1, x2, y2)` | |
| `clipper_shape_add_circle(shape, x, y, radius, segments)` | `segments` 0: as many as needed for an error of at most 1/4 pixel (45 for a radius of 100) |
| `clipper_shape_add_ellipse(shape, x, y, radius_x, radius_y, segments)` | |
| `clipper_shape_add_polygon(shape, x, y, radius, sides, angle)` | A regular polygon, 3 to 1000 sides, its first corner at `angle` degrees |
| `clipper_shape_add_shape(shape, from)` | Adds the paths of another shape as they are. To join them, `clipper_shape_union_self` afterwards, or use `clipper_shape_apply` |
| `clipper_shape_clear(shape)` | Removes all paths |
| `clipper_shape_destroy(shape)`, `clipper_shape_exists(shape)` | |
| `clipper_shape_count()` | How many shapes exist: to find the ones never destroyed |
| `clipper_shutdown()` | Destroys all shapes. Also runs by itself when the game ends |

A path with too few points adds nothing and is no error.

## Combining

| Function | |
|---|---|
| `clipper_union(a, b)`, `clipper_intersection(a, b)`, `clipper_difference(a, b)`, `clipper_xor(a, b)` | New shapes |
| `clipper_shape_boolean(a, b, op)` | The same with a `ClipperOp`: `Intersection`, `Union`, `Difference`, `Xor` |
| `clipper_shape_apply(a, b, op)` | Into `a`, without a new shape |
| `clipper_merge(shapes)` | One new shape: the union of an array of shapes |
| `clipper_shape_union_self(shape)` | Makes the shape simple, by its fill rule: overlaps joined, crossings resolved |
| `clipper_shape_intersects(a, b)` | True when the areas overlap. Touching is not overlapping |
| `clipper_shape_carve_circle(shape, x, y, radius, [segments])` | Cuts a round hole: destructible ground |
| `clipper_shape_carve_path(shape, points)` | Cuts the area of a path |
| `clipper_shape_paint_circle(shape, x, y, radius, [segments])` | Adds a round area: fog uncovered, ground built |
| `clipper_shape_paint_path(shape, points)` | Adds the area of a path |

Each shape is read by its own fill rule before it is combined. **Open paths** (lines) of `a` are cut too: the intersection of a
line and a shape is the part of the line inside it, the difference the parts outside. Open paths of `b` are ignored.

## Growing, shrinking and outlines

| Function | |
|---|---|
| `clipper_shape_grow(shape, pixels, [join], [end], [miter_limit], [arc_tolerance])` | Grows (> 0) or shrinks (< 0), into the shape. Lines become areas 2 × pixels wide |
| `clipper_shape_outline(shape, width, [join], [end], [miter_limit], [arc_tolerance])` | A new shape: a band `width` wide centred on every path. Closed paths become rings |
| `clipper_shape_offset(shape, delta, join, end, miter_limit, arc_tolerance)` | `clipper_shape_grow` with every argument |
| `clipper_shape_stroke(shape, width, join, end, miter_limit, arc_tolerance)` | `clipper_shape_outline` with every argument |
| `clipper_shape_minkowski(pattern, path, difference)` | A new shape: the first path of `pattern` swept along every path of `path`, or taken away |

- **`ClipperJoin`** for corners: `Square`, `Bevel`, `Round` (default), `Miter`. `miter_limit` (2 by default, 1 or more) is how far a
  miter corner may reach, in times the distance; sharper ones are cut square.
- **`ClipperEnd`** for the ends of lines: `Butt`, `Square`, `Round` (default), `Joined` (the line is closed into a ring).
  `ClipperEnd.Polygon` is for closed paths and is what they always use.
- **`arc_tolerance`**: the largest error of round parts, in pixels. 0: automatic (1/4 pixel).
- Shrinking a shape more than its half width removes it. Growing a shape with a hole narrower than twice the distance closes it.

The **Minkowski sum** here is filled: the area every point of `pattern` covers as its first point moves over all of `path`
(Clipper2 by itself gives only the band its outline sweeps). A sum of a 10 × 10 square and a 100 × 100 square is a 110 × 110
square. For a line, the sum is the area a brush leaves. The difference is what is left when the pattern is taken away along the
path: the room an object of that outline has.

## Changing

| Function | |
|---|---|
| `clipper_shape_simplify(shape, epsilon)` | Removes points that move the outline less than `epsilon` pixels. For fog and terrain that grew many points |
| `clipper_shape_remove_small(shape, min_area)` | Removes closed paths smaller than `min_area` square pixels, with the holes in them: crumbs after carving. Returns how many went |
| `clipper_shape_rect_clip(shape, x1, y1, x2, y2)` | Keeps only what is inside the rectangle. Much faster than an intersection |
| `clipper_shape_translate(shape, dx, dy)` | |
| `clipper_shape_scale(shape, scale_x, scale_y, x, y)` | Around the point (x, y). A negative scale mirrors |
| `clipper_shape_rotate(shape, angle, x, y)` | Degrees counter-clockwise on the screen, as `image_angle`, around (x, y) |

Rotating or scaling rounds every point to the next 1/1000 pixel again. Do it from the original shape each time (copy, then
rotate) instead of turning one shape a little every step.

## Asking

| Function | |
|---|---|
| `clipper_shape_area(shape)` | Square pixels |
| `clipper_shape_contains_point(shape, x, y)` | By the shape's fill rule. A point on an edge is inside |
| `clipper_shape_get_bounds(shape)` | `[left, top, right, bottom]`, lines included. `[0, 0, 0, 0]` when empty |
| `clipper_shape_path_count(shape)`, `clipper_shape_point_count(shape)` | Closed paths; points of all paths |
| `clipper_shape_path_area(shape, index)` | Of one closed path: positive for an outer path, negative for a hole |
| `clipper_shape_get_info(shape)` | A struct `{ paths, open_paths, points, polygons, holes, area, fill, bounds }`, or `undefined` |

## Getting the paths out

| Function | |
|---|---|
| `clipper_shape_get_paths(shape, [what])` | An array of flat arrays. `what`: `ClipperPaths.Closed` (default), `Open`, or `Polygons` (outer paths and holes in order) |
| `clipper_shape_get_path(shape, index)` | One closed path. `[]` when there is none |
| `clipper_shape_get_polygons(shape)` | An array of `{ outer, holes }` structs. An island inside a hole is a polygon of its own |
| `clipper_shape_to_buffer(shape, [what], [number])` | The same as a new buffer: `u32` count of paths, then each `u32` count of points and the x, y pairs. Polygons: `u32` count, then each `u32` count of holes, the outer path, the holes |
| `clipper_shape_get_triangles(shape)` | Triangles that cover the area exactly: `[ax, ay, bx, by, cx, cy, ...]`, clockwise on the screen |
| `clipper_shape_triangles_to_buffer(shape, [number])` | As a buffer of x, y pairs, 3 corners a triangle |

Triangles come from [earcut](https://github.com/mapbox/earcut.hpp). A polygon of `n` points with `h` holes gives `n + 2h - 2`
triangles. They are made fresh each call: keep the result.

## Drawing

| Function | |
|---|---|
| `clipper_shape_to_vertex_buffer(shape, [colour], [alpha], [texture_size], [freeze])` | A vertex buffer of the area, for `vertex_submit(vb, pr_trianglelist, texture)`. Texture coordinates follow the room: one repeat every `texture_size` pixels (64 by default) |
| `clipper_shape_to_vertex_buffer_ext(shape, colour, alpha, u_scale, v_scale, u_offset, v_offset, [freeze])` | With your own mapping: `u = x * u_scale + u_offset` |
| `clipper_shape_to_line_buffer(shape, [colour], [alpha], [freeze])` | Every edge, for `pr_linelist` |
| `clipper_vertex_format()` | Their vertex format: position 3D, colour, texture coordinate (GameMaker's own shader takes it). Made once; don't delete it |
| `clipper_shape_draw(shape, [colour], [alpha])`, `clipper_shape_draw_outline(...)` | Draws now, making the triangles each time: for small shapes and tests |
| `clipper_failed(value)` | True when a function that makes something gave a ClipperError |

The vertex buffer functions return **-1 for an empty shape**: check with `clipper_failed(vb)` before `vertex_submit` and
`vertex_delete_buffer`. Delete each vertex buffer yourself. Make it again only when the shape changed, not every frame.

For a texture that repeats, it must be on its own texture page ("Separate texture page" in the sprite) and
`gpu_set_texrepeat(true)`.

## Saving

| Function | |
|---|---|
| `clipper_shape_save_buffer(shape)` | A new buffer with the shape's exact bytes and a check sum. Delete it when done |
| `clipper_shape_load_buffer(buffer, [offset], [size])` | A new shape. A damaged or cut buffer gives `ClipperError.InvalidData`, a too short one `BufferTooSmall` |
| `clipper_shape_save_file(shape, filename)`, `clipper_shape_load_file(filename)` | |

The bytes are the same on every platform. A file saved with another scale is converted when it is loaded.

## Double precision without shapes

| Function | |
|---|---|
| `clipper_boolean_paths(subject, clip, op, [fill], [precision])` | Arrays of flat paths in, an array of flat paths out (`[]` on an error) |
| `clipper_offset_paths(paths, delta, [join], [end], [miter_limit], [arc_tolerance], [precision])` | |

These use Clipper2's `ClipperD`: `precision` (0 to 8, 2 by default) is the decimal places kept. For one-off sums with small
numbers, such as map units of 0.001. For anything you keep, shapes are faster and exact.

## Errors

Functions that do something return a `ClipperError`; functions that make something return the new thing or a negative
ClipperError. `clipper_last_error()` says what went wrong in words, `clipper_last_error_code()` gives the number.

| ClipperError | |
|---|---|
| `Ok` (0) | |
| `InvalidHandle` (-1) | No such shape |
| `InvalidArgument` (-2) | An argument out of range, or not a number |
| `OutOfMemory` (-3) | |
| `BufferTooSmall` (-4) | The buffer ends before the data does |
| `InvalidData` (-5) | Bytes that are not a saved shape, or are damaged |
| `NotPossible` (-6) | A coordinate too large for the scale, too many points (67 million), or the scale changed while shapes exist |

Nothing is shown with `show_error`: check the result where it matters.

## Speed

- **Make vertex buffers only when a shape changed**, not every frame. Triangulating is the slow part of drawing.
- **Ask a clean shape.** A shape made from your own paths is cleaned (made simple) for every question: area, point test,
  triangles. Results of the extension are always clean. For a shape you built from paths and then ask many times, call
  `clipper_shape_union_self` once.
- **Destructible ground:** carving one crater into ground of 1000 points takes about 0.2 ms on a Mac mini. Simplify the ground
  now and then (`clipper_shape_simplify(ground, 0.5)`) so the points don't add up.
- **`clipper_shape_rect_clip`** is much faster than an intersection with a rectangle: for cutting shapes into tiles or chunks.
- **Many small changes:** collect them in one shape (`clipper_shape_add_shape`), then one `clipper_shape_apply`.

The demo's page "Speed" measures it on your device. `GMCLIPPER2_SPEED=1` runs only that page, with more rounds.

## Recipes

### Destructible ground

```gml
// Create
ground = clipper_shape_from_path(hills);          // your outline
vb = clipper_shape_to_vertex_buffer(ground, c_white, 1, 64);

// on an explosion
clipper_shape_carve_circle(ground, x, y, 40);
clipper_shape_remove_small(ground, 20);          // crumbs
vertex_delete_buffer(vb);                        // (check clipper_failed(vb) first)
vb = clipper_shape_to_vertex_buffer(ground, c_white, 1, 64);

// Draw
gpu_set_texrepeat(true);
if (!clipper_failed(vb)) vertex_submit(vb, pr_trianglelist, sprite_get_texture(spr_dirt, 0));

// collisions
if (clipper_shape_contains_point(ground, x, y + 1)) on_ground = true;
```

### Fog of war

```gml
seen = clipper_shape_create();
// when a unit moves
clipper_shape_paint_circle(seen, unit.x, unit.y, 120);
// to draw: the fog is the room minus what was seen
var _room = clipper_shape_from_rect(0, 0, room_width, room_height);
var _fog = clipper_difference(_room, seen);
vb_fog = clipper_shape_to_vertex_buffer(_fog, c_black, 0.8);
clipper_shape_destroy(_room);
clipper_shape_destroy(_fog);
```

### A road from a line

```gml
var _line = clipper_shape_from_path([0, 0, 200, 50, 400, 0], true);
var _road = clipper_shape_outline(_line, 40, ClipperJoin.Round, ClipperEnd.Butt);
```

### A glow around a shape

```gml
var _glow = clipper_shape_copy(shape);
clipper_shape_grow(_glow, 8, ClipperJoin.Round);
clipper_shape_apply(_glow, shape, ClipperOp.Difference);   // only the ring outside
```

### Where can a round unit go?

```gml
// walls grown by the unit's radius: its centre may go anywhere outside them
var _blocked = clipper_shape_copy(walls);
clipper_shape_grow(_blocked, unit_radius);
var _free = !clipper_shape_contains_point(_blocked, target_x, target_y);
```
