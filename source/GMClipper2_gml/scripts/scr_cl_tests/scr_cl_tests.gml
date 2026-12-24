// The self-test: every function, known areas, wrong input, damaged saved shapes, and checksums of results that must be the same on
// every platform. cl_tests_step does one part in each frame. The speed page compares with plain GML where there is a GML way.

#macro CL_CHECKS 217 // all checks of the self-test: a run that leaves something out is no pass

function cl_tests_start()
{
    global.cl_state = {
        lines: [], passed: 0, failed: 0, bad: 0, done: false, part: "", index: -1, began: current_time, sums: [],
        parts: [
            ["Basics", cl_basics], ["Building", cl_building], ["Combining", cl_combining], ["Growing", cl_growing], ["Changing", cl_changing],
            ["Asking", cl_asking], ["Paths out", cl_paths_out], ["Drawing", cl_drawing], ["Saving", cl_saving], ["Double precision", cl_double],
            ["Wrong input", cl_wrong], ["Random shapes", cl_random], ["Checksums", cl_checksums], ["Nothing left over", cl_left]]
    };
}
function cl_tests_step()
{
    var _t = global.cl_state;
    if (_t.done) return;
    if (_t.index >= 0) cl_log($"{_t.part}: {_t.failed == _t.bad ? "ok" : "FAILED"}");
    _t.index++;
    if (_t.index >= array_length(_t.parts))
    {
        _t.done = true;
        cl_log($"{_t.passed} checks passed, {_t.failed} failed, {(current_time - _t.began) / 1000} seconds");
        return;
    }
    _t.part = _t.parts[_t.index][0];
    _t.bad = _t.failed;
    _t.parts[_t.index][1]();
}
function cl_log(_line)
{
    array_push(global.cl_state.lines, _line);
    show_debug_message("GCL: " + _line);
}
function cl_ok(_good, _what)
{
    if (_good)
    {
        global.cl_state.passed++;
        return true;
    }
    global.cl_state.failed++;
    if (global.cl_state.failed - global.cl_state.bad <= 20) cl_log($"  FAILED {global.cl_state.part}: {_what}   [{clipper_last_error()}]");
    return false;
}
function cl_same(_value, _expected, _what) { return cl_ok(is_array(_expected) ? is_array(_value) && array_equals(_value, _expected) : _value == _expected, $"{_what}: \"{_value}\", expected \"{_expected}\""); }
function cl_near(_value, _expected, _what, _far = 0.000001) { return cl_ok(is_numeric(_value) && abs(_value - _expected) <= _far, $"{_what}: {string_format(_value, 1, 7)}, expected {string_format(_expected, 1, 7)}"); }
/// _value is this ClipperError, and the extension says so in words too
function cl_error(_value, _expected, _what)
{
    var _code = clipper_last_error_code();
    return cl_ok(is_numeric(_value) && _value == _expected && _code == _expected && clipper_last_error() != "", $"{_what}: {_value}, code {_code}, expected {_expected}");
}
/// A checksum of the shape's exact saved bytes: the same on every platform
function cl_sum(_name, _shape)
{
    var _b = clipper_shape_save_buffer(_shape);
    if (clipper_failed(_b)) { cl_ok(false, $"no bytes for {_name}"); return; }
    array_push(global.cl_state.sums, [_name, buffer_md5(_b, 0, buffer_get_size(_b))]);
    buffer_delete(_b);
}
function cl_sum_buffer(_name, _b)
{
    if (clipper_failed(_b)) { cl_ok(false, $"no bytes for {_name}"); return; }
    array_push(global.cl_state.sums, [_name, buffer_md5(_b, 0, buffer_get_size(_b))]);
    buffer_delete(_b);
}

// ------------------------------------------------------------------------------------------------------------- parts

function cl_basics()
{
    cl_same(clipper_get_version(), "GMClipper2 1.0.0", "version");
    cl_same(clipper_library_version(), "2.0.1", "Clipper2's version");
    cl_ok(clipper_is_ready(), "ready");
    cl_same(clipper_get_scale(), 1000, "default scale");
    cl_same(clipper_shape_count(), 0, "no shapes at the start");
    cl_same(clipper_set_scale(100), ClipperError.Ok, "scale while no shape exists");
    cl_same(clipper_get_scale(), 100, "scale changed");
    cl_same(clipper_set_scale(1000), ClipperError.Ok, "scale back");
    var _s = clipper_shape_create();
    cl_ok(_s > 0 && clipper_shape_exists(_s), "create");
    cl_error(clipper_set_scale(10), ClipperError.NotPossible, "scale while a shape exists");
    cl_same(clipper_shape_get_fill(_s), ClipperFill.NonZero, "default fill");
    cl_same(clipper_shape_area(_s), 0, "empty area");
    cl_same(clipper_shape_get_bounds(_s), [0, 0, 0, 0], "empty bounds");
    var _c = clipper_shape_copy(_s);
    cl_ok(_c > 0 && _c != _s, "copy");
    cl_same(clipper_shape_count(), 2, "two shapes");
    cl_same(clipper_shape_destroy(_c), ClipperError.Ok, "destroy");
    cl_ok(!clipper_shape_exists(_c), "destroyed");
    cl_error(clipper_shape_destroy(_c), ClipperError.InvalidHandle, "destroyed twice");
    cl_same(clipper_last_error_code(), ClipperError.InvalidHandle, "last error code");
    clipper_shape_destroy(_s);
    cl_same(clipper_last_error(), "", "no error after a call that worked");
}

