// GMClipper2 extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in src/core.
#include "GMClipper2_native.h"

#include "cl_math.h"
#include "cl_shape.h"
#include "web.h"

#include <cmath>
#include <cstring>
#include <map>
#include <new>
#include <stdexcept>

using namespace gmclip;
using gm::wire::GMBuffer;

#define GMCLIPPER2_VERSION "1.0.0"
#define CLIPPER2_LIBRARY_VERSION "2.0.1"

namespace
{

// Only the game's thread touches these
int gErrorCode = Ok;
std::string gError;
std::map<double, Shape> gShapes;
double gNext = 1;
std::vector<unsigned char> gHeld;

int bad(int code, std::string message)
{
    gErrorCode = code;
    gError = std::move(message);
    return code;
}
int bad(const Fail& f) { return bad(f.code, f.message); }
int good(int value = Ok)
{
    gErrorCode = Ok;
    gError.clear();
    return value;
}
double good(double value)
{
    good();
    return value;
}
int result(bool ok, const Fail& f) { return ok ? good() : bad(f); }

// Runs f; memory that runs out becomes an error
template <typename F> double careful(F&& f)
{
#if defined(__cpp_exceptions) || defined(_CPPUNWIND)
    try
    {
        return static_cast<double>(f());
    }
    catch (const std::bad_alloc&)
    {
        return bad(OutOfMemory, "not enough memory");
    }
    catch (const std::length_error&)
    {
        return bad(OutOfMemory, "not enough memory");
    }
    catch (const std::exception& e)
    {
        return bad(NotPossible, std::string("Clipper2: ") + e.what());
    }
#else
    return static_cast<double>(f());
#endif
}
template <typename F> std::int32_t careful32(F&& f) { return static_cast<std::int32_t>(careful(std::forward<F>(f))); }

int whole(double v) { return v >= -2147483647.0 && v <= 2147483647.0 ? static_cast<int>(v) : -2147483647; }

Shape* shapeOf(double v)
{
    const auto it = gShapes.find(v);
    if (it != gShapes.end())
        return &it->second;
    bad(InvalidHandle, "no such shape");
    return nullptr;
}
double keep(Shape&& s)
{
    const double id = gNext++;
    gShapes[id] = std::move(s);
    return good(id);
}
bool opOk(double op) { return op == 1 || op == 2 || op == 3 || op == 4 || bad(InvalidArgument, "op must be a value of ClipperOp") == Ok; }
bool numberOk(double n) { return n == 0 || n == 1 || n == 2 || bad(InvalidArgument, "the number type must be a value of ClipperNumber") == Ok; }

struct Range
{
    unsigned char* p = nullptr;
    std::size_t n = 0;
};
// `size` bytes of a buffer from `offset`; size < 0 = to its end
bool rangeOf(const GMBuffer& b, double offset, double size, Range& r, const char* what)
{
    const auto total = static_cast<double>(b.length());
    if (!(offset >= 0) || offset > total || size != size)
        return bad(InvalidArgument, std::string("the offset is outside the buffer of the ") + what) == Ok;
    const double n = size < 0 ? total - offset : size;
    if (n > total - offset)
        return bad(BufferTooSmall, std::string("the buffer of the ") + what + " ends too early: it has " + std::to_string(static_cast<std::uint64_t>(b.length())) + " bytes") == Ok;
    r.p = reinterpret_cast<unsigned char*>(const_cast<std::byte*>(reinterpret_cast<const std::byte*>(b.data()))) + static_cast<std::size_t>(offset);
    r.n = static_cast<std::size_t>(n);
    return true;
}

double held() { return good(static_cast<double>(gHeld.size())); }

} // namespace

// =====================================================================================================================
// General
// =====================================================================================================================

std::string clipper_get_version() { return "GMClipper2 " GMCLIPPER2_VERSION; }
std::string clipper_library_version() { return CLIPPER2_LIBRARY_VERSION; }
bool clipper_is_ready() { return true; }
std::int32_t clipper_last_error_code() { return gErrorCode; }
std::string clipper_last_error() { return gError; }

