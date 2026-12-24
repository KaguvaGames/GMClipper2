// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class ClipperError : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        OutOfMemory = -3,
        BufferTooSmall = -4,
        InvalidData = -5,
        NotPossible = -6
    };

    enum class ClipperOp : std::int32_t
    {
        Intersection = 1,
        Union = 2,
        Difference = 3,
        Xor = 4
    };

    enum class ClipperFill : std::int32_t
    {
        EvenOdd = 0,
        NonZero = 1,
        Positive = 2,
        Negative = 3
    };

    enum class ClipperJoin : std::int32_t
    {
        Square = 0,
        Bevel = 1,
        Round = 2,
        Miter = 3
    };

    enum class ClipperEnd : std::int32_t
    {
        Polygon = 0,
        Joined = 1,
        Butt = 2,
        Square = 3,
        Round = 4
    };

    enum class ClipperNumber : std::int32_t
    {
        F32 = 0,
        F64 = 1,
        S32 = 2
    };

    enum class ClipperPaths : std::int32_t
    {
        Closed = 0,
        Open = 1,
        Polygons = 2
    };

}


namespace gm_structs
{
    struct ClipperInfo;

    struct ClipperInfo
    {
        double paths;
        double open_paths;
        double points;
        double polygons;
        double holes;
        double area;
        double fill;
        std::vector<double> bounds;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::ClipperInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::ClipperInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.paths);
        gm::wire::codec::writeValue(_buf, obj.open_paths);
        gm::wire::codec::writeValue(_buf, obj.points);
        gm::wire::codec::writeValue(_buf, obj.polygons);
        gm::wire::codec::writeValue(_buf, obj.holes);
        gm::wire::codec::writeValue(_buf, obj.area);
        gm::wire::codec::writeValue(_buf, obj.fill);
        gm::wire::codec::writeValue(_buf, obj.bounds);
    }

    template<>
    inline gm_structs::ClipperInfo readValue<gm_structs::ClipperInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::ClipperInfo obj;
        obj.paths = gm::wire::codec::readValue<double>(_buf);
        obj.open_paths = gm::wire::codec::readValue<double>(_buf);
        obj.points = gm::wire::codec::readValue<double>(_buf);
        obj.polygons = gm::wire::codec::readValue<double>(_buf);
        obj.holes = gm::wire::codec::readValue<double>(_buf);
        obj.area = gm::wire::codec::readValue<double>(_buf);
        obj.fill = gm::wire::codec::readValue<double>(_buf);
        obj.bounds = gm::wire::codec::readVector<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::ClipperInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

}

std::string clipper_get_version();
std::string clipper_library_version();
bool clipper_is_ready();
std::int32_t clipper_last_error_code();
std::string clipper_last_error();
std::int32_t clipper_set_scale(double scale);
double clipper_get_scale();
std::int32_t clipper_shape_count();
void clipper_shutdown();
double clipper_shape_create();
std::int32_t clipper_shape_destroy(double shape);
bool clipper_shape_exists(double shape);
double clipper_shape_copy(double shape);
std::int32_t clipper_shape_clear(double shape);
std::int32_t clipper_shape_set_fill(double shape, double fill);
std::int32_t clipper_shape_get_fill(double shape);
std::int32_t clipper_shape_add_rect(double shape, double x1, double y1, double x2, double y2);
std::int32_t clipper_shape_add_circle(double shape, double x, double y, double radius, double segments);
std::int32_t clipper_shape_add_ellipse(double shape, double x, double y, double radius_x, double radius_y, double segments);
std::int32_t clipper_shape_add_polygon(double shape, double x, double y, double radius, double sides, double angle);
std::int32_t clipper_shape_add_shape(double shape, double from);
double clipper_shape_boolean(double a, double b, double op);
std::int32_t clipper_shape_apply(double a, double b, double op);
std::int32_t clipper_shape_union_self(double shape);
bool clipper_shape_intersects(double a, double b);
std::int32_t clipper_shape_offset(double shape, double delta, double join, double end, double miter_limit, double arc_tolerance);
double clipper_shape_stroke(double shape, double width, double join, double end, double miter_limit, double arc_tolerance);
double clipper_shape_minkowski(double pattern, double path, bool difference);
std::int32_t clipper_shape_simplify(double shape, double epsilon);
std::int32_t clipper_shape_remove_small(double shape, double min_area);
std::int32_t clipper_shape_rect_clip(double shape, double x1, double y1, double x2, double y2);
std::int32_t clipper_shape_translate(double shape, double dx, double dy);
std::int32_t clipper_shape_scale(double shape, double scale_x, double scale_y, double x, double y);
std::int32_t clipper_shape_rotate(double shape, double angle, double x, double y);
std::optional<gm_structs::ClipperInfo> clipper_shape_get_info(double shape);
double clipper_shape_area(double shape);
std::int32_t clipper_shape_path_count(double shape);
std::int32_t clipper_shape_point_count(double shape);
std::vector<double> clipper_shape_get_bounds(double shape);
bool clipper_shape_contains_point(double shape, double x, double y);
double clipper_shape_path_area(double shape, double index);
std::int32_t __clipper_shape_add_buffer(double shape, gm::wire::GMBuffer buffer, double offset, double count, double number, bool open);
double __clipper_hold_paths(double shape, double what, double number);
double __clipper_hold_triangles(double shape, double number);
double __clipper_hold_vertices(double shape, double colour, double alpha, double u_scale, double v_scale, double u_offset, double v_offset, bool lines);
double __clipper_hold_save(double shape);
std::int32_t __clipper_held_read(gm::wire::GMBuffer destination, double offset);
double __clipper_shape_load(gm::wire::GMBuffer buffer, double offset, double size);
double __clipper_hold_d_boolean(gm::wire::GMBuffer buffer, double offset, double size, double op, double fill, double precision);
double __clipper_hold_d_offset(gm::wire::GMBuffer buffer, double offset, double size, double delta, double join, double end, double miter_limit, double arc_tolerance, double precision);