function cl_building()
{
    var _s = clipper_shape_create();
    cl_same(clipper_shape_add_rect(_s, 0, 0, 100, 50), ClipperError.Ok, "rect");
    cl_near(clipper_shape_area(_s), 5000, "rect area");
    cl_ok(clipper_shape_path_area(_s, 0) > 0, "rect goes the way of outer paths");
    cl_same(clipper_shape_path_count(_s), 1, "one path");
    cl_same(clipper_shape_point_count(_s), 4, "four points");
    clipper_shape_clear(_s);
    cl_same(clipper_shape_path_count(_s), 0, "cleared");
    clipper_shape_add_circle(_s, 0, 0, 100, 0);
    cl_same(clipper_shape_point_count(_s), 45, "automatic segments of a circle of 100 pixels");
    cl_near(clipper_shape_area(_s), 22.5 * 10000 * 0.13917310096, "circle area", 0.05); // whole thousandths of a pixel
    cl_sum("circle", _s);
    clipper_shape_clear(_s);
    clipper_shape_add_circle(_s, 0, 0, 10, 12);
    cl_same(clipper_shape_point_count(_s), 12, "12 segments");
    cl_near(clipper_shape_area(_s), 300, "12-gon area", 0.02);
    clipper_shape_clear(_s);
    clipper_shape_add_ellipse(_s, 50, 50, 40, 20, 64);
    cl_near(clipper_shape_area(_s), pi * 800, "ellipse area", 6);
    cl_sum("ellipse", _s);
    clipper_shape_clear(_s);
    clipper_shape_add_polygon(_s, 0, 0, 10, 4, 45);
    cl_near(clipper_shape_area(_s), 200, "square from a polygon", 0.01);
    var _b = clipper_shape_get_bounds(_s);
    cl_near(_b[2], 7.071, "first corner at 45 degrees", 0.0011);
    clipper_shape_clear(_s);
    clipper_shape_add_polygon(_s, 0, 0, 10, 6, 0);
    cl_near(clipper_shape_area(_s), 259.8076, "hexagon", 0.01);
    cl_sum("hexagon", _s);
    // from arrays and buffers
    var _p = clipper_shape_from_path([0, 0, 10, 0, 10, 10, 0, 10]);
    cl_near(clipper_shape_area(_p), 100, "from a path");
    cl_ok(clipper_shape_path_area(_p, 0) > 0, "a path given like a rectangle is positive");
    var _back = clipper_shape_from_path([0, 0, 0, 10, 10, 10, 10, 0]);
    cl_ok(clipper_shape_path_area(_back, 0) < 0, "a path given the other way round is negative");
    clipper_shape_destroy(_back);
    var _two = clipper_shape_from_paths([[0, 0, 10, 0, 10, 10, 0, 10], [2, 2, 8, 2, 8, 8, 2, 8]], false, ClipperFill.EvenOdd);
    cl_near(clipper_shape_area(_two), 64, "even-odd: the inner path is a hole");
    clipper_shape_set_fill(_two, ClipperFill.NonZero);
    cl_near(clipper_shape_area(_two), 100, "non-zero: filled");
    var _buf = buffer_create(64, buffer_fixed, 1);
    buffer_write(_buf, buffer_f32, 0); buffer_write(_buf, buffer_f32, 0);
    buffer_write(_buf, buffer_f32, 0); buffer_write(_buf, buffer_f32, 20);
    buffer_write(_buf, buffer_f32, 20); buffer_write(_buf, buffer_f32, 20);
    var _q = clipper_shape_create();
    cl_same(clipper_shape_add_buffer(_q, _buf, 0, 3), ClipperError.Ok, "from a buffer of f32");
    cl_near(clipper_shape_area(_q), 200, "triangle from a buffer");
    buffer_seek(_buf, buffer_seek_start, 0);
    repeat (6) buffer_write(_buf, buffer_s32, 30);
    buffer_poke(_buf, 0, buffer_s32, 0);
    buffer_poke(_buf, 12, buffer_s32, 0);
    clipper_shape_clear(_q);
    cl_same(clipper_shape_add_buffer(_q, _buf, 0, 3, ClipperNumber.S32), ClipperError.Ok, "from s32");
    cl_near(abs(clipper_shape_area(_q)), 450, "s32 triangle");
    cl_error(clipper_shape_add_buffer(_q, _buf, 0, 9, ClipperNumber.F64), ClipperError.BufferTooSmall, "more points than the buffer has");
    buffer_delete(_buf);
    // add_shape and union_self
    var _m = clipper_shape_from_circle(0, 0, 50);
    var _n = clipper_shape_from_circle(60, 0, 50);
    cl_same(clipper_shape_add_shape(_m, _n), ClipperError.Ok, "add a shape");
    cl_same(clipper_shape_path_count(_m), 2, "two paths before the union");
    cl_same(clipper_shape_union_self(_m), ClipperError.Ok, "union self");
    cl_same(clipper_shape_path_count(_m), 1, "one path after the union");
    cl_sum("two circles joined", _m);
    var _ms = clipper_merge([_n, _p, _two]);
    cl_ok(clipper_shape_area(_ms) > clipper_shape_area(_n), "merge");
    cl_sum("merge", _ms);
    cl_same(clipper_shape_add_shape(_n, _n), ClipperError.Ok, "a shape added to itself");
    array_foreach([_s, _p, _two, _q, _m, _n, _ms], function(_e) { clipper_shape_destroy(_e); });
}

function cl_combining()
{
    var _a = clipper_shape_from_rect(0, 0, 100, 100), _b = clipper_shape_from_rect(50, 50, 150, 150);
    var _expect = [0, 2500, 17500, 7500, 15000];
    for (var _op = 1; _op <= 4; _op++)
    {
        var _r = clipper_shape_boolean(_a, _b, _op);
        cl_near(clipper_shape_area(_r), _expect[_op], $"operation {_op}");
        cl_sum($"rects op {_op}", _r);
        clipper_shape_destroy(_r);
    }
    var _u = clipper_union(_a, _b), _i = clipper_intersection(_a, _b), _d = clipper_difference(_a, _b), _x = clipper_xor(_a, _b);
    cl_near(clipper_shape_area(_u) + clipper_shape_area(_i) + clipper_shape_area(_d) + clipper_shape_area(_x), 42500, "the four helpers");
    cl_ok(clipper_shape_intersects(_a, _b), "intersects");
    var _far = clipper_shape_from_rect(100, 0, 200, 100);
    cl_ok(!clipper_shape_intersects(_a, _far), "touching is not overlapping");
    // carving into a shape
    var _g = clipper_shape_from_rect(0, 0, 400, 200);
    cl_same(clipper_shape_carve_circle(_g, 200, 100, 50, 64), ClipperError.Ok, "carve");
    var _info = clipper_shape_get_info(_g);
    cl_same(_info.polygons, 1, "one polygon");
    cl_same(_info.holes, 1, "with one hole");
    cl_ok(!clipper_shape_contains_point(_g, 200, 100) && clipper_shape_contains_point(_g, 5, 5), "the hole is outside");
    cl_sum("carved", _g);
    clipper_shape_paint_circle(_g, 200, 100, 30, 32);
    var _gi = clipper_shape_get_info(_g);
    cl_same(_gi.polygons, 2, "an island painted in the hole");
    cl_sum("painted", _g);
    clipper_shape_carve_path(_g, [0, 0, 400, 0, 400, 50, 0, 50]);
    var _gb = clipper_shape_get_bounds(_g);
    cl_near(_gb[1], 50, "carved along a path");
    clipper_shape_paint_path(_g, [0, 0, 10, 0, 10, 10]);
    cl_sum("carved and painted paths", _g);
    // apply
    var _h = clipper_shape_from_rect(0, 0, 10, 10), _k = clipper_shape_from_rect(5, 0, 15, 10);
    cl_same(clipper_shape_apply(_h, _k, ClipperOp.Union), ClipperError.Ok, "apply");
    cl_near(clipper_shape_area(_h), 150, "applied union");
    // a line through a shape
    var _l = clipper_shape_from_path([-50, 100, 250, 100], true);
    var _cut = clipper_intersection(_l, _b);
    var _open = clipper_shape_get_paths(_cut, ClipperPaths.Open);
    cl_same(array_length(_open), 1, "an open path clipped");
    cl_same(array_length(_open) > 0 ? array_length(_open[0]) : 0, 4, "two points left");
    array_foreach([_a, _b, _u, _i, _d, _x, _far, _g, _h, _k, _l, _cut], function(_e) { clipper_shape_destroy(_e); });
}

