// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum ClipperError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    OutOfMemory = -3,
    BufferTooSmall = -4,
    InvalidData = -5,
    NotPossible = -6
}

enum ClipperOp
{
    Intersection = 1,
    Union = 2,
    Difference = 3,
    Xor = 4
}

enum ClipperFill
{
    EvenOdd = 0,
    NonZero = 1,
    Positive = 2,
    Negative = 3
}

enum ClipperJoin
{
    Square = 0,
    Bevel = 1,
    Round = 2,
    Miter = 3
}

enum ClipperEnd
{
    Polygon = 0,
    Joined = 1,
    Butt = 2,
    Square = 3,
    Round = 4
}

enum ClipperNumber
{
    F32 = 0,
    F64 = 1,
    S32 = 2
}

enum ClipperPaths
{
    Closed = 0,
    Open = 1,
    Polygons = 2
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.ClipperInfo}
 */
function ClipperInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1052743858;

    self.paths = undefined;
    self.open_paths = undefined;
    self.points = undefined;
    self.polygons = undefined;
    self.holes = undefined;
    self.area = undefined;
    self.fill = undefined;
    self.bounds = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __ClipperInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.ClipperInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __ClipperInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: paths, type: Float64
        if (!is_numeric(self.paths)) show_error($"{_where} :: self.paths expected number", true);
        buffer_write(_buffer, buffer_f64, self.paths);

        // field: open_paths, type: Float64
        if (!is_numeric(self.open_paths)) show_error($"{_where} :: self.open_paths expected number", true);
        buffer_write(_buffer, buffer_f64, self.open_paths);

        // field: points, type: Float64
        if (!is_numeric(self.points)) show_error($"{_where} :: self.points expected number", true);
        buffer_write(_buffer, buffer_f64, self.points);

        // field: polygons, type: Float64
        if (!is_numeric(self.polygons)) show_error($"{_where} :: self.polygons expected number", true);
        buffer_write(_buffer, buffer_f64, self.polygons);

        // field: holes, type: Float64
        if (!is_numeric(self.holes)) show_error($"{_where} :: self.holes expected number", true);
        buffer_write(_buffer, buffer_f64, self.holes);

        // field: area, type: Float64
        if (!is_numeric(self.area)) show_error($"{_where} :: self.area expected number", true);
        buffer_write(_buffer, buffer_f64, self.area);

        // field: fill, type: Float64
        if (!is_numeric(self.fill)) show_error($"{_where} :: self.fill expected number", true);
        buffer_write(_buffer, buffer_f64, self.fill);

        // field: bounds, type: Float64[]
        if (!is_array(self.bounds)) show_error($"{_where} :: self.bounds expected array", true);
        var __length__ = array_length(self.bounds);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.bounds[_i])) show_error($"{_where} :: self.bounds[_i] expected number", true);
            buffer_write(_buffer, buffer_f64, self.bounds[_i]);
        }

    }
}

/**
 * @func __ClipperInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.ClipperInfo}
 * @ignore
 */
function __ClipperInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new ClipperInfo();
    with (_inst)
    {
        // field: paths, type: Float64
        self.paths = buffer_read(_buffer, buffer_f64);

        // field: open_paths, type: Float64
        self.open_paths = buffer_read(_buffer, buffer_f64);

        // field: points, type: Float64
        self.points = buffer_read(_buffer, buffer_f64);

        // field: polygons, type: Float64
        self.polygons = buffer_read(_buffer, buffer_f64);

        // field: holes, type: Float64
        self.holes = buffer_read(_buffer, buffer_f64);

        // field: area, type: Float64
        self.area = buffer_read(_buffer, buffer_f64);

        // field: fill, type: Float64
        self.fill = buffer_read(_buffer, buffer_f64);

        // field: bounds, type: Float64[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.bounds = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.bounds[_i] = buffer_read(_buffer, buffer_f64);
        }

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function clipper_get_version (no wrapper is required)


// Skipping function clipper_library_version (no wrapper is required)


// Skipping function clipper_is_ready (no wrapper is required)


// Skipping function clipper_last_error_code (no wrapper is required)


// Skipping function clipper_last_error (no wrapper is required)


// Skipping function clipper_set_scale (no wrapper is required)


// Skipping function clipper_get_scale (no wrapper is required)


// Skipping function clipper_shape_count (no wrapper is required)


// Skipping function clipper_shutdown (no wrapper is required)


// Skipping function clipper_shape_create (no wrapper is required)


// Skipping function clipper_shape_destroy (no wrapper is required)


// Skipping function clipper_shape_exists (no wrapper is required)


// Skipping function clipper_shape_copy (no wrapper is required)


// Skipping function clipper_shape_clear (no wrapper is required)


// Skipping function clipper_shape_set_fill (no wrapper is required)


// Skipping function clipper_shape_get_fill (no wrapper is required)


// Skipping function clipper_shape_add_rect (no wrapper is required)


// Skipping function clipper_shape_add_circle (no wrapper is required)


// Skipping function clipper_shape_add_ellipse (no wrapper is required)


// Skipping function clipper_shape_add_polygon (no wrapper is required)


// Skipping function clipper_shape_add_shape (no wrapper is required)


// Skipping function clipper_shape_boolean (no wrapper is required)


// Skipping function clipper_shape_apply (no wrapper is required)


// Skipping function clipper_shape_union_self (no wrapper is required)


// Skipping function clipper_shape_intersects (no wrapper is required)


// Skipping function clipper_shape_offset (no wrapper is required)