std::int32_t clipper_set_scale(double scale_)
{
    if (!gShapes.empty())
        return bad(NotPossible, "the scale can only change while no shape exists (" + std::to_string(gShapes.size()) + " exist)");
    Fail f;
    return result(setScale(scale_, f), f);
}
double clipper_get_scale() { return good(scale()); }
std::int32_t clipper_shape_count() { return static_cast<std::int32_t>(gShapes.size()); }

void clipper_shutdown()
{
    gShapes.clear();
    std::vector<unsigned char>().swap(gHeld);
    good();
}

// =====================================================================================================================
// Shapes
// =====================================================================================================================

double clipper_shape_create()
{
    return careful([] { return keep(Shape()); });
}

std::int32_t clipper_shape_destroy(double shape)
{
    if (!shapeOf(shape))
        return gErrorCode;
    gShapes.erase(shape);
    return good();
}

bool clipper_shape_exists(double shape)
{
    good();
    return gShapes.count(shape) != 0;
}

double clipper_shape_copy(double shape)
{
    return careful([&] {
        const Shape* s = shapeOf(shape);
        return s ? keep(Shape(*s)) : static_cast<double>(gErrorCode);
    });
}

std::int32_t clipper_shape_clear(double shape)
{
    Shape* s = shapeOf(shape);
    if (!s)
        return gErrorCode;
    const int fill = s->fill;
    *s = Shape();
    s->fill = fill;
    return good();
}

std::int32_t clipper_shape_set_fill(double shape, double fill)
{
    Shape* s = shapeOf(shape);
    if (!s)
        return gErrorCode;
    if (fill != 0 && fill != 1 && fill != 2 && fill != 3)
        return bad(InvalidArgument, "the fill must be a value of ClipperFill");
    if (whole(fill) != s->fill)
    {
        s->fill = whole(fill);
        s->simple = s->closed.empty();
    }
    return good();
}

std::int32_t clipper_shape_get_fill(double shape)
{
    const Shape* s = shapeOf(shape);
    return s ? good(s->fill) : gErrorCode;
}

std::int32_t clipper_shape_add_rect(double shape, double x1, double y1, double x2, double y2)
{
    return careful32([&] {
        Shape* s = shapeOf(shape);
        Fail f;
        return s ? result(addRect(*s, x1, y1, x2, y2, f), f) : gErrorCode;
    });
}

std::int32_t clipper_shape_add_circle(double shape, double x, double y, double radius, double segments)
{
    return clipper_shape_add_ellipse(shape, x, y, radius, radius, segments);
}

std::int32_t clipper_shape_add_ellipse(double shape, double x, double y, double radius_x, double radius_y, double segments)
{
    return careful32([&] {
        Shape* s = shapeOf(shape);
        Fail f;
        if (!s)
            return gErrorCode;
        if (!(segments >= 0 && segments <= 100000))
            return bad(InvalidArgument, "segments must be 0 (automatic) to 100000");
        return result(addEllipse(*s, x, y, radius_x, radius_y, whole(segments), f), f);
    });
}

std::int32_t clipper_shape_add_polygon(double shape, double x, double y, double radius, double sides, double angle)
{
    return careful32([&] {
        Shape* s = shapeOf(shape);
        Fail f;
        if (!s)
            return gErrorCode;
        if (!(sides >= 3 && sides <= 1000))
            return bad(InvalidArgument, "sides must be 3 to 1000");
        return result(addPolygon(*s, x, y, radius, whole(sides), angle, f), f);
    });
}

std::int32_t clipper_shape_add_shape(double shape, double from)
{
    return careful32([&] {
        Shape* s = shapeOf(shape);
        const Shape* o = s ? shapeOf(from) : nullptr;
        Fail f;
        if (!o)
            return gErrorCode;
        const Shape copy = *o; // it may be the shape itself
        return result(addShape(*s, copy, f), f);
    });
}

// =====================================================================================================================
// Combining
// =====================================================================================================================