function cl_growing()
{
    var _s = clipper_shape_from_rect(0, 0, 100, 100);
    var _areas = [104 * 104 - 4 * 8, 14000 + 4 * 50, 0, 14400];
    for (var _j = 0; _j < 4; _j++)
    {
        var _g = clipper_shape_copy(_s);
        cl_same(clipper_shape_offset(_g, 10, _j, ClipperEnd.Polygon, 2, 0.25), ClipperError.Ok, $"offset join {_j}");
        if (_j == ClipperJoin.Round) cl_near(clipper_shape_area(_g), 14000 + pi * 100, "round", 15); // arcs are drawn inside the circle
        else if (_j != ClipperJoin.Square) cl_near(clipper_shape_area(_g), _areas[_j], $"join {_j}", 0.001);
        cl_sum($"grown join {_j}", _g);
        clipper_shape_destroy(_g);
    }
    var _k = clipper_shape_copy(_s);
    clipper_shape_grow(_k, -10, ClipperJoin.Miter);
    cl_near(clipper_shape_area(_k), 6400, "shrink");
    clipper_shape_grow(_k, -60);
    cl_same(clipper_shape_path_count(_k), 0, "shrunk to nothing");
    var _ring = clipper_shape_outline(_s, 4, ClipperJoin.Miter);
    cl_near(clipper_shape_area(_ring), 104 * 104 - 96 * 96, "outline of a square");
    cl_same(clipper_shape_get_info(_ring).holes, 1, "the outline is a ring");
    cl_sum("outline", _ring);
    var _line = clipper_shape_from_path([0, 0, 100, 0], true);
    var _ends = [0, 0, 1000, 1100, 1000 + pi * 25];
    for (var _e = ClipperEnd.Butt; _e <= ClipperEnd.Round; _e++)
    {
        var _w = clipper_shape_stroke(_line, 10, ClipperJoin.Round, _e, 2, 0.1);
        cl_near(clipper_shape_area(_w), _ends[_e], $"line end {_e}", _e == ClipperEnd.Round ? 3 : 0.001);
        cl_sum($"line end {_e}", _w);
        clipper_shape_destroy(_w);
    }
    var _road = clipper_shape_copy(_line);
    clipper_shape_grow(_road, 5, ClipperJoin.Round, ClipperEnd.Butt);
    cl_near(clipper_shape_area(_road), 1000, "a line grown becomes an area");
    cl_same(clipper_shape_get_info(_road).open_paths, 0, "no open path left");
    // Minkowski
    var _dot = clipper_shape_from_rect(-5, -5, 5, 5), _sum = clipper_shape_minkowski(_dot, _s, false);
    cl_near(clipper_shape_area(_sum), 110 * 110, "Minkowski sum");
    var _along = clipper_shape_minkowski(_dot, _line, false);
    cl_near(clipper_shape_area(_along), 110 * 10, "Minkowski along a line");
    var _diff = clipper_shape_minkowski(_dot, _s, true);
    cl_ok(_diff > 0 && clipper_shape_area(_diff) > 0, "Minkowski difference");
    cl_sum("Minkowski", _sum);
    var _empty = clipper_shape_create();
    cl_error(clipper_shape_minkowski(_empty, _s, false), ClipperError.InvalidArgument, "Minkowski without a pattern");
    array_foreach([_s, _k, _ring, _line, _road, _dot, _sum, _along, _diff, _empty], function(_e) { clipper_shape_destroy(_e); });
}

function cl_changing()
{
    var _c = clipper_shape_from_circle(0, 0, 100, 0);
    clipper_shape_simplify(_c, 2);
    cl_ok(clipper_shape_point_count(_c) < 45, "simplify removes points");
    cl_near(clipper_shape_area(_c), 31313.98, "simplified area stays close", 1500);
    cl_sum("simplified", _c);
    var _crumbs = clipper_shape_from_rect(0, 0, 100, 100);
    clipper_shape_add_rect(_crumbs, 200, 0, 201, 1);
    clipper_shape_add_rect(_crumbs, 300, 0, 302, 2);
    cl_same(clipper_shape_remove_small(_crumbs, 10), 2, "two crumbs removed");
    cl_near(clipper_shape_area(_crumbs), 10000, "the big one stays");
    var _q = clipper_shape_from_circle(0, 0, 100, 0);
    clipper_shape_rect_clip(_q, 0, 0, 200, 200);
    cl_near(clipper_shape_area(_q), 31313.976 / 4, "rectangle clip: a quarter", 30);
    cl_sum("rect clip", _q);
    var _t = clipper_shape_from_rect(0, 0, 10, 10);
    clipper_shape_translate(_t, 5, 7);
    cl_same(clipper_shape_get_bounds(_t), [5, 7, 15, 17], "translate");
    clipper_shape_scale(_t, 2, 3, 5, 7);
    cl_same(clipper_shape_get_bounds(_t), [5, 7, 25, 37], "scale around a point");
    var _r = clipper_shape_from_rect(0, 0, 10, 10);
    clipper_shape_rotate(_r, 90, 0, 0);
    var _rb = clipper_shape_get_bounds(_r);
    cl_ok(abs(_rb[0]) < 0.002 && abs(_rb[1] + 10) < 0.002 && abs(_rb[2] - 10) < 0.002 && abs(_rb[3]) < 0.002, $"rotate 90 degrees counter-clockwise on the screen: {_rb}");
    clipper_shape_rotate(_r, 33, 4, 4);
    cl_near(clipper_shape_area(_r), 100, "rotation keeps the area", 0.05);
    cl_sum("rotated", _r);
    var _m = clipper_shape_from_rect(0, 0, 10, 10);
    clipper_shape_scale(_m, -1, 1, 0, 0);
    cl_near(clipper_shape_area(_m), 100, "mirrored area");
    cl_error(clipper_shape_translate(_m, power(10, 20), 0), ClipperError.NotPossible, "translated too far");
    array_foreach([_c, _crumbs, _q, _t, _r, _m], function(_e) { clipper_shape_destroy(_e); });
}