// Skipping function clipper_shape_stroke (no wrapper is required)


// Skipping function clipper_shape_minkowski (no wrapper is required)


// Skipping function clipper_shape_simplify (no wrapper is required)


// Skipping function clipper_shape_remove_small (no wrapper is required)


// Skipping function clipper_shape_rect_clip (no wrapper is required)


// Skipping function clipper_shape_translate (no wrapper is required)


// Skipping function clipper_shape_scale (no wrapper is required)


// Skipping function clipper_shape_rotate (no wrapper is required)


/**
 * @param {Real} _shape
 * @returns {Struct.ClipperInfo}
 */
function clipper_shape_get_info(_shape)
{
    var __available__ = __GMClipper2_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __clipper_shape_get_info(_shape, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __ClipperInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function clipper_shape_area (no wrapper is required)


// Skipping function clipper_shape_path_count (no wrapper is required)


// Skipping function clipper_shape_point_count (no wrapper is required)


/**
 * @param {Real} _shape
 * @returns {Array[Real]}
 */
function clipper_shape_get_bounds(_shape)
{
    var __available__ = __GMClipper2_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __clipper_shape_get_bounds(_shape, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    var __length__ = buffer_read(__ret_buffer__, buffer_u32);
    __result__ = array_create(__length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        __result__[_i] = buffer_read(__ret_buffer__, buffer_f64);
    }
    return __result__;
}

// Skipping function clipper_shape_contains_point (no wrapper is required)


// Skipping function clipper_shape_path_area (no wrapper is required)


/**
 * @param {Real} _shape
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _count
 * @param {Real} _number
 * @param {Bool} _open
 * @returns {Real}
 */
function __clipper_shape_add_buffer(_shape, _buffer, _offset, _count, _number, _open)
{
    var __available__ = __GMClipper2_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _shape, type: Float64
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _shape);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _count, type: Float64
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _count);

    // param: _number, type: Float64
    if (!is_numeric(_number)) show_error($"{_GMFUNCTION_} :: _number expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _number);

    // param: _open, type: Bool
    if (!is_bool(_open)) show_error($"{_GMFUNCTION_} :: _open expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _open);

    __GMClipper2_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____clipper_shape_add_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __clipper_hold_paths (no wrapper is required)


// Skipping function __clipper_hold_triangles (no wrapper is required)


// Skipping function __clipper_hold_vertices (no wrapper is required)


// Skipping function __clipper_hold_save (no wrapper is required)


/**
 * @param {Id.Buffer} _destination
 * @param {Real} _offset
 * @returns {Real}
 */
function __clipper_held_read(_destination, _offset)
{
    var __available__ = __GMClipper2_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    __GMClipper2_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____clipper_held_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function __clipper_shape_load(_buffer, _offset, _size)
{
    var __available__ = __GMClipper2_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    __GMClipper2_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____clipper_shape_load(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Real} _op
 * @param {Real} _fill
 * @param {Real} _precision
 * @returns {Real}
 */
function __clipper_hold_d_boolean(_buffer, _offset, _size, _op, _fill, _precision)
{
    var __available__ = __GMClipper2_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _op, type: Float64
    if (!is_numeric(_op)) show_error($"{_GMFUNCTION_} :: _op expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _op);

    // param: _fill, type: Float64
    if (!is_numeric(_fill)) show_error($"{_GMFUNCTION_} :: _fill expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _fill);

    // param: _precision, type: Float64
    if (!is_numeric(_precision)) show_error($"{_GMFUNCTION_} :: _precision expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _precision);

    __GMClipper2_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____clipper_hold_d_boolean(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Real} _delta
 * @param {Real} _join
 * @param {Real} _end
 * @param {Real} _miter_limit
 * @param {Real} _arc_tolerance
 * @param {Real} _precision
 * @returns {Real}
 */
function __clipper_hold_d_offset(_buffer, _offset, _size, _delta, _join, _end, _miter_limit, _arc_tolerance, _precision)
{
    var __available__ = __GMClipper2_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _delta, type: Float64
    if (!is_numeric(_delta)) show_error($"{_GMFUNCTION_} :: _delta expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _delta);

    // param: _join, type: Float64
    if (!is_numeric(_join)) show_error($"{_GMFUNCTION_} :: _join expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _join);

    // param: _end, type: Float64
    if (!is_numeric(_end)) show_error($"{_GMFUNCTION_} :: _end expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _end);

    // param: _miter_limit, type: Float64
    if (!is_numeric(_miter_limit)) show_error($"{_GMFUNCTION_} :: _miter_limit expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _miter_limit);

    // param: _arc_tolerance, type: Float64
    if (!is_numeric(_arc_tolerance)) show_error($"{_GMFUNCTION_} :: _arc_tolerance expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _arc_tolerance);

    // param: _precision, type: Float64
    if (!is_numeric(_precision)) show_error($"{_GMFUNCTION_} :: _precision expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _precision);

    __GMClipper2_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____clipper_hold_d_offset(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMClipper2_get_decoders()
{
    static __decoders__ = [
        __ClipperInfo_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMClipper2_is_available()
{
    static __available__ = extension_exists("GMClipper2");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export ClipperError, ClipperOp, ClipperFill, ClipperJoin, ClipperEnd, ClipperNumber, ClipperPaths, ClipperInfo, clipper_shape_get_info, clipper_shape_get_bounds, __clipper_shape_add_buffer, __clipper_held_read, __clipper_shape_load, __clipper_hold_d_boolean, __clipper_hold_d_offset