double clipper_shape_boolean(double a, double b, double op)
{
    return careful([&] {
        const Shape* sa = shapeOf(a);
        const Shape* sb = sa ? shapeOf(b) : nullptr;
        if (!sb || !opOk(op))
            return static_cast<double>(gErrorCode);
        return keep(boolean(*sa, *sb, whole(op)));
    });
}

std::int32_t clipper_shape_apply(double a, double b, double op)
{
    return careful32([&] {
        Shape* sa = shapeOf(a);
        const Shape* sb = sa ? shapeOf(b) : nullptr;
        if (!sb || !opOk(op))
            return gErrorCode;
        Shape r = boolean(*sa, *sb, whole(op));
        r.fill = sa->fill;
        *sa = std::move(r);
        return good();
    });
}

std::int32_t clipper_shape_union_self(double shape)
{
    return careful32([&] {
        Shape* s = shapeOf(shape);
        if (!s)
            return gErrorCode;
        makeSimple(*s);
        return good();
    });
}

bool clipper_shape_intersects(double a, double b)
{
    return careful([&] {
               const Shape* sa = shapeOf(a);
               const Shape* sb = sa ? shapeOf(b) : nullptr;
               if (!sb)
                   return 0;
               const bool r = intersects(*sa, *sb);
               good();
               return r ? 1 : 0;
           }) > 0;
}

// =====================================================================================================================
// Changing
// =====================================================================================================================

std::int32_t clipper_shape_offset(double shape, double delta, double join, double end, double miter_limit, double arc_tolerance)
{
    return careful32([&] {
        Shape* s = shapeOf(shape);
        Fail f;
        if (!s)
            return gErrorCode;
        Shape copy = *s; // a failure changes nothing
        if (!offset(copy, delta, whole(join), whole(end), miter_limit, arc_tolerance, f))
            return bad(f);
        *s = std::move(copy);
        return good();
    });
}

double clipper_shape_stroke(double shape, double width, double join, double end, double miter_limit, double arc_tolerance)
{
    return careful([&] {
        const Shape* s = shapeOf(shape);
        Shape out;
        Fail f;
        if (!s)
            return static_cast<double>(gErrorCode);
        return stroke(*s, width, whole(join), whole(end), miter_limit, arc_tolerance, out, f) ? keep(std::move(out)) : static_cast<double>(bad(f));
    });
}

double clipper_shape_minkowski(double pattern, double path, bool difference)
{
    return careful([&] {
        const Shape* a = shapeOf(pattern);
        const Shape* b = a ? shapeOf(path) : nullptr;
        Shape out;
        Fail f;
        if (!b)
            return static_cast<double>(gErrorCode);
        return minkowski(*a, *b, difference, out, f) ? keep(std::move(out)) : static_cast<double>(bad(f));
    });
}

std::int32_t clipper_shape_simplify(double shape, double epsilon)
{
    return careful32([&] {
        Shape* s = shapeOf(shape);
        Fail f;
        return s ? result(simplify(*s, epsilon, f), f) : gErrorCode;
    });
}

std::int32_t clipper_shape_remove_small(double shape, double min_area)
{
    return careful32([&] {
        Shape* s = shapeOf(shape);
        if (!s)
            return gErrorCode;
        if (!(min_area >= 0))
            return bad(InvalidArgument, "the area must be 0 or more");
        return good(removeSmall(*s, min_area));
    });
}

std::int32_t clipper_shape_rect_clip(double shape, double x1, double y1, double x2, double y2)
{
    return careful32([&] {
        Shape* s = shapeOf(shape);
        Fail f;
        return s ? result(rectClip(*s, x1, y1, x2, y2, f), f) : gErrorCode;
    });
}

std::int32_t clipper_shape_translate(double shape, double dx, double dy)
{
    Shape* s = shapeOf(shape);
    Fail f;
    return s ? result(translate(*s, dx, dy, f), f) : gErrorCode;
}

std::int32_t clipper_shape_scale(double shape, double scale_x, double scale_y, double x, double y)
{
    Shape* s = shapeOf(shape);
    Fail f;
    return s ? result(transform(*s, scale_x, 0, 0, scale_y, x, y, f), f) : gErrorCode;
}

