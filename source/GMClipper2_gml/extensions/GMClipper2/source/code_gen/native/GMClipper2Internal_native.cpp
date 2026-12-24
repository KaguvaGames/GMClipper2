// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMClipper2Internal_native.h"
#include "GMClipper2Internal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMClipper2_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__clipper_get_version()
{
    static std::string __result;
    __result = clipper_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__clipper_library_version()
{
    static std::string __result;
    __result = clipper_library_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__clipper_is_ready()
{
    auto&& __result = clipper_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_last_error_code()
{
    auto&& __result = clipper_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__clipper_last_error()
{
    static std::string __result;
    __result = clipper_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__clipper_set_scale(double scale)
{
    auto&& __result = clipper_set_scale(static_cast<double>(scale));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_get_scale()
{
    auto&& __result = clipper_get_scale();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_count()
{
    auto&& __result = clipper_shape_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shutdown()
{
    clipper_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__clipper_shape_create()
{
    auto&& __result = clipper_shape_create();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_destroy(double shape)
{
    auto&& __result = clipper_shape_destroy(static_cast<double>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_exists(double shape)
{
    auto&& __result = clipper_shape_exists(static_cast<double>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_copy(double shape)
{
    auto&& __result = clipper_shape_copy(static_cast<double>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_clear(double shape)
{
    auto&& __result = clipper_shape_clear(static_cast<double>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_set_fill(double shape, double fill)
{
    auto&& __result = clipper_shape_set_fill(static_cast<double>(shape), static_cast<double>(fill));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_get_fill(double shape)
{
    auto&& __result = clipper_shape_get_fill(static_cast<double>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_add_rect(double shape, double x1, double y1, double x2, double y2)
{
    auto&& __result = clipper_shape_add_rect(static_cast<double>(shape), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(x2), static_cast<double>(y2));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_add_circle(double shape, double x, double y, double radius, double segments)
{
    auto&& __result = clipper_shape_add_circle(static_cast<double>(shape), static_cast<double>(x), static_cast<double>(y), static_cast<double>(radius), static_cast<double>(segments));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_add_ellipse(double shape, double x, double y, double radius_x, double radius_y, double segments)
{
    auto&& __result = clipper_shape_add_ellipse(static_cast<double>(shape), static_cast<double>(x), static_cast<double>(y), static_cast<double>(radius_x), static_cast<double>(radius_y), static_cast<double>(segments));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_add_polygon(double shape, double x, double y, double radius, double sides, double angle)
{
    auto&& __result = clipper_shape_add_polygon(static_cast<double>(shape), static_cast<double>(x), static_cast<double>(y), static_cast<double>(radius), static_cast<double>(sides), static_cast<double>(angle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_add_shape(double shape, double from)
{
    auto&& __result = clipper_shape_add_shape(static_cast<double>(shape), static_cast<double>(from));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_boolean(double a, double b, double op)
{
    auto&& __result = clipper_shape_boolean(static_cast<double>(a), static_cast<double>(b), static_cast<double>(op));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_apply(double a, double b, double op)
{
    auto&& __result = clipper_shape_apply(static_cast<double>(a), static_cast<double>(b), static_cast<double>(op));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_union_self(double shape)
{
    auto&& __result = clipper_shape_union_self(static_cast<double>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_intersects(double a, double b)
{
    auto&& __result = clipper_shape_intersects(static_cast<double>(a), static_cast<double>(b));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_offset(double shape, double delta, double join, double end, double miter_limit, double arc_tolerance)
{
    auto&& __result = clipper_shape_offset(static_cast<double>(shape), static_cast<double>(delta), static_cast<double>(join), static_cast<double>(end), static_cast<double>(miter_limit), static_cast<double>(arc_tolerance));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_stroke(double shape, double width, double join, double end, double miter_limit, double arc_tolerance)
{
    auto&& __result = clipper_shape_stroke(static_cast<double>(shape), static_cast<double>(width), static_cast<double>(join), static_cast<double>(end), static_cast<double>(miter_limit), static_cast<double>(arc_tolerance));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_minkowski(double pattern, double path, double difference)
{
    auto&& __result = clipper_shape_minkowski(static_cast<double>(pattern), static_cast<double>(path), static_cast<bool>(difference));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_simplify(double shape, double epsilon)
{
    auto&& __result = clipper_shape_simplify(static_cast<double>(shape), static_cast<double>(epsilon));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_remove_small(double shape, double min_area)
{
    auto&& __result = clipper_shape_remove_small(static_cast<double>(shape), static_cast<double>(min_area));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_rect_clip(double shape, double x1, double y1, double x2, double y2)
{
    auto&& __result = clipper_shape_rect_clip(static_cast<double>(shape), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(x2), static_cast<double>(y2));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_translate(double shape, double dx, double dy)
{
    auto&& __result = clipper_shape_translate(static_cast<double>(shape), static_cast<double>(dx), static_cast<double>(dy));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_scale(double shape, double scale_x, double scale_y, double x, double y)
{
    auto&& __result = clipper_shape_scale(static_cast<double>(shape), static_cast<double>(scale_x), static_cast<double>(scale_y), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_rotate(double shape, double angle, double x, double y)
{
    auto&& __result = clipper_shape_rotate(static_cast<double>(shape), static_cast<double>(angle), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_get_info(double shape, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = clipper_shape_get_info(static_cast<double>(shape));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct ClipperInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__clipper_shape_area(double shape)
{
    auto&& __result = clipper_shape_area(static_cast<double>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_path_count(double shape)
{
    auto&& __result = clipper_shape_path_count(static_cast<double>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_point_count(double shape)
{
    auto&& __result = clipper_shape_point_count(static_cast<double>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_get_bounds(double shape, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = clipper_shape_get_bounds(static_cast<double>(shape));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: Float64[]
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__clipper_shape_contains_point(double shape, double x, double y)
{
    auto&& __result = clipper_shape_contains_point(static_cast<double>(shape), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__clipper_shape_path_area(double shape, double index)
{
    auto&& __result = clipper_shape_path_area(static_cast<double>(shape), static_cast<double>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____clipper_shape_add_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: shape, type: Float64
    double shape = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: count, type: Float64
    double count = gm::wire::codec::readValue<double>(__br);

    // field: number, type: Float64
    double number = gm::wire::codec::readValue<double>(__br);

    // field: open, type: Bool
    bool open = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = __clipper_shape_add_buffer(shape, buffer, offset, count, number, open);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____clipper_hold_paths(double shape, double what, double number)
{
    auto&& __result = __clipper_hold_paths(static_cast<double>(shape), static_cast<double>(what), static_cast<double>(number));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____clipper_hold_triangles(double shape, double number)
{
    auto&& __result = __clipper_hold_triangles(static_cast<double>(shape), static_cast<double>(number));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____clipper_hold_vertices(double shape, double colour, double alpha, double u_scale, double v_scale, double u_offset, double v_offset, double lines)
{
    auto&& __result = __clipper_hold_vertices(static_cast<double>(shape), static_cast<double>(colour), static_cast<double>(alpha), static_cast<double>(u_scale), static_cast<double>(v_scale), static_cast<double>(u_offset), static_cast<double>(v_offset), static_cast<bool>(lines));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____clipper_hold_save(double shape)
{
    auto&& __result = __clipper_hold_save(static_cast<double>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____clipper_held_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __clipper_held_read(destination, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____clipper_shape_load(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __clipper_shape_load(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____clipper_hold_d_boolean(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: op, type: Float64
    double op = gm::wire::codec::readValue<double>(__br);

    // field: fill, type: Float64
    double fill = gm::wire::codec::readValue<double>(__br);

    // field: precision, type: Float64
    double precision = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __clipper_hold_d_boolean(buffer, offset, size, op, fill, precision);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____clipper_hold_d_offset(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: delta, type: Float64
    double delta = gm::wire::codec::readValue<double>(__br);

    // field: join, type: Float64
    double join = gm::wire::codec::readValue<double>(__br);

    // field: end, type: Float64
    double end = gm::wire::codec::readValue<double>(__br);

    // field: miter_limit, type: Float64
    double miter_limit = gm::wire::codec::readValue<double>(__br);

    // field: arc_tolerance, type: Float64
    double arc_tolerance = gm::wire::codec::readValue<double>(__br);

    // field: precision, type: Float64
    double precision = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __clipper_hold_d_offset(buffer, offset, size, delta, join, end, miter_limit, arc_tolerance, precision);
    return static_cast<double>(__result);
}