function cl_asking()
{
    var _s = clipper_shape_from_rect(0, 0, 100, 100);
    clipper_shape_carve_circle(_s, 50, 50, 20, 16);
    clipper_shape_add_path(_s, [0, 200, 50, 250], true);
    var _i = clipper_shape_get_info(_s);
    cl_ok(is_struct(_i), "info");
    cl_same(_i.paths, 2, "info: paths");
    cl_same(_i.open_paths, 1, "info: open paths");
    cl_same(_i.points, 4 + 16 + 2, "info: points");
    cl_same(_i.polygons, 1, "info: polygons");
    cl_same(_i.holes, 1, "info: holes");
    cl_near(_i.area, clipper_shape_area(_s), "info: area");
    cl_same(_i.fill, ClipperFill.NonZero, "info: fill");
    cl_same(_i.bounds, [0, 0, 100, 250], "info: bounds include lines");
    cl_ok(clipper_shape_contains_point(_s, 0, 0), "a corner counts as inside");
    cl_ok(clipper_shape_contains_point(_s, 100, 50), "an edge counts as inside");
    cl_ok(!clipper_shape_contains_point(_s, 101, 50), "outside");
    cl_ok(!clipper_shape_contains_point(_s, 50, 50), "in the hole");
    cl_ok(clipper_shape_path_area(_s, 1) < 0 || clipper_shape_path_area(_s, 0) < 0, "a hole is negative");
    cl_same(clipper_shape_path_area(_s, 5), 0, "no such path: no area");
    cl_same(clipper_last_error_code(), ClipperError.InvalidArgument, "no such path: error");
    cl_same(clipper_shape_get_info(-5), undefined, "info of no shape");
    // fill rules for points
    var _two = clipper_shape_from_paths([[0, 0, 10, 0, 10, 10, 0, 10], [2, 2, 8, 2, 8, 8, 2, 8]]);
    clipper_shape_set_fill(_two, ClipperFill.EvenOdd);
    cl_ok(!clipper_shape_contains_point(_two, 5, 5), "even-odd: hole");
    clipper_shape_set_fill(_two, ClipperFill.NonZero);
    cl_ok(clipper_shape_contains_point(_two, 5, 5), "non-zero: inside");
    clipper_shape_destroy(_s);
    clipper_shape_destroy(_two);
}

function cl_paths_out()
{
    var _s = clipper_shape_from_rect(0, 0, 100, 100);
    clipper_shape_carve_circle(_s, 50, 50, 20, 8);
    var _p = clipper_shape_get_paths(_s);
    cl_same(array_length(_p), 2, "two paths");
    cl_same(array_length(_p[0]) + array_length(_p[1]), 24, "4 + 8 points");
    var _g = clipper_shape_get_polygons(_s);
    cl_same(array_length(_g), 1, "one polygon");
    cl_same(array_length(_g[0].outer), 8, "outer path");
    cl_same(array_length(_g[0].holes), 1, "one hole");
    cl_same(array_length(_g[0].holes[0]), 16, "hole path");
    cl_same(array_length(clipper_shape_get_path(_s, 0)), array_length(_p[0]), "one path");
    cl_same(clipper_shape_get_path(_s, 9), [], "no such path: empty");
    var _b = clipper_shape_to_buffer(_s, ClipperPaths.Closed, ClipperNumber.F32);
    cl_same(buffer_get_size(_b), 4 + 2 * 4 + 12 * 8, "paths as f32");
    cl_same(buffer_peek(_b, 0, buffer_u32), 2, "count of paths in the buffer");
    cl_sum_buffer("paths f32", _b);
    cl_sum_buffer("polygons s32", clipper_shape_to_buffer(_s, ClipperPaths.Polygons, ClipperNumber.S32));
    cl_sum_buffer("paths f64", clipper_shape_to_buffer(_s));
    var _t = clipper_shape_get_triangles(_s);
    cl_same(array_length(_t), (12 + 2 - 2) * 6, "triangles: points + 2 x holes - 2");
    var _area = 0;
    for (var _i = 0; _i < array_length(_t); _i += 6) _area += abs((_t[_i + 2] - _t[_i]) * (_t[_i + 5] - _t[_i + 1]) - (_t[_i + 4] - _t[_i]) * (_t[_i + 3] - _t[_i + 1])) / 2;
    cl_near(_area, clipper_shape_area(_s), "the triangles cover the area", 0.001);
    cl_sum_buffer("triangles", clipper_shape_triangles_to_buffer(_s, ClipperNumber.F64));
    cl_same(clipper_shape_get_paths(-1), [], "paths of no shape");
    clipper_shape_destroy(_s);
}

function cl_drawing()
{
    var _s = clipper_shape_from_rect(0, 0, 64, 32);
    var _v = clipper_shape_to_vertex_buffer(_s, c_red, 0.5, 32);
    cl_ok(!clipper_failed(_v), "vertex buffer");
    if (!clipper_failed(_v))
    {
        cl_same(vertex_get_number(_v), 6, "two triangles");
        vertex_delete_buffer(_v);
    }
    var _l = clipper_shape_to_line_buffer(_s);
    cl_ok(!clipper_failed(_l) && vertex_get_number(_l) == 8, "four edges");
    if (!clipper_failed(_l)) vertex_delete_buffer(_l);
    var _e = clipper_shape_create();
    cl_same(clipper_shape_to_vertex_buffer(_e), -1, "an empty shape makes no vertex buffer");
    // the bytes: position, colour, texture coordinate
    var _n = __clipper_hold_vertices(_s, c_red, 0.5, 1 / 32, 1 / 32, 0, 0, false);
    cl_same(_n, 6 * 24, "24 bytes a vertex");
    var _b = __clipper_take(_n);
    var _colour = buffer_peek(_b, 12, buffer_u32);
    cl_same(_colour, (128 << 24) | c_red, "colour and alpha as GameMaker stores them");
    var _found = false;
    for (var _i = 0; _i < 6; _i++) if (buffer_peek(_b, _i * 24, buffer_f32) == 64 && buffer_peek(_b, _i * 24 + 16, buffer_f32) == 2) _found = true;
    cl_ok(_found, "texture coordinate u = x / 32");
    cl_sum_buffer("vertex bytes", _b);
    // drawn on a surface: the pixel inside is red, outside not
    var _surf = surface_create(128, 64);
    surface_set_target(_surf);
    draw_clear_alpha(c_black, 1);
    clipper_shape_draw(_s, c_red, 1);
    clipper_shape_draw_outline(_s, c_white, 1);
    surface_reset_target();
    var _in = surface_getpixel(_surf, 30, 15), _out = surface_getpixel(_surf, 100, 50);
    cl_same(_in & $ffffff, c_red, "inside drawn red");
    cl_same(_out & $ffffff, c_black, "outside not drawn");
    surface_free(_surf);
    clipper_shape_destroy(_s);
    clipper_shape_destroy(_e);
}

