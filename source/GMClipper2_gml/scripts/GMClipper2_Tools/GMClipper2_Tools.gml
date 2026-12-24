// GMClipper2_Tools: the functions most games use. They take and give GML arrays, have optional arguments, and make buffers and
// vertex buffers. Paths are flat arrays [x0, y0, x1, y1, ...]. The functions of the extension itself are in GMClipper2_API.
//
// Uses GMClipper2 by Kaguva Games (credit line: see LICENSE), with Clipper2 by Angus Johnson.

// ------------------------------------------------------------------------------------------------------------------- inside

/// A buffer for numbers on their way to the extension. Kept for the next call
function __clipper_scratch(_bytes)
{
    static _b = undefined;
    if (_b == undefined) _b = buffer_create(max(4096, _bytes), buffer_fixed, 1);
    else if (buffer_get_size(_b) < _bytes)
    {
        var _size = max(_bytes, buffer_get_size(_b) * 2);
        buffer_delete(_b);
        _b = buffer_create(_size, buffer_fixed, 1);
    }
    buffer_seek(_b, buffer_seek_start, 0);
    return _b;
}

/// The extension's held result as a new buffer (fixed, used size set), or a negative ClipperError
function __clipper_take(_size)
{
    if (_size < 0) return _size;
    var _buffer = buffer_create(max(1, _size), buffer_fixed, 1);
    if (_size > 0) __clipper_held_read(_buffer, 0);
    buffer_set_used_size(_buffer, _size); // the extension's writes don't move it
    return _buffer;
}

/// Reads one path (u32 count, then x, y as f64) from where the buffer stands
function __clipper_read_path(_b)
{
    var _n = buffer_read(_b, buffer_u32), _p = array_create(_n * 2);
    for (var _i = 0; _i < _n * 2; _i++) _p[_i] = buffer_read(_b, buffer_f64);
    return _p;
}

/// Paths from a held result, as an array of flat arrays
function __clipper_read_paths(_size)
{
    if (_size < 0) return [];
    var _b = __clipper_take(_size);
    var _n = buffer_read(_b, buffer_u32), _out = array_create(_n);
    for (var _i = 0; _i < _n; _i++) _out[_i] = __clipper_read_path(_b);
    buffer_delete(_b);
    return _out;
}

/// Writes paths (an array of flat arrays) as u32 count, then each: u32 count, x, y as f64. Returns the end
function __clipper_write_paths(_b, _paths)
{
    var _n = array_length(_paths);
    buffer_write(_b, buffer_u32, _n);
    for (var _i = 0; _i < _n; _i++)
    {
        var _p = _paths[_i], _k = array_length(_p) div 2;
        buffer_write(_b, buffer_u32, _k);
        for (var _j = 0; _j < _k * 2; _j++) buffer_write(_b, buffer_f64, _p[_j]);
    }
    return buffer_tell(_b);
}

function __clipper_count_values(_paths)
{
    var _n = 4;
    for (var _i = 0; _i < array_length(_paths); _i++) _n += 4 + 8 * array_length(_paths[_i]);
    return _n;
}

// ------------------------------------------------------------------------------------------------------------------- paths in

/// @func clipper_shape_add_path(shape, points, [open])
/// @desc Adds a path: a flat array [x0, y0, x1, y1, ...] of at least 3 points (closed) or 2 (open). Closed paths need no repeated
///       first point. Returns a ClipperError.
/// @param {Real} shape
/// @param {Array<Real>} points
/// @param {Bool} [open] false: an outline of an area; true: a line
function clipper_shape_add_path(_shape, _points, _open = false)
{
    var _k = array_length(_points) div 2, _b = __clipper_scratch(_k * 16);
    for (var _i = 0; _i < _k * 2; _i++) buffer_write(_b, buffer_f64, _points[_i]);
    return __clipper_shape_add_buffer(_shape, _b, 0, _k, ClipperNumber.F64, _open);
}

/// @func clipper_shape_add_paths(shape, paths, [open])
/// @desc Adds several paths: an array of flat arrays. Returns a ClipperError.
function clipper_shape_add_paths(_shape, _paths, _open = false)
{
    for (var _i = 0; _i < array_length(_paths); _i++)
    {
        var _r = clipper_shape_add_path(_shape, _paths[_i], _open);
        if (_r < 0) return _r;
    }
    return ClipperError.Ok;
}