std::int32_t clipper_shape_rotate(double shape, double angle, double x, double y)
{
    Shape* s = shapeOf(shape);
    Fail f;
    if (!s)
        return gErrorCode;
    if (!(std::fabs(angle) <= 1e6))
        return bad(InvalidArgument, "the angle must be a number");
    // counter-clockwise on the screen (y grows downwards), like image_angle
    const double r = angle * kPi / 180, c = det_cos(r), n = det_sin(r);
    return result(transform(*s, c, n, -n, c, x, y, f), f);
}

// =====================================================================================================================
// Asking
// =====================================================================================================================

std::optional<gm_structs::ClipperInfo> clipper_shape_get_info(double shape)
{
    const Shape* s = shapeOf(shape);
    if (!s)
        return std::nullopt;
    gm_structs::ClipperInfo r;
    const std::vector<Polygon> polys = polygonsOf(*s);
    double holes = 0;
    for (const Polygon& g : polys)
        holes += static_cast<double>(g.holes.size());
    r.paths = static_cast<double>(s->closed.size());
    r.open_paths = static_cast<double>(s->open.size());
    r.points = static_cast<double>(s->points());
    r.polygons = static_cast<double>(polys.size());
    r.holes = holes;
    r.area = area(*s);
    r.fill = s->fill;
    double b[4];
    bounds(*s, b);
    r.bounds.assign(b, b + 4);
    good();
    return r;
}

double clipper_shape_area(double shape)
{
    const Shape* s = shapeOf(shape);
    return s ? good(area(*s)) : 0;
}

std::int32_t clipper_shape_path_count(double shape)
{
    const Shape* s = shapeOf(shape);
    return s ? good(static_cast<int>(s->closed.size())) : gErrorCode;
}

std::int32_t clipper_shape_point_count(double shape)
{
    const Shape* s = shapeOf(shape);
    return s ? good(static_cast<int>(s->points())) : gErrorCode;
}

std::vector<double> clipper_shape_get_bounds(double shape)
{
    const Shape* s = shapeOf(shape);
    if (!s)
        return {};
    double b[4];
    bounds(*s, b);
    good();
    return std::vector<double>(b, b + 4);
}

bool clipper_shape_contains_point(double shape, double x, double y)
{
    const Shape* s = shapeOf(shape);
    if (!s)
        return false;
    good();
    return contains(*s, x, y);
}

double clipper_shape_path_area(double shape, double index)
{
    const Shape* s = shapeOf(shape);
    if (!s)
        return 0;
    if (!(index >= 0 && index < static_cast<double>(s->closed.size())))
        return bad(InvalidArgument, "the shape has no closed path of that number: it has " + std::to_string(s->closed.size())), 0;
    return good(pathArea(s->closed[static_cast<std::size_t>(index)]));
}

// =====================================================================================================================
// For GMClipper2_Tools
// =====================================================================================================================

std::int32_t __clipper_shape_add_buffer(double shape, GMBuffer buffer, double offset, double count, double number, bool open)
{
    return careful32([&] {
        Shape* s = shapeOf(shape);
        Range r;
        Fail f;
        if (!s || !numberOk(number) || !rangeOf(buffer, offset, -1, r, "points"))
            return gErrorCode;
        const std::size_t size = number == 1 ? 16 : 8;
        if (!(count == count) || count > static_cast<double>(kMostPoints))
            return bad(InvalidArgument, "impossible count of points");
        const std::size_t n = count < 0 ? r.n / size : static_cast<std::size_t>(count);
        webReading(r.p, std::min(r.n, n * size));
        return result(readPath(r.p, r.n, whole(number), open, *s, n, f), f);
    });
}