function cl_saving()
{
    var _s = clipper_shape_from_rect(0, 0, 100, 100);
    clipper_shape_carve_circle(_s, 50, 50, 20, 16);
    clipper_shape_add_path(_s, [0, 0, 33.333, 44.444], true);
    var _b = clipper_shape_save_buffer(_s);
    cl_ok(!clipper_failed(_b), "save");
    var _back = clipper_shape_load_buffer(_b);
    cl_ok(_back > 0, "load");
    var _b2 = clipper_shape_save_buffer(_back);
    cl_same(buffer_md5(_b2, 0, buffer_get_size(_b2)), buffer_md5(_b, 0, buffer_get_size(_b)), "loaded and saved again: the same bytes");
    buffer_delete(_b2);
    // damaged bytes
    var _size = buffer_get_size(_b), _noticed = 0, _tries = 0;
    for (var _i = 0; _i < _size; _i += 7)
    {
        var _d = buffer_create(_size, buffer_fixed, 1);
        buffer_copy(_b, 0, _size, _d, 0);
        buffer_poke(_d, _i, buffer_u8, buffer_peek(_d, _i, buffer_u8) ^ $5a);
        var _x = clipper_shape_load_buffer(_d);
        _tries++;
        if (_x < 0) _noticed++; else clipper_shape_destroy(_x);
        buffer_delete(_d);
    }
    cl_same(_noticed, _tries, "every damaged byte noticed");
    cl_error(clipper_shape_load_buffer(_b, 0, 20), ClipperError.InvalidData, "cut short");
    cl_error(clipper_shape_load_buffer(_b, 0, _size + 1), ClipperError.BufferTooSmall, "longer than the buffer");
    var _f = game_save_id + "gmclipper2_autotest_shape.bin";
    cl_same(clipper_shape_save_file(_s, _f), ClipperError.Ok, "save file");
    var _ff = clipper_shape_load_file(_f);
    cl_near(clipper_shape_area(_ff), clipper_shape_area(_s), "load file");
    file_delete(_f);
    cl_same(clipper_shape_load_file(_f), ClipperError.InvalidArgument, "no such file");
    buffer_delete(_b);
    array_foreach([_s, _back, _ff], function(_e) { clipper_shape_destroy(_e); });
}

function cl_double()
{
    var _r = clipper_boolean_paths([[0, 0, 1.5, 0, 1.5, 1.5, 0, 1.5]], [[0.75, 0.75, 2, 0.75, 2, 2, 0.75, 2]], ClipperOp.Intersection, ClipperFill.NonZero, 4);
    cl_same(array_length(_r), 1, "double: one path");
    var _ok = array_length(_r) == 1 && array_length(_r[0]) == 8;
    if (_ok)
    {
        var _lo = 99, _hi = -99;
        for (var _i = 0; _i < 8; _i++) { _lo = min(_lo, _r[0][_i]); _hi = max(_hi, _r[0][_i]); }
        _ok = abs(_lo - 0.75) <= 0.000000001 && abs(_hi - 1.5) <= 0.000000001; // GameMaker's < is false for numbers closer than 0.00001
    }
    cl_ok(_ok, $"double: exact corners 0.75 and 1.5: {_r}");
    var _u = clipper_boolean_paths([[0, 0, 1, 0, 1, 1, 0, 1]], [[1, 0, 2, 0, 2, 1, 1, 1]], ClipperOp.Union);
    cl_same(array_length(_u), 1, "double union");
    var _o = clipper_offset_paths([[0, 0, 1, 0, 1, 1, 0, 1]], 0.25, ClipperJoin.Miter, ClipperEnd.Polygon, 2, 0, 3);
    cl_same(array_length(_o), 1, "double offset");
    cl_ok(array_length(_o) == 1 && array_length(_o[0]) == 8 && (abs(_o[0][0]) == 0.25 || abs(_o[0][0]) == 1.25), "miter corners at 0.25 beyond");
    cl_same(clipper_boolean_paths([[0, 0, 1, 0, 1, 1]], [], ClipperOp.Union, ClipperFill.NonZero, 9), [], "precision 9 refused");
    cl_same(clipper_last_error_code(), ClipperError.InvalidArgument, "precision error");
    var _many = [];
    for (var _i = 0; _i < 20; _i++) array_push(_many, [_i * 0.5, 0, _i * 0.5 + 1, 0, _i * 0.5 + 1, 1, _i * 0.5, 1]);
    cl_same(array_length(clipper_boolean_paths(_many, [], ClipperOp.Union)), 1, "twenty overlapping squares joined");
}