/// @func clipper_shape_add_buffer(shape, buffer, [offset], [count], [number], [open])
/// @desc Adds a path of x, y pairs straight from a buffer: the fast way for big shapes. Returns a ClipperError.
/// @param {Id.Buffer} buffer
/// @param {Real} [offset] in bytes
/// @param {Real} [count] points; -1 = up to the end of the buffer
/// @param {Real} [number] a ClipperNumber: F32 (default), F64 or S32
function clipper_shape_add_buffer(_shape, _buffer, _offset = 0, _count = -1, _number = ClipperNumber.F32, _open = false)
{
    return __clipper_shape_add_buffer(_shape, _buffer, _offset, _count, _number, _open);
}

/// @func clipper_shape_from_path(points, [open])
/// @desc A new shape with one path. Returns it, or a negative ClipperError.
function clipper_shape_from_path(_points, _open = false)
{
    var _s = clipper_shape_create();
    if (_s < 0) return _s;
    var _r = clipper_shape_add_path(_s, _points, _open);
    if (_r < 0) { clipper_shape_destroy(_s); return _r; }
    return _s;
}

/// @func clipper_shape_from_paths(paths, [open], [fill])
/// @desc A new shape with several paths (an array of flat arrays), read by `fill` (a ClipperFill; NonZero by default).
function clipper_shape_from_paths(_paths, _open = false, _fill = ClipperFill.NonZero)
{
    var _s = clipper_shape_create();
    if (_s < 0) return _s;
    clipper_shape_set_fill(_s, _fill);
    var _r = clipper_shape_add_paths(_s, _paths, _open);
    if (_r < 0) { clipper_shape_destroy(_s); return _r; }
    return _s;
}

/// @func clipper_shape_from_rect(x1, y1, x2, y2)
function clipper_shape_from_rect(_x1, _y1, _x2, _y2)
{
    var _s = clipper_shape_create();
    if (_s >= 0) clipper_shape_add_rect(_s, _x1, _y1, _x2, _y2);
    return _s;
}

/// @func clipper_shape_from_circle(x, y, radius, [segments])
/// @param {Real} [segments] 0 = as many as needed for an error of at most 1/4 pixel
function clipper_shape_from_circle(_x, _y, _radius, _segments = 0)
{
    var _s = clipper_shape_create();
    if (_s >= 0) clipper_shape_add_circle(_s, _x, _y, _radius, _segments);
    return _s;
}

// ------------------------------------------------------------------------------------------------------------------- paths out

/// @func clipper_shape_get_paths(shape, [what])
/// @desc The paths as an array of flat arrays [x0, y0, x1, y1, ...]. [] for an unknown shape (see clipper_last_error).
/// @param {Real} [what] ClipperPaths.Closed (default) or ClipperPaths.Open
function clipper_shape_get_paths(_shape, _what = ClipperPaths.Closed)
{
    if (_what == ClipperPaths.Polygons) return clipper_shape_get_polygons(_shape);
    return __clipper_read_paths(__clipper_hold_paths(_shape, _what, ClipperNumber.F64));
}

/// @func clipper_shape_get_path(shape, index)
/// @desc One closed path as a flat array; [] when there is no such path.
function clipper_shape_get_path(_shape, _index)
{
    var _all = clipper_shape_get_paths(_shape);
    return _index >= 0 && _index < array_length(_all) ? _all[_index] : [];
}

/// @func clipper_shape_get_polygons(shape)
/// @desc The area as polygons: an array of structs { outer: [x0, y0, ...], holes: [[x0, y0, ...], ...] }. Outer paths go clockwise
///       on the screen, holes the other way. An island inside a hole is a polygon of its own.
function clipper_shape_get_polygons(_shape)
{
    var _size = __clipper_hold_paths(_shape, ClipperPaths.Polygons, ClipperNumber.F64);
    if (_size < 0) return [];
    var _b = __clipper_take(_size);
    var _n = buffer_read(_b, buffer_u32), _out = array_create(_n);
    for (var _i = 0; _i < _n; _i++)
    {
        var _h = buffer_read(_b, buffer_u32), _outer = __clipper_read_path(_b), _holes = array_create(_h);
        for (var _j = 0; _j < _h; _j++) _holes[_j] = __clipper_read_path(_b);
        _out[_i] = { outer: _outer, holes: _holes };
    }
    buffer_delete(_b);
    return _out;
}