double __clipper_hold_paths(double shape, double what, double number)
{
    return careful([&]() -> double {
        gHeld.clear();
        const Shape* s = shapeOf(shape);
        if (!s || !numberOk(number))
            return gErrorCode;
        if (what == 0)
            writePaths(s->closed, whole(number), gHeld);
        else if (what == 1)
            writePaths(s->open, whole(number), gHeld);
        else if (what == 2)
            writePolygons(polygonsOf(*s), whole(number), gHeld);
        else
            return bad(InvalidArgument, "what must be a value of ClipperPaths");
        return held();
    });
}

double __clipper_hold_triangles(double shape, double number)
{
    return careful([&]() -> double {
        gHeld.clear();
        const Shape* s = shapeOf(shape);
        if (!s || !numberOk(number))
            return gErrorCode;
        std::vector<C2::Point64> corners;
        triangulate(*s, corners);
        writeTriangles(corners, whole(number), gHeld);
        return held();
    });
}

double __clipper_hold_vertices(double shape, double colour, double alpha, double u_scale, double v_scale, double u_offset, double v_offset, bool lines)
{
    return careful([&]() -> double {
        gHeld.clear();
        const Shape* s = shapeOf(shape);
        if (!s)
            return gErrorCode;
        if (!(colour >= 0 && colour <= 16777215) || !(alpha >= 0 && alpha <= 1))
            return bad(InvalidArgument, "the colour must be a GameMaker colour, alpha 0 to 1");
        for (const double v : {u_scale, v_scale, u_offset, v_offset})
            if (!(std::fabs(v) <= 1e9))
                return bad(InvalidArgument, "the texture factors must be numbers");
        const std::uint32_t abgr = static_cast<std::uint32_t>(round_i64(alpha * 255)) << 24 | static_cast<std::uint32_t>(colour);
        writeVertices(*s, abgr, u_scale, v_scale, u_offset, v_offset, lines, gHeld);
        return held();
    });
}

double __clipper_hold_save(double shape)
{
    return careful([&]() -> double {
        gHeld.clear();
        const Shape* s = shapeOf(shape);
        if (!s)
            return gErrorCode;
        save(*s, gHeld);
        return held();
    });
}

std::int32_t __clipper_held_read(GMBuffer destination, double offset)
{
    Range r;
    if (!rangeOf(destination, offset, static_cast<double>(gHeld.size()), r, "result"))
        return gErrorCode;
    if (!gHeld.empty())
        std::memcpy(r.p, gHeld.data(), gHeld.size());
    webWritten(r.p, r.n);
    if (gHeld.capacity() > (4u << 20)) // a little is kept for the next call: new memory is slow
        std::vector<unsigned char>().swap(gHeld);
    else
        gHeld.clear();
    return good();
}

double __clipper_shape_load(GMBuffer buffer, double offset, double size)
{
    return careful([&]() -> double {
        Range r;
        Shape s;
        Fail f;
        if (!rangeOf(buffer, offset, size, r, "saved shape"))
            return gErrorCode;
        webReading(r.p, r.n);
        return load(r.p, r.n, s, f) ? keep(std::move(s)) : bad(f);
    });
}

double __clipper_hold_d_boolean(GMBuffer buffer, double offset, double size, double op, double fill, double precision)
{
    return careful([&]() -> double {
        gHeld.clear();
        Range r;
        Fail f;
        if (!rangeOf(buffer, offset, size, r, "paths"))
            return gErrorCode;
        webReading(r.p, r.n);
        if (!doubleBoolean(r.p, r.n, whole(op), whole(fill), precision == std::floor(precision) ? whole(precision) : -1, gHeld, f))
            return bad(f);
        return held();
    });
}

double __clipper_hold_d_offset(GMBuffer buffer, double offset, double size, double delta, double join, double end, double miter_limit, double arc_tolerance, double precision)
{
    return careful([&]() -> double {
        gHeld.clear();
        Range r;
        Fail f;
        if (!rangeOf(buffer, offset, size, r, "paths"))
            return gErrorCode;
        webReading(r.p, r.n);
        if (!doubleOffset(r.p, r.n, delta, whole(join), whole(end), miter_limit, arc_tolerance, precision == std::floor(precision) ? whole(precision) : -1, gHeld, f))
            return bad(f);
        return held();
    });
}