function cl_wrong()
{
    cl_error(clipper_shape_add_rect(-1, 0, 0, 1, 1), ClipperError.InvalidHandle, "no such shape");
    cl_error(clipper_shape_boolean(-1, -2, 1), ClipperError.InvalidHandle, "boolean of no shapes");
    var _s = clipper_shape_create();
    cl_error(clipper_shape_boolean(_s, _s, 7), ClipperError.InvalidArgument, "no such op");
    cl_error(clipper_shape_set_fill(_s, 9), ClipperError.InvalidArgument, "no such fill");
    cl_error(clipper_shape_add_rect(_s, 0, 0, power(10, 20), 1), ClipperError.NotPossible, "too large for the scale");
    cl_error(clipper_shape_add_circle(_s, 0, 0, -5, 0), ClipperError.InvalidArgument, "negative radius");
    cl_error(clipper_shape_add_polygon(_s, 0, 0, 5, 2, 0), ClipperError.InvalidArgument, "two sides");
    cl_error(clipper_shape_offset(_s, 5, 9, 0, 2, 0), ClipperError.InvalidArgument, "no such join");
    cl_error(clipper_shape_offset(_s, 5, 2, 0, 0.5, 0), ClipperError.InvalidArgument, "miter limit below 1");
    cl_error(clipper_shape_simplify(_s, -1), ClipperError.InvalidArgument, "negative epsilon");
    cl_error(clipper_shape_remove_small(_s, -1), ClipperError.InvalidArgument, "negative area");
    cl_error(clipper_shape_rotate(_s, infinity, 0, 0), ClipperError.InvalidArgument, "infinite angle");
    cl_error(clipper_shape_add_rect(_s, NaN, 0, 1, 1), ClipperError.NotPossible, "not a number");
    cl_error(__clipper_hold_paths(_s, 7, 0), ClipperError.InvalidArgument, "no such kind of paths");
    cl_error(__clipper_hold_paths(_s, 0, 5), ClipperError.InvalidArgument, "no such number type");
    cl_error(__clipper_hold_vertices(_s, -5, 1, 1, 1, 0, 0, false), ClipperError.InvalidArgument, "bad colour");
    var _b = buffer_create(8, buffer_fixed, 1);
    cl_error(__clipper_held_read(_b, 100), ClipperError.InvalidArgument, "read beyond the buffer");
    cl_error(clipper_shape_load_buffer(_b), ClipperError.InvalidData, "eight zero bytes are no shape");
    cl_error(__clipper_shape_add_buffer(_s, _b, 99, 1, 0, false), ClipperError.InvalidArgument, "offset beyond the buffer");
    buffer_delete(_b);
    // a degenerate path adds nothing, and is no error
    cl_same(clipper_shape_add_path(_s, [0, 0, 1, 1]), ClipperError.Ok, "two points of a closed path: nothing");
    cl_same(clipper_shape_path_count(_s), 0, "nothing added");
    cl_same(clipper_shape_add_path(_s, []), ClipperError.Ok, "an empty path");
    // operations on empty shapes
    var _e = clipper_shape_create(), _r = clipper_union(_e, _s);
    cl_same(clipper_shape_area(_r), 0, "union of two empty shapes");
    cl_same(clipper_shape_grow(_e, 10), ClipperError.Ok, "growing nothing");
    cl_same(clipper_shape_get_triangles(_e), [], "no triangles of nothing");
    array_foreach([_s, _e, _r], function(_x) { clipper_shape_destroy(_x); });
}

/// Random shapes from a seed of our own (GameMaker's random numbers differ between platforms): the four operations agree
function cl_random()
{
    var _seed = 12345, _agree = 0, _rounds = 60;
    var _next = function(_s) { return (_s * 1103515245 + 12345) mod 2147483648; };
    var _all = clipper_shape_create();
    for (var _k = 0; _k < _rounds; _k++)
    {
        var _a = clipper_shape_create(), _b = clipper_shape_create(), _p = [];
        repeat (3)
        {
            _seed = _next(_seed); var _x = _seed mod 500;
            _seed = _next(_seed); var _y = _seed mod 500;
            _seed = _next(_seed); var _r = 10 + _seed mod 100;
            clipper_shape_add_circle(_a, _x, _y, _r, 0);
        }
        repeat (12)
        {
            _seed = _next(_seed); array_push(_p, (_seed mod 50000) / 100);
            _seed = _next(_seed); array_push(_p, (_seed mod 50000) / 100);
        }
        clipper_shape_add_path(_b, _p);
        clipper_shape_set_fill(_b, _k mod 4);
        var _u = clipper_union(_a, _b), _n = clipper_intersection(_a, _b), _d = clipper_difference(_a, _b), _x2 = clipper_xor(_a, _b);
        var _au = clipper_shape_area(_u), _an = clipper_shape_area(_n), _aa = clipper_shape_area(_a), _ab = clipper_shape_area(_b);
        var _e = max(abs(_au - (_aa + _ab - _an)), abs(clipper_shape_area(_d) - (_aa - _an)), abs(clipper_shape_area(_x2) - (_au - _an)));
        if (_e <= 0.00001 * (_aa + _ab) + 0.01) _agree++;
        clipper_shape_add_shape(_all, _x2);
        array_foreach([_a, _b, _u, _n, _d, _x2], function(_s) { clipper_shape_destroy(_s); });
    }
    cl_same(_agree, _rounds, "the areas of the four operations agree");
    cl_sum("random xors", _all);
    clipper_shape_union_self(_all);
    clipper_shape_grow(_all, 3);
    cl_sum("random union grown", _all);
    cl_sum_buffer("random triangles", clipper_shape_triangles_to_buffer(_all, ClipperNumber.F64));
    clipper_shape_destroy(_all);
}

/// The checksums that every platform must give (taken from the first platform's log; see docs/HANDOFF.md)
function cl_known()
{
    return {
        "circle": "ee86d4ddc828687902e14b1c2b326408",
        "ellipse": "6b435f7dc8b7b32fce814ce6be226904",
        "hexagon": "1d40f0edbf128b99f732bc1d07d5beaa",
        "two circles joined": "c0cdfccf2133062f2f69293f7276949d",
        "merge": "b75f16171e342c164908413e8925b6ea",
        "rects op 1": "cd0ffadcc1a91432cebdc8a3d3808feb",
        "rects op 2": "c65c15a2e698e309b426781af830580e",
        "rects op 3": "1439624584733128616f42beb06d7eaf",
        "rects op 4": "b464170967b5b4b6b5f85f6e7f783969",
        "carved": "ba29ffe066339e7fb846e1246c7c43b8",
        "painted": "dc601518f5b2b90fc0c32b642a7a5fed",
        "carved and painted paths": "6531f85db539a143f476b1f362709494",
        "grown join 0": "358ebcd79b55382a12de6211763723b8",
        "grown join 1": "ddcde706bbdd3ec76b557af2ebfb90d1",
        "grown join 2": "770fe2c222aa94864fb8bb88919e3ca8",
        "grown join 3": "6ccfc4372f52bf6872e578eba78a74e1",
        "outline": "b2cc499454604daf90a6107dda982357",
        "line end 2": "335c16502a43f2d7de3b4f68931d35dc",
        "line end 3": "d138aa3d20936527ce460731cdc6483b",
        "line end 4": "e96e3ab7ec37b25e347804bd762ccb6b",
        "Minkowski": "150a3079d0b3fb0da0c8ce9ab1394754",
        "simplified": "27cf9ef6989d4879b597924499a69a25",
        "rect clip": "c335cb5053dd7400b1bece648de13b09",
        "rotated": "3f8b05c816fa8632d01643bdd45f8629",
        "paths f32": "5964f450884f4344564bc5157bd0b1e1",
        "polygons s32": "3c65e876cb3d502f782f37a02eccb7f7",
        "paths f64": "78c555628fb593a58a09a27d908ccd78",
        "triangles": "166e0ee7d9d1fdcfa765d688a5f9e6b6",
        "vertex bytes": "c9f90a39aeb2278ad0972a832b899add",
        "random xors": "c94844bd2293bedcc78d7871a7a751f6",
        "random union grown": "3e532015bcaa871b19616eb06d750ba6",
        "random triangles": "9939d15a475598b63c8ceab1b3e3c658"
    };
}
function cl_checksums()
{
    var _sums = global.cl_state.sums, _known = cl_known(), _have = 0;
    for (var _i = 0; _i < array_length(_sums); _i++)
    {
        var _name = _sums[_i][0], _md5 = _sums[_i][1];
        cl_log($"  sum {_name}: {_md5}");
        if (struct_exists(_known, _name))
        {
            _have++;
            cl_same(_md5, _known[$ _name], $"checksum of {_name}");
        }
    }
    cl_same(array_length(_sums), 32, "number of checksums");
    cl_same(_have, array_length(_sums), "every checksum is known");
}