/// @func clipper_shape_to_buffer(shape, [what], [number])
/// @desc The paths as a new buffer (delete it when done): u32 count of paths, then each: u32 count of points, then x, y.
///       Polygons: u32 count, then each: u32 count of holes, the outer path, the holes. Returns a negative ClipperError on failure.
/// @param {Real} [what] a ClipperPaths
/// @param {Real} [number] a ClipperNumber, F64 by default
function clipper_shape_to_buffer(_shape, _what = ClipperPaths.Closed, _number = ClipperNumber.F64)
{
    return __clipper_take(__clipper_hold_paths(_shape, _what, _number));
}

/// @func clipper_shape_get_triangles(shape)
/// @desc Triangles that cover the area: a flat array [ax, ay, bx, by, cx, cy, ...], 6 numbers a triangle.
function clipper_shape_get_triangles(_shape)
{
    var _size = __clipper_hold_triangles(_shape, ClipperNumber.F64);
    if (_size < 0) return [];
    var _b = __clipper_take(_size);
    var _n = _size div 8, _out = array_create(_n);
    for (var _i = 0; _i < _n; _i++) _out[_i] = buffer_read(_b, buffer_f64);
    buffer_delete(_b);
    return _out;
}

/// @func clipper_shape_triangles_to_buffer(shape, [number])
/// @desc The triangles as a new buffer of x, y pairs (3 corners a triangle). F32 by default.
function clipper_shape_triangles_to_buffer(_shape, _number = ClipperNumber.F32)
{
    return __clipper_take(__clipper_hold_triangles(_shape, _number));
}

// ------------------------------------------------------------------------------------------------------------------- drawing

/// @func clipper_vertex_format()
/// @desc The vertex format of GMClipper2's vertex buffers: position 3D, colour, texture coordinate (what GameMaker's own shader
///       takes). Made once and kept: don't delete it.
function clipper_vertex_format()
{
    static _format = undefined;
    if (_format == undefined)
    {
        vertex_format_begin();
        vertex_format_add_position_3d();
        vertex_format_add_colour();
        vertex_format_add_texcoord();
        _format = vertex_format_end();
    }
    return _format;
}

/// @func clipper_failed(value)
/// @desc True when a function that makes something (a shape, buffer or vertex buffer) gave a ClipperError instead, or -1 for nothing
function clipper_failed(_value) { return is_real(_value) && _value < 0; }

function __clipper_vbuff(_size, _freeze)
{
    if (_size < 0) return _size;
    var _b = __clipper_take(_size);
    if (_size == 0) { buffer_delete(_b); return -1; }
    var _v = vertex_create_buffer_from_buffer(_b, clipper_vertex_format());
    buffer_delete(_b);
    if (_freeze) vertex_freeze(_v);
    return _v;
}

/// @func clipper_shape_to_vertex_buffer(shape, [colour], [alpha], [texture_size], [freeze])
/// @desc A vertex buffer of the filled area, for vertex_submit(vbuff, pr_trianglelist, texture). Delete it with vertex_delete_buffer.
///       Returns -1 for an empty shape, or a negative ClipperError. Texture coordinates follow the room: one repeat every
///       texture_size pixels (for a texture of its own page, or -1 for pg_none: sprite_get_texture with a whole-page sprite).
/// @param {Constant.Color} [colour]
/// @param {Real} [alpha]
/// @param {Real} [texture_size] pixels of one repeat of the texture
/// @param {Bool} [freeze] vertex_freeze: faster to draw, can't be changed (it never is)
function clipper_shape_to_vertex_buffer(_shape, _colour = c_white, _alpha = 1, _texture_size = 64, _freeze = true)
{
    var _k = 1 / max(0.0001, _texture_size);
    return __clipper_vbuff(__clipper_hold_vertices(_shape, _colour, _alpha, _k, _k, 0, 0, false), _freeze);
}

/// @func clipper_shape_to_vertex_buffer_ext(shape, colour, alpha, u_scale, v_scale, u_offset, v_offset, [freeze])
/// @desc The same, with the texture's mapping: u = x * u_scale + u_offset, v = y * v_scale + v_offset.
function clipper_shape_to_vertex_buffer_ext(_shape, _colour, _alpha, _us, _vs, _uo, _vo, _freeze = true)
{
    return __clipper_vbuff(__clipper_hold_vertices(_shape, _colour, _alpha, _us, _vs, _uo, _vo, false), _freeze);
}