function cl_left()
{
    cl_same(clipper_shape_count(), 1, "only the helpers' own shape is left"); // __clipper_brush keeps one
}

// ------------------------------------------------------------------------------------------------------------- pages

/// The self-test's lines
function DemoTestsPage() constructor
{
    title = "Self-test";
    // opened again by a person: run again. In the autotest's button round the results stay
    if (!variable_global_exists("cl_state") || (global.cl_state.done && !obj_cl_app.autotest)) cl_tests_start();
    static step = function(_seconds) {};
    static scene = function() { cl_tests_step(); }; // some parts draw on surfaces
    static draw = function()
    {
        var _t = global.cl_state, _n = array_length(_t.lines), _first = max(0, _n - 25);
        demo_round(24, 72, 1232, 590, DEMO_PANEL, 18);
        draw_set_font(fnt_cl_mono);
        for (var _i = _first; _i < _n; _i++)
        {
            var _bad = string_pos("FAILED", _t.lines[_i]) > 0, _c = _bad ? DEMO_BAD : (string_char_at(_t.lines[_i], 1) == " " ? DEMO_SOFT : DEMO_TEXT);
            draw_text_transformed_color(44, 80 + (_i - _first) * 23, string_copy(_t.lines[_i], 1, 120), 0.7, 0.7, 0, _c, _c, _c, _c, 1);
        }
        demo_text(DEMO_W / 2, 670, _t.done ? (_t.failed == 0 ? $"All {_t.passed} checks passed" : $"{_t.failed} of {_t.passed + _t.failed} checks failed") : $"{_t.part}... {_t.passed} checks passed so far", _t.failed > 0 ? DEMO_BAD : (_t.done ? DEMO_GOOD : DEMO_SOFT), 28, fa_center);
    };
    static clean = function() {};
}