/// @func clipper_shape_to_line_buffer(shape, [colour], [alpha], [freeze])
/// @desc A vertex buffer of every edge, for vertex_submit(vbuff, pr_linelist, -1): thin outlines.
function clipper_shape_to_line_buffer(_shape, _colour = c_white, _alpha = 1, _freeze = true)
{
    return __clipper_vbuff(__clipper_hold_vertices(_shape, _colour, _alpha, 0, 0, 0, 0, true), _freeze);
}

/// @func clipper_shape_draw(shape, [colour], [alpha])
/// @desc Draws the area now. It makes the triangles every time: for small shapes and tests. Keep a vertex buffer for anything
///       drawn every frame.
function clipper_shape_draw(_shape, _colour = draw_get_colour(), _alpha = draw_get_alpha())
{
    var _v = clipper_shape_to_vertex_buffer(_shape, _colour, _alpha, 64, false);
    if (clipper_failed(_v)) return;
    vertex_submit(_v, pr_trianglelist, -1);
    vertex_delete_buffer(_v);
}

/// @func clipper_shape_draw_outline(shape, [colour], [alpha])
/// @desc Draws every edge as a thin line now (for small shapes and tests).
function clipper_shape_draw_outline(_shape, _colour = draw_get_colour(), _alpha = draw_get_alpha())
{
    var _v = clipper_shape_to_line_buffer(_shape, _colour, _alpha, false);
    if (clipper_failed(_v)) return;
    vertex_submit(_v, pr_linelist, -1);
    vertex_delete_buffer(_v);
}

// ------------------------------------------------------------------------------------------------------------------- for games

/// @func clipper_union(a, b) / clipper_intersection / clipper_difference / clipper_xor
/// @desc New shapes; destroy them when done.
function clipper_union(_a, _b) { return clipper_shape_boolean(_a, _b, ClipperOp.Union); }
function clipper_intersection(_a, _b) { return clipper_shape_boolean(_a, _b, ClipperOp.Intersection); }
function clipper_difference(_a, _b) { return clipper_shape_boolean(_a, _b, ClipperOp.Difference); }
function clipper_xor(_a, _b) { return clipper_shape_boolean(_a, _b, ClipperOp.Xor); }

/// A shape kept for the carve and paint helpers
function __clipper_brush()
{
    static _s = undefined;
    if (_s == undefined || !clipper_shape_exists(_s)) _s = clipper_shape_create();
    clipper_shape_clear(_s);
    return _s;
}

/// @func clipper_shape_carve_circle(shape, x, y, radius, [segments])
/// @desc Cuts a round hole out of the shape (destructible ground). Returns a ClipperError.
function clipper_shape_carve_circle(_shape, _x, _y, _radius, _segments = 0)
{
    var _b = __clipper_brush();
    clipper_shape_add_circle(_b, _x, _y, _radius, _segments);
    return clipper_shape_apply(_shape, _b, ClipperOp.Difference);
}

/// @func clipper_shape_carve_path(shape, points)
/// @desc Cuts the area of a path (flat array) out of the shape. Returns a ClipperError.
function clipper_shape_carve_path(_shape, _points)
{
    var _b = __clipper_brush();
    clipper_shape_add_path(_b, _points);
    return clipper_shape_apply(_shape, _b, ClipperOp.Difference);
}

/// @func clipper_shape_paint_circle(shape, x, y, radius, [segments])
/// @desc Adds a round area to the shape, joined with what is there (fog revealed, ground built). Returns a ClipperError.
function clipper_shape_paint_circle(_shape, _x, _y, _radius, _segments = 0)
{
    var _b = __clipper_brush();
    clipper_shape_add_circle(_b, _x, _y, _radius, _segments);
    return clipper_shape_apply(_shape, _b, ClipperOp.Union);
}

/// @func clipper_shape_paint_path(shape, points)
function clipper_shape_paint_path(_shape, _points)
{
    var _b = __clipper_brush();
    clipper_shape_add_path(_b, _points);
    return clipper_shape_apply(_shape, _b, ClipperOp.Union);
}