/// Speed: the extension against plain GML where GML can do the same
function DemoSpeedPage(_rounds) constructor
{
    title = "Speed";
    rounds = _rounds;
    round_now = 0;
    index = 0;
    done = false;
    log = [];
    // a wavy polygon of 1000 points, and 2000 points to test
    poly = [];
    for (var _i = 0; _i < 1000; _i++)
    {
        var _a = _i * 360 / 1000, _r = 250 + 40 * dsin(_a * 9);
        array_push(poly, 640 + lengthdir_x(_r, _a), 380 + lengthdir_y(_r, _a));
    }
    shape = clipper_shape_from_path(poly);
    clipper_shape_union_self(shape); // once: questions to a clean shape need no cleaning of their own
    points = [];
    for (var _i = 0; _i < 2000; _i++) array_push(points, 340 + (_i * 37) mod 600, 80 + (_i * 53) mod 600);
    star = demo_star(640, 380, 300, 120, 150);
    star_shape = clipper_shape_from_path(star);
    rows = [
        { name: "2000 points inside a polygon of 1000 points?", gml: "GML, ray crossing", ext: "clipper_shape_contains_point", a: [], b: [] },
        { name: "Triangles of a star of 300 points", gml: "GML, ear clipping", ext: "clipper_shape_get_triangles", a: [], b: [] },
        { name: "Area of a polygon of 1000 points, 100 times", gml: "GML, shoelace", ext: "clipper_shape_area", a: [], b: [] },
        { name: "100 craters into ground of 1000 points", gml: "(no GML way)", ext: "clipper_shape_carve_circle", a: [], b: [] },
        { name: "Union of 200 circles", gml: "(no GML way)", ext: "clipper_shape_union_self", a: [], b: [] }];

    static gml_inside = function(_p, _x, _y)
    {
        var _n = array_length(_p) div 2, _in = false, _j = _n - 1;
        for (var _i = 0; _i < _n; _i++)
        {
            var _xi = _p[_i * 2], _yi = _p[_i * 2 + 1], _xj = _p[_j * 2], _yj = _p[_j * 2 + 1];
            if (((_yi > _y) != (_yj > _y)) && (_x < (_xj - _xi) * (_y - _yi) / (_yj - _yi) + _xi)) _in = !_in;
            _j = _i;
        }
        return _in;
    };
    /// Ear clipping in plain GML, O(n^2): the usual way without an extension
    static gml_triangles = function(_p)
    {
        var _n = array_length(_p) div 2, _idx = array_create(_n), _out = [];
        for (var _i = 0; _i < _n; _i++) _idx[_i] = _i;
        var _area = 0;
        for (var _i = 0; _i < _n; _i++) { var _j = (_i + 1) mod _n; _area += _p[_i * 2] * _p[_j * 2 + 1] - _p[_j * 2] * _p[_i * 2 + 1]; }
        var _sign = sign(_area), _guard = _n * _n;
        while (array_length(_idx) > 3 && _guard-- > 0)
        {
            var _m = array_length(_idx), _cut = false;
            for (var _i = 0; _i < _m; _i++)
            {
                var _a = _idx[(_i + _m - 1) mod _m], _b = _idx[_i], _c = _idx[(_i + 1) mod _m];
                var _ax = _p[_a * 2], _ay = _p[_a * 2 + 1], _bx = _p[_b * 2], _by = _p[_b * 2 + 1], _cx = _p[_c * 2], _cy = _p[_c * 2 + 1];
                if (((_bx - _ax) * (_cy - _ay) - (_by - _ay) * (_cx - _ax)) * _sign <= 0) continue;
                var _ear = true;
                for (var _k = 0; _k < _m && _ear; _k++)
                {
                    var _q = _idx[_k];
                    if (_q == _a || _q == _b || _q == _c) continue;
                    var _qx = _p[_q * 2], _qy = _p[_q * 2 + 1];
                    var _d1 = (_bx - _ax) * (_qy - _ay) - (_by - _ay) * (_qx - _ax), _d2 = (_cx - _bx) * (_qy - _by) - (_cy - _by) * (_qx - _bx), _d3 = (_ax - _cx) * (_qy - _cy) - (_ay - _cy) * (_qx - _cx);
                    if (_d1 * _sign >= 0 && _d2 * _sign >= 0 && _d3 * _sign >= 0) _ear = false;
                }
                if (!_ear) continue;
                array_push(_out, _ax, _ay, _bx, _by, _cx, _cy);
                array_delete(_idx, _i, 1);
                _cut = true;
                break;
            }
            if (!_cut) break;
        }
        if (array_length(_idx) == 3) for (var _k = 0; _k < 3; _k++) array_push(_out, _p[_idx[_k] * 2], _p[_idx[_k] * 2 + 1]);
        return _out;
    };
    static run = function(_row, _ext)
    {
        var _t = get_timer();
        switch (_row)
        {
            case 0:
                var _c = 0;
                if (_ext) for (var _i = 0; _i < 4000; _i += 2) _c += clipper_shape_contains_point(shape, points[_i], points[_i + 1]);
                else for (var _i = 0; _i < 4000; _i += 2) _c += gml_inside(poly, points[_i], points[_i + 1]);
                inside = _c;
                break;
            case 1:
                if (_ext) triangles = array_length(clipper_shape_get_triangles(star_shape)) div 6;
                else gml_tris = array_length(gml_triangles(star)) div 6;
                break;
            case 2:
                if (_ext) repeat (100) clipper_shape_area(shape);
                else repeat (100)
                {
                    var _a = 0, _n = 1000;
                    for (var _i = 0; _i < _n; _i++) { var _j = (_i + 1) mod _n; _a += poly[_i * 2] * poly[_j * 2 + 1] - poly[_j * 2] * poly[_i * 2 + 1]; }
                }
                break;
            case 3:
                if (!_ext) return 0;
                var _g = clipper_shape_copy(shape);
                for (var _i = 0; _i < 100; _i++) clipper_shape_carve_circle(_g, 420 + (_i * 97) mod 440, 160 + (_i * 61) mod 440, 25, 0);
                clipper_shape_destroy(_g);
                break;
            case 4:
                if (!_ext) return 0;
                var _u = clipper_shape_create();
                for (var _i = 0; _i < 200; _i++) clipper_shape_add_circle(_u, 340 + (_i * 97) mod 600, 100 + (_i * 61) mod 560, 30, 0);
                clipper_shape_union_self(_u);
                clipper_shape_destroy(_u);
                break;
        }
        return get_timer() - _t;
    };
    inside = 0;
    triangles = 0;
    gml_tris = 0;
    static step = function(_seconds) {};
    static scene = function()
    {
        // one measurement in each frame, in turns
        if (done) return;
        var _row = index div 2, _ext = index mod 2 == 1, _us = run(_row, _ext);
        if (round_now > 0) array_push(_ext ? rows[_row].b : rows[_row].a, _us);
        index++;
        if (index < array_length(rows) * 2) return;
        index = 0;
        round_now++;
        if (round_now < rounds + 1) return;
        done = true;
        log = [ $"GCL: speed, {rounds} rounds, middle values. Inside: {inside} of 2000. Triangles: {triangles} (GML {gml_tris})"];
        for (var _i = 0; _i < array_length(rows); _i++)
        {
            var _r = rows[_i];
            array_sort(_r.a, true);
            array_sort(_r.b, true);
            _r.ta = array_length(_r.a) > 0 ? _r.a[array_length(_r.a) div 2] / 1000 : 0;
            _r.tb = _r.b[array_length(_r.b) div 2] / 1000;
            array_push(log, $"GCL: speed {_r.name}: GML {string_format(_r.ta, 1, 3)} ms, GMClipper2 {string_format(_r.tb, 1, 3)} ms");
        }
        for (var _i = 0; _i < array_length(log); _i++) show_debug_message(log[_i]);
    };
    static draw = function()
    {
        demo_text(DEMO_W / 2, 64, done ? "Middle value of each, in milliseconds. Shorter is better" : $"Measuring: round {round_now} of {rounds + 1}", DEMO_SOFT, 20, fa_center);
        var _y = 110;
        for (var _i = 0; _i < array_length(rows); _i++)
        {
            var _r = rows[_i];
            demo_text(40, _y, _r.name, DEMO_TEXT, 24);
            if (done)
            {
                var _most = max(_r.ta, _r.tb, 0.001);
                demo_text(60, _y + 36, _r.gml, DEMO_SOFT, 20);
                demo_round(370, _y + 40, 660, 18, #171d2a, 8);
                if (_r.ta > 0) demo_round(370, _y + 40, max(6, 660 * _r.ta / _most), 18, DEMO_HOT, 8);
                demo_text(1046, _y + 34, _r.ta > 0 ? $"{string_format(_r.ta, 1, 3)} ms" : "-", c_white, 20);
                demo_text(60, _y + 64, _r.ext, DEMO_SOFT, 20);
                demo_round(370, _y + 68, 660, 18, #171d2a, 8);
                demo_round(370, _y + 68, max(6, 660 * _r.tb / _most), 18, DEMO_GOOD, 8);
                demo_text(1046, _y + 62, $"{string_format(_r.tb, 1, 3)} ms", c_white, 20);
            }
            _y += 112;
        }
        if (done && demo_button(DEMO_W - 192, 8, 180, 50, "Again"))
        {
            done = false;
            round_now = 0;
            for (var _i = 0; _i < array_length(rows); _i++) { rows[_i].a = []; rows[_i].b = []; }
        }
    };
    static clean = function()
    {
        clipper_shape_destroy(shape);
        clipper_shape_destroy(star_shape);
    };
}