/// @func clipper_merge(shapes)
/// @desc One new shape: the union of an array of shapes.
function clipper_merge(_shapes)
{
    var _s = clipper_shape_create();
    if (_s < 0) return _s;
    for (var _i = 0; _i < array_length(_shapes); _i++) clipper_shape_add_shape(_s, _shapes[_i]);
    clipper_shape_union_self(_s);
    return _s;
}

/// @func clipper_shape_grow(shape, pixels, [join], [end], [miter_limit], [arc_tolerance])
/// @desc Grows (pixels > 0) or shrinks (pixels < 0) the shape, into it. Lines get a width of 2 * pixels. Returns a ClipperError.
/// @param {Real} [join] a ClipperJoin: Round by default
/// @param {Real} [end] a ClipperEnd for lines: Round by default
function clipper_shape_grow(_shape, _pixels, _join = ClipperJoin.Round, _end = ClipperEnd.Round, _miter_limit = 2, _arc_tolerance = 0)
{
    return clipper_shape_offset(_shape, _pixels, _join, _end, _miter_limit, _arc_tolerance);
}

/// @func clipper_shape_outline(shape, width, [join], [end], [miter_limit], [arc_tolerance])
/// @desc A new shape: a band of `width` pixels along every path, centred on it. Closed paths become rings.
function clipper_shape_outline(_shape, _width, _join = ClipperJoin.Round, _end = ClipperEnd.Round, _miter_limit = 2, _arc_tolerance = 0)
{
    return clipper_shape_stroke(_shape, _width, _join, _end, _miter_limit, _arc_tolerance);
}

// ------------------------------------------------------------------------------------------------------------------- saving

/// @func clipper_shape_save_buffer(shape)
/// @desc The shape as a new buffer of bytes, exact (whole steps), with a check sum: for save games. Delete the buffer when done.
function clipper_shape_save_buffer(_shape)
{
    return __clipper_take(__clipper_hold_save(_shape));
}

/// @func clipper_shape_load_buffer(buffer, [offset], [size])
/// @desc A new shape from clipper_shape_save_buffer's bytes. Returns it, or a negative ClipperError (damaged data and so on).
function clipper_shape_load_buffer(_buffer, _offset = 0, _size = -1)
{
    return __clipper_shape_load(_buffer, _offset, _size);
}

/// @func clipper_shape_save_file(shape, filename)
function clipper_shape_save_file(_shape, _filename)
{
    var _b = clipper_shape_save_buffer(_shape);
    if (clipper_failed(_b)) return _b;
    buffer_save(_b, _filename);
    buffer_delete(_b);
    return ClipperError.Ok;
}

/// @func clipper_shape_load_file(filename)
function clipper_shape_load_file(_filename)
{
    if (!file_exists(_filename)) return ClipperError.InvalidArgument;
    var _b = buffer_load(_filename);
    var _s = __clipper_shape_load(_b, 0, buffer_get_size(_b));
    buffer_delete(_b);
    return _s;
}

// ------------------------------------------------------------------------------------------------------------------- double precision

/// @func clipper_boolean_paths(subject, clip, op, [fill], [precision])
/// @desc Without shapes, in double precision (Clipper2's ClipperD): subject and clip are arrays of flat paths; returns the result
///       as an array of flat paths ([] on an error). precision: decimal places kept (0 to 8, 2 by default).
function clipper_boolean_paths(_subject, _clip, _op, _fill = ClipperFill.NonZero, _precision = 2)
{
    var _b = __clipper_scratch(__clipper_count_values(_subject) + __clipper_count_values(_clip));
    __clipper_write_paths(_b, _subject);
    var _end = __clipper_write_paths(_b, _clip);
    return __clipper_read_paths(__clipper_hold_d_boolean(_b, 0, _end, _op, _fill, _precision));
}

/// @func clipper_offset_paths(paths, delta, [join], [end], [miter_limit], [arc_tolerance], [precision])
/// @desc Grows or shrinks paths in double precision; returns an array of flat paths.
function clipper_offset_paths(_paths, _delta, _join = ClipperJoin.Round, _end = ClipperEnd.Polygon, _miter_limit = 2, _arc_tolerance = 0, _precision = 2)
{
    var _b = __clipper_scratch(__clipper_count_values(_paths));
    var _end_at = __clipper_write_paths(_b, _paths);
    return __clipper_read_paths(__clipper_hold_d_offset(_b, 0, _end_at, _delta, _join, _end, _miter_limit, _arc_tolerance, _precision));
}
