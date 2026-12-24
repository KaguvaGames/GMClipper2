// GMClipper2 core: see cl_shape.h
#include "cl_shape.h"

#include "cl_math.h"
#include "earcut.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>

namespace gmclip
{

namespace
{

double gScale = 1000;

// ------------------------------------------------------------------------------------------------------------- bytes

void putU32(std::vector<unsigned char>& o, std::uint32_t v)
{
    for (int k = 0; k < 4; k++)
        o.push_back(static_cast<unsigned char>(v >> (8 * k) & 255));
}
void putU64(std::vector<unsigned char>& o, std::uint64_t v)
{
    for (int k = 0; k < 8; k++)
        o.push_back(static_cast<unsigned char>(v >> (8 * k) & 255));
}
void putF64(std::vector<unsigned char>& o, double v)
{
    std::uint64_t u;
    std::memcpy(&u, &v, 8);
    putU64(o, u);
}
void putF32(std::vector<unsigned char>& o, float v)
{
    std::uint32_t u;
    std::memcpy(&u, &v, 4);
    putU32(o, u);
}
// One coordinate in pixels, as ClipperNumber
void putNumber(std::vector<unsigned char>& o, double px, int number)
{
    if (number == 0)
        putF32(o, static_cast<float>(px));
    else if (number == 1)
        putF64(o, px);
    else
    {
        const std::int64_t r = round_i64(px);
        putU32(o, static_cast<std::uint32_t>(static_cast<std::int32_t>(std::max<std::int64_t>(-2147483647, std::min<std::int64_t>(2147483647, r)))));
    }
}

struct Reader
{
    const unsigned char* p;
    std::size_t n, at = 0;
    bool ok = true;
    bool need(std::size_t k)
    {
        if (!ok || n - at < k)
            ok = false;
        return ok;
    }
    std::uint32_t u32()
    {
        if (!need(4))
            return 0;
        std::uint32_t v = 0;
        for (int k = 0; k < 4; k++)
            v |= static_cast<std::uint32_t>(p[at + k]) << (8 * k);
        at += 4;
        return v;
    }
    std::uint64_t u64()
    {
        if (!need(8))
            return 0;
        std::uint64_t v = 0;
        for (int k = 0; k < 8; k++)
            v |= static_cast<std::uint64_t>(p[at + k]) << (8 * k);
        at += 8;
        return v;
    }
    double f64()
    {
        const std::uint64_t u = u64();
        double v;
        std::memcpy(&v, &u, 8);
        return v;
    }
    double number(int kind)
    {
        if (kind == 1)
            return f64();
        const std::uint32_t u = u32();
        if (kind == 2)
            return static_cast<double>(static_cast<std::int32_t>(u));
        float v;
        std::memcpy(&v, &u, 4);
        return static_cast<double>(v);
    }
};

std::uint32_t crc32(const unsigned char* p, std::size_t n)
{
    std::uint32_t c = 0xFFFFFFFFu;
    for (std::size_t i = 0; i < n; i++)
    {
        c ^= p[i];
        for (int k = 0; k < 8; k++)
            c = (c >> 1) ^ (0xEDB88320u & (0u - (c & 1u)));
    }
    return ~c;
}

// ------------------------------------------------------------------------------------------------------------- paths

C2::Rect64 boundsOf(const C2::Paths64& a, const C2::Paths64& b, bool& any)
{
    C2::Rect64 r(INT64_MAX, INT64_MAX, INT64_MIN, INT64_MIN);
    any = false;
    for (const C2::Paths64* ps : {&a, &b})
        for (const C2::Path64& p : *ps)
            for (const C2::Point64& q : p)
            {
                any = true;
                r.left = std::min(r.left, q.x);
                r.top = std::min(r.top, q.y);
                r.right = std::max(r.right, q.x);
                r.bottom = std::max(r.bottom, q.y);
            }
    return any ? r : C2::Rect64(0, 0, 0, 0);
}

C2::JoinType joinOf(int j) { return static_cast<C2::JoinType>(std::max(0, std::min(3, j))); }
C2::EndType endOf(int e) { return static_cast<C2::EndType>(std::max(0, std::min(4, e))); }

// Removes paths with fewer than 3 (closed) or 2 (open) points
void tidy(C2::Paths64& ps, std::size_t least)
{
    ps.erase(std::remove_if(ps.begin(), ps.end(), [least](const C2::Path64& p) { return p.size() < least; }), ps.end());
}

// Winding number of the point for one closed path, and whether it lies on an edge
int winding(const C2::Path64& p, const C2::Point64& q, bool& on)
{
    int w = 0;
    const std::size_t n = p.size();
    for (std::size_t i = 0; i < n; i++)
    {
        const C2::Point64& a = p[i];
        const C2::Point64& b = p[(i + 1) % n];
        const double cross = static_cast<double>(b.x - a.x) * static_cast<double>(q.y - a.y) - static_cast<double>(q.x - a.x) * static_cast<double>(b.y - a.y);
        if (cross == 0 && q.x >= std::min(a.x, b.x) && q.x <= std::max(a.x, b.x) && q.y >= std::min(a.y, b.y) && q.y <= std::max(a.y, b.y))
            on = true;
        if (a.y <= q.y)
        {
            if (b.y > q.y && cross > 0)
                w++;
        }
        else if (b.y <= q.y && cross < 0)
            w--;
    }
    return w;
}

void flatten(const C2::PolyPath64& node, std::vector<Polygon>& out, int depth)
{
    // node is an outer path: its children are holes, and their children outer paths again
    if (depth > 10000)
        return; // impossible in a valid tree: a limit for safety
    Polygon g;
    g.outer = node.Polygon();
    for (const auto& hole : node)
        g.holes.push_back(hole->Polygon());
    out.push_back(std::move(g));
    for (const auto& hole : node)
        for (const auto& island : *hole)
            flatten(*island, out, depth + 1);
}

bool readPaths(Reader& r, C2::PathsD& out, Fail& f)
{
    const std::uint32_t count = r.u32();
    if (!r.ok || count > kMostPoints)
        return f.set(InvalidData, "the paths in the buffer end too early, or have impossible counts");
    std::size_t total = 0;
    for (std::uint32_t i = 0; i < count && r.ok; i++)
    {
        const std::uint32_t points = r.u32();
        total += points;
        if (!r.ok || total > kMostPoints || points > (r.n - r.at) / 16)
            return f.set(InvalidData, "the paths in the buffer end too early, or have impossible counts");
        C2::PathD p;
        p.reserve(points);
        for (std::uint32_t k = 0; k < points; k++)
        {
            const double x = r.f64(), y = r.f64();
            if (!(std::fabs(x) <= 1e12 && std::fabs(y) <= 1e12))
                return f.set(InvalidArgument, "a coordinate is not a number, or beyond 1e12");
            p.emplace_back(x, y);
        }
        out.push_back(std::move(p));
    }
    return r.ok || f.set(InvalidData, "the paths in the buffer end too early");
}

void writeD(const C2::PathsD& paths, std::vector<unsigned char>& out)
{
    putU32(out, static_cast<std::uint32_t>(paths.size()));
    for (const C2::PathD& p : paths)
    {
        putU32(out, static_cast<std::uint32_t>(p.size()));
        for (const C2::PointD& q : p)
        {
            putF64(out, q.x);
            putF64(out, q.y);
        }
    }
}

bool precisionOk(int precision, const C2::PathsD& a, const C2::PathsD& b, Fail& f)
{
    if (precision < 0 || precision > 8)
        return f.set(InvalidArgument, "the precision must be 0 to 8 decimal places");
    double most = 0;
    for (const C2::PathsD* ps : {&a, &b})
        for (const C2::PathD& p : *ps)
            for (const C2::PointD& q : p)
                most = std::max(most, std::max(std::fabs(q.x), std::fabs(q.y)));
    double s = 1;
    for (int i = 0; i < precision; i++)
        s *= 10;
    if (most * s > kMostCoord)
        return f.set(NotPossible, "a coordinate is too large for this precision");
    return true;
}

} // namespace

// =====================================================================================================================

double scale() { return gScale; }
bool setScale(double s, Fail& f)
{
    if (!(s >= 1 && s <= 1000000))
        return f.set(InvalidArgument, "the scale must be 1 to 1000000");
    gScale = s;
    return true;
}

std::size_t Shape::points() const
{
    std::size_t n = 0;
    for (const C2::Paths64* ps : {&closed, &open})
        for (const C2::Path64& p : *ps)
            n += p.size();
    return n;
}

bool toSteps(double px, std::int64_t& v, Fail& f)
{
    const double s = px * gScale;
    if (!(std::fabs(s) <= kMostCoord))
        return f.set(NotPossible, "a coordinate is not a number, or too large for the scale (at most 4e15 / scale)");
    v = round_i64(s);
    return true;
}

bool addPath(Shape& s, C2::Path64&& p, bool open, Fail& f)
{
    if (s.points() + p.size() > kMostPoints)
        return f.set(NotPossible, "a shape holds at most 67,108,864 points");
    if (p.size() < (open ? 2u : 3u))
        return true; // nothing to add: no error, a degenerate path just has no area
    if (open)
        s.open.push_back(std::move(p));
    else
    {
        s.closed.push_back(std::move(p));
        s.simple = false;
    }
    return true;
}

bool addRect(Shape& s, double x1, double y1, double x2, double y2, Fail& f)
{
    std::int64_t a, b, c, d;
    if (!toSteps(std::min(x1, x2), a, f) || !toSteps(std::min(y1, y2), b, f) || !toSteps(std::max(x1, x2), c, f) || !toSteps(std::max(y1, y2), d, f))
        return false;
    // positive in Clipper2's terms (clockwise on a screen whose y grows downwards), like the outer paths of results
    return addPath(s, C2::Path64{{a, b}, {c, b}, {c, d}, {a, d}}, false, f);
}

bool addEllipse(Shape& s, double x, double y, double rx, double ry, int segments, Fail& f)
{
    if (!(rx >= 0 && ry >= 0) || segments < 0 || segments > 100000)
        return f.set(InvalidArgument, "radii must be 0 or more, and segments 0 (automatic) to 100000");
    std::int64_t t;
    if (!toSteps(x - rx, t, f) || !toSteps(x + rx, t, f) || !toSteps(y - ry, t, f) || !toSteps(y + ry, t, f))
        return false;
    int n = segments;
    const double r = std::max(rx, ry);
    if (n == 0)
    {
        // error of at most 1/4 pixel: n = pi / acos(1 - 0.25 / r)
        n = r <= 0.25 ? 4 : static_cast<int>(std::ceil(kPi / det_acos(1 - 0.25 / r)));
        n = std::max(8, std::min(4096, n));
    }
    n = std::max(3, n);
    C2::Path64 p;
    p.reserve(static_cast<std::size_t>(n));
    for (int i = 0; i < n; i++)
    {
        const double a = 2 * kPi * i / n;
        std::int64_t px, py;
        toSteps(x + rx * det_cos(a), px, f);
        toSteps(y + ry * det_sin(a), py, f);
        p.emplace_back(px, py);
    }
    return addPath(s, std::move(p), false, f);
}

bool addPolygon(Shape& s, double x, double y, double r, int sides, double angle, Fail& f)
{
    if (!(r >= 0) || sides < 3 || sides > 1000 || !(std::fabs(angle) <= 1e6))
        return f.set(InvalidArgument, "the radius must be 0 or more, sides 3 to 1000");
    std::int64_t t;
    if (!toSteps(x - r, t, f) || !toSteps(x + r, t, f) || !toSteps(y - r, t, f) || !toSteps(y + r, t, f))
        return false;
    C2::Path64 p;
    for (int i = 0; i < sides; i++)
    {
        // GameMaker's angles: counter-clockwise on the screen. Going backwards through them gives the positive direction
        const double a = (angle - 360.0 * i / sides) * kPi / 180;
        std::int64_t px, py;
        toSteps(x + r * det_cos(a), px, f);
        toSteps(y - r * det_sin(a), py, f);
        p.emplace_back(px, py);
    }
    return addPath(s, std::move(p), false, f);
}

bool addShape(Shape& s, const Shape& other, Fail& f)
{
    if (s.points() + other.points() > kMostPoints)
        return f.set(NotPossible, "a shape holds at most 67,108,864 points");
    if (!other.closed.empty())
    {
        // other's own fill rule must survive: make it simple first when the rules differ
        const C2::Paths64 add = other.fill == s.fill || other.simple ? other.closed : simpleOf(other);
        s.closed.insert(s.closed.end(), add.begin(), add.end());
        s.simple = false;
    }
    s.open.insert(s.open.end(), other.open.begin(), other.open.end());
    return true;
}

C2::Paths64 simpleOf(const Shape& s)
{
    if (s.simple || s.closed.empty())
        return s.closed;
    return C2::Union(s.closed, static_cast<C2::FillRule>(s.fill));
}

void makeSimple(Shape& s)
{
    if (!s.simple)
        s.closed = simpleOf(s);
    s.simple = true;
}

Shape boolean(const Shape& a, const Shape& b, int op)
{
    Shape out;
    C2::Clipper64 c;
    c.AddSubject(simpleOf(a));
    if (!a.open.empty())
        c.AddOpenSubject(a.open);
    c.AddClip(simpleOf(b));
    c.Execute(static_cast<C2::ClipType>(op), C2::FillRule::NonZero, out.closed, out.open);
    tidy(out.closed, 3);
    tidy(out.open, 2);
    return out;
}

bool intersects(const Shape& a, const Shape& b)
{
    if (a.closed.empty() || b.closed.empty())
        return false;
    bool ia, ib;
    const C2::Rect64 ra = boundsOf(a.closed, C2::Paths64(), ia), rb = boundsOf(b.closed, C2::Paths64(), ib);
    if (ra.right <= rb.left || rb.right <= ra.left || ra.bottom <= rb.top || rb.bottom <= ra.top)
        return false;
    const C2::Paths64 both = C2::Intersect(simpleOf(a), simpleOf(b), C2::FillRule::NonZero);
    return std::fabs(C2::Area(both)) > 0;
}

bool offset(Shape& s, double delta, int join, int end, double miterLimit, double arcTolerance, Fail& f)
{
    if (!(std::fabs(delta) * gScale <= kMostCoord) || join < 0 || join > 3 || end < 0 || end > 4 || !(miterLimit >= 1 && miterLimit <= 100) ||
        !(arcTolerance >= 0 && arcTolerance <= 1e6))
        return f.set(InvalidArgument, "delta must be a number, join a ClipperJoin, end a ClipperEnd, miter limit 1 to 100, arc tolerance 0 or more");
    makeSimple(s);
    if (delta == 0 && s.open.empty())
        return true;
    C2::ClipperOffset co(miterLimit, arcTolerance * gScale);
    if (!s.closed.empty())
        co.AddPaths(s.closed, joinOf(join), C2::EndType::Polygon);
    if (!s.open.empty() && delta > 0)
        co.AddPaths(s.open, joinOf(join), endOf(end));
    C2::Paths64 out;
    co.Execute(delta * gScale, out);
    if (co.ErrorCode())
        return f.set(NotPossible, "Clipper2 could not offset this shape (error " + std::to_string(co.ErrorCode()) + ")");
    tidy(out, 3);
    s.closed = std::move(out);
    s.open.clear();
    s.simple = true;
    return true;
}

bool stroke(const Shape& s, double width, int join, int end, double miterLimit, double arcTolerance, Shape& out, Fail& f)
{
    if (!(width >= 0 && width * gScale <= kMostCoord) || join < 0 || join > 3 || end < 0 || end > 4 || !(miterLimit >= 1 && miterLimit <= 100) ||
        !(arcTolerance >= 0 && arcTolerance <= 1e6))
        return f.set(InvalidArgument, "width must be 0 or more, join a ClipperJoin, end a ClipperEnd, miter limit 1 to 100, arc tolerance 0 or more");
    out = Shape();
    if (width == 0)
        return true;
    C2::ClipperOffset co(miterLimit, arcTolerance * gScale);
    const C2::Paths64 closed = simpleOf(s);
    if (!closed.empty())
        co.AddPaths(closed, joinOf(join), C2::EndType::Joined);
    if (!s.open.empty())
        co.AddPaths(s.open, joinOf(join), end == 0 ? C2::EndType::Joined : endOf(end));
    co.Execute(width / 2 * gScale, out.closed);
    if (co.ErrorCode())
        return f.set(NotPossible, "Clipper2 could not stroke this shape (error " + std::to_string(co.ErrorCode()) + ")");
    // rings of neighbouring paths may overlap: one union makes it simple
    out.closed = C2::Union(out.closed, C2::FillRule::NonZero);
    tidy(out.closed, 3);
    return true;
}

bool minkowski(const Shape& pattern, const Shape& path, bool difference, Shape& out, Fail& f)
{
    const C2::Path64* pat = !pattern.closed.empty() ? &pattern.closed[0] : !pattern.open.empty() ? &pattern.open[0] : nullptr;
    if (!pat)
        return f.set(InvalidArgument, "the pattern shape has no path");
    out = Shape();
    C2::Paths64 all;
    const C2::Paths64 closed = simpleOf(path);
    for (int open = 0; open < 2; open++)
        for (const C2::Path64& p : open ? path.open : closed)
        {
            C2::Paths64 r = difference ? C2::MinkowskiDiff(*pat, p, !open) : C2::MinkowskiSum(*pat, p, !open);
            all.insert(all.end(), r.begin(), r.end());
            if (!open)
            {
                // Clipper2 sweeps the pattern along the outline only: the inside, moved by one point of the pattern, fills it
                C2::Path64 inside = p;
                for (C2::Point64& q : inside)
                {
                    q.x += difference ? -(*pat)[0].x : (*pat)[0].x;
                    q.y += difference ? -(*pat)[0].y : (*pat)[0].y;
                }
                all.push_back(std::move(inside));
            }
        }
    out.closed = C2::Union(all, C2::FillRule::NonZero);
    tidy(out.closed, 3);
    return true;
}

bool simplify(Shape& s, double epsilon, Fail& f)
{
    if (!(epsilon >= 0 && epsilon * gScale <= kMostCoord))
        return f.set(InvalidArgument, "epsilon must be 0 or more");
    if (epsilon == 0)
        return true;
    s.closed = C2::SimplifyPaths(s.closed, epsilon * gScale, true);
    s.open = C2::SimplifyPaths(s.open, epsilon * gScale, false);
    tidy(s.closed, 3);
    tidy(s.open, 2);
    s.simple = false; // removing points can make edges cross
    return true;
}

int removeSmall(Shape& s, double minArea)
{
    if (!(minArea > 0))
        return 0;
    const std::vector<Polygon> polys = polygonsOf(s);
    C2::Paths64 keep;
    int gone = 0;
    for (const Polygon& g : polys)
    {
        if (pathArea(g.outer) < minArea)
        {
            gone++;
            continue;
        }
        keep.push_back(g.outer);
        keep.insert(keep.end(), g.holes.begin(), g.holes.end());
    }
    s.closed = std::move(keep);
    s.simple = true;
    return gone;
}

bool rectClip(Shape& s, double x1, double y1, double x2, double y2, Fail& f)
{
    std::int64_t a, b, c, d;
    if (!toSteps(std::min(x1, x2), a, f) || !toSteps(std::min(y1, y2), b, f) || !toSteps(std::max(x1, x2), c, f) || !toSteps(std::max(y1, y2), d, f))
        return false;
    const C2::Rect64 r(a, b, c, d);
    s.closed = C2::RectClip(r, simpleOf(s));
    s.open = C2::RectClipLines(r, s.open);
    tidy(s.closed, 3);
    tidy(s.open, 2);
    s.simple = true;
    return true;
}

bool translate(Shape& s, double dx, double dy, Fail& f)
{
    std::int64_t x, y;
    if (!toSteps(dx, x, f) || !toSteps(dy, y, f))
        return false;
    bool any;
    const C2::Rect64 r = boundsOf(s.closed, s.open, any);
    const double most = kMostCoord;
    if (any && (static_cast<double>(r.left) + static_cast<double>(x) < -most || static_cast<double>(r.right) + static_cast<double>(x) > most ||
                static_cast<double>(r.top) + static_cast<double>(y) < -most || static_cast<double>(r.bottom) + static_cast<double>(y) > most))
        return f.set(NotPossible, "the shape would leave the range of coordinates");
    for (C2::Paths64* ps : {&s.closed, &s.open})
        for (C2::Path64& p : *ps)
            for (C2::Point64& q : p)
            {
                q.x += x;
                q.y += y;
            }
    return true;
}

bool transform(Shape& s, double a, double b, double c, double d, double ox, double oy, Fail& f)
{
    std::int64_t x0, y0;
    if (!toSteps(ox, x0, f) || !toSteps(oy, y0, f))
        return false;
    if (!(std::fabs(a) <= 1e6 && std::fabs(b) <= 1e6 && std::fabs(c) <= 1e6 && std::fabs(d) <= 1e6))
        return f.set(InvalidArgument, "the factors must be numbers up to 1e6");
    // all points first, so that a failure changes nothing
    for (int pass = 0; pass < 2; pass++)
        for (C2::Paths64* ps : {&s.closed, &s.open})
            for (C2::Path64& p : *ps)
                for (C2::Point64& q : p)
                {
                    const double u = static_cast<double>(q.x - x0), v = static_cast<double>(q.y - y0);
                    const double nx = static_cast<double>(x0) + a * u + b * v, ny = static_cast<double>(y0) + c * u + d * v;
                    if (pass == 0)
                    {
                        if (!(std::fabs(nx) <= kMostCoord && std::fabs(ny) <= kMostCoord))
                            return f.set(NotPossible, "the shape would leave the range of coordinates");
                        continue;
                    }
                    q.x = round_i64(nx);
                    q.y = round_i64(ny);
                }
    if (a * d - b * c < 0)
        s.simple = false; // a mirror turns every path around
    return true;
}

std::vector<Polygon> polygonsOf(const Shape& s)
{
    std::vector<Polygon> out;
    if (s.closed.empty())
        return out;
    C2::Clipper64 c;
    c.AddSubject(s.closed);
    C2::PolyTree64 tree;
    c.Execute(C2::ClipType::Union, s.simple ? C2::FillRule::NonZero : static_cast<C2::FillRule>(s.fill), tree);
    for (const auto& outer : tree)
        flatten(*outer, out, 0);
    return out;
}

double area(const Shape& s)
{
    const double steps = C2::Area(simpleOf(s));
    return steps / (gScale * gScale);
}

double pathArea(const C2::Path64& p) { return C2::Area(p) / (gScale * gScale); }

bool bounds(const Shape& s, double out[4])
{
    bool any;
    const C2::Rect64 r = boundsOf(s.closed, s.open, any);
    out[0] = toPixels(r.left);
    out[1] = toPixels(r.top);
    out[2] = toPixels(r.right);
    out[3] = toPixels(r.bottom);
    return any;
}

bool contains(const Shape& s, double x, double y)
{
    const double sx = x * gScale, sy = y * gScale;
    if (!(std::fabs(sx) <= kMostCoord && std::fabs(sy) <= kMostCoord))
        return false;
    const C2::Point64 q(round_i64(sx), round_i64(sy));
    int w = 0;
    bool on = false;
    for (const C2::Path64& p : s.closed)
        w += winding(p, q, on);
    if (on)
        return true;
    switch (s.simple ? 1 : s.fill)
    {
    case 0: return (w & 1) != 0;
    case 1: return w != 0;
    case 2: return w > 0; // Clipper2's positive direction counts up here too
    default: return w < 0;
    }
}

void triangulate(const Shape& s, std::vector<C2::Point64>& corners)
{
    corners.clear();
    using Point = std::array<double, 2>;
    for (const Polygon& g : polygonsOf(s))
    {
        // earcut works in doubles: whole steps fit exactly, so the result is the same everywhere
        std::vector<std::vector<Point>> rings;
        std::vector<const C2::Path64*> from;
        rings.reserve(g.holes.size() + 1);
        for (std::size_t r = 0; r <= g.holes.size(); r++)
        {
            const C2::Path64& p = r == 0 ? g.outer : g.holes[r - 1];
            std::vector<Point> ring;
            ring.reserve(p.size());
            for (const C2::Point64& q : p)
                ring.push_back({static_cast<double>(q.x), static_cast<double>(q.y)});
            rings.push_back(std::move(ring));
            from.push_back(&p);
        }
        const std::vector<std::uint32_t> idx = mapbox::earcut<std::uint32_t>(rings);
        // indices run over the rings one after the other
        std::vector<const C2::Point64*> flat;
        for (const C2::Path64* p : from)
            for (const C2::Point64& q : *p)
                flat.push_back(&q);
        for (std::size_t i = 0; i + 2 < idx.size(); i += 3)
        {
            // GameMaker's 2D drawing doesn't cull, but keep one direction: the positive one, like the paths
            const C2::Point64 &a = *flat[idx[i]], &b = *flat[idx[i + 1]], &c = *flat[idx[i + 2]];
            const double cross = static_cast<double>(b.x - a.x) * static_cast<double>(c.y - a.y) - static_cast<double>(b.y - a.y) * static_cast<double>(c.x - a.x);
            corners.push_back(a);
            if (cross > 0)
            {
                corners.push_back(b);
                corners.push_back(c);
            }
            else
            {
                corners.push_back(c);
                corners.push_back(b);
            }
        }
    }
}

void writePaths(const C2::Paths64& paths, int number, std::vector<unsigned char>& out)
{
    putU32(out, static_cast<std::uint32_t>(paths.size()));
    for (const C2::Path64& p : paths)
    {
        putU32(out, static_cast<std::uint32_t>(p.size()));
        for (const C2::Point64& q : p)
        {
            putNumber(out, toPixels(q.x), number);
            putNumber(out, toPixels(q.y), number);
        }
    }
}

void writePolygons(const std::vector<Polygon>& polygons, int number, std::vector<unsigned char>& out)
{
    putU32(out, static_cast<std::uint32_t>(polygons.size()));
    for (const Polygon& g : polygons)
    {
        putU32(out, static_cast<std::uint32_t>(g.holes.size()));
        for (std::size_t r = 0; r <= g.holes.size(); r++)
        {
            const C2::Path64& p = r == 0 ? g.outer : g.holes[r - 1];
            putU32(out, static_cast<std::uint32_t>(p.size()));
            for (const C2::Point64& q : p)
            {
                putNumber(out, toPixels(q.x), number);
                putNumber(out, toPixels(q.y), number);
            }
        }
    }
}

void writeTriangles(const std::vector<C2::Point64>& corners, int number, std::vector<unsigned char>& out)
{
    for (const C2::Point64& q : corners)
    {
        putNumber(out, toPixels(q.x), number);
        putNumber(out, toPixels(q.y), number);
    }
}

void writeVertices(const Shape& s, std::uint32_t abgr, double us, double vs, double uo, double vo, bool lines, std::vector<unsigned char>& out)
{
    auto vertex = [&](const C2::Point64& q) {
        const double x = toPixels(q.x), y = toPixels(q.y);
        putF32(out, static_cast<float>(x));
        putF32(out, static_cast<float>(y));
        putF32(out, 0.0f);
        putU32(out, abgr);
        putF32(out, static_cast<float>(x * us + uo));
        putF32(out, static_cast<float>(y * vs + vo));
    };
    if (!lines)
    {
        std::vector<C2::Point64> corners;
        triangulate(s, corners);
        out.reserve(corners.size() * 24);
        for (const C2::Point64& q : corners)
            vertex(q);
        return;
    }
    const C2::Paths64 closed = simpleOf(s);
    for (int open = 0; open < 2; open++)
        for (const C2::Path64& p : open ? s.open : closed)
        {
            const std::size_t n = p.size();
            for (std::size_t i = 0; i + (open ? 1 : 0) < n; i++)
            {
                vertex(p[i]);
                vertex(p[(i + 1) % n]);
            }
        }
}

void save(const Shape& s, std::vector<unsigned char>& out)
{
    const std::size_t start = out.size();
    out.insert(out.end(), {'G', 'C', 'L', '2'});
    putU32(out, 1); // version
    putF64(out, gScale);
    putU32(out, static_cast<std::uint32_t>(s.fill));
    putU32(out, s.simple ? 1u : 0u);
    putU32(out, static_cast<std::uint32_t>(s.closed.size()));
    putU32(out, static_cast<std::uint32_t>(s.open.size()));
    for (int open = 0; open < 2; open++)
        for (const C2::Path64& p : open ? s.open : s.closed)
        {
            putU32(out, static_cast<std::uint32_t>(p.size()));
            for (const C2::Point64& q : p)
            {
                putU64(out, static_cast<std::uint64_t>(q.x));
                putU64(out, static_cast<std::uint64_t>(q.y));
            }
        }
    putU32(out, crc32(out.data() + start, out.size() - start));
}

bool load(const unsigned char* p, std::size_t n, Shape& s, Fail& f)
{
    if (n < 36 || std::memcmp(p, "GCL2", 4) != 0)
        return f.set(InvalidData, "this is not a shape saved by GMClipper2");
    Reader crc{p, n, n - 4};
    if (crc.u32() != crc32(p, n - 4))
        return f.set(InvalidData, "the saved shape is damaged (its check sum doesn't match)");
    Reader r{p, n - 4, 4};
    const std::uint32_t version = r.u32();
    const double from = r.f64();
    const std::uint32_t fill = r.u32(), simple = r.u32(), closed = r.u32(), open = r.u32();
    if (version != 1 || !(from >= 1 && from <= 1000000) || fill > 3 || simple > 1 || closed > kMostPoints || open > kMostPoints)
        return f.set(InvalidData, "the saved shape has impossible numbers, or comes from a newer GMClipper2");
    s = Shape();
    s.fill = static_cast<int>(fill);
    s.simple = simple != 0;
    const double k = gScale / from; // another scale: the points are scaled to this one
    std::size_t total = 0;
    for (std::uint32_t i = 0; i < closed + open; i++)
    {
        const std::uint32_t count = r.u32();
        total += count;
        if (!r.ok || total > kMostPoints || count > (r.n - r.at) / 16)
            return f.set(InvalidData, "the saved shape ends too early");
        C2::Path64 path;
        path.reserve(count);
        for (std::uint32_t j = 0; j < count; j++)
        {
            std::int64_t x = static_cast<std::int64_t>(r.u64()), y = static_cast<std::int64_t>(r.u64());
            if (k != 1)
            {
                const double nx = static_cast<double>(x) * k, ny = static_cast<double>(y) * k;
                if (!(std::fabs(nx) <= kMostCoord && std::fabs(ny) <= kMostCoord))
                    return f.set(NotPossible, "the saved shape is too large for this scale");
                x = round_i64(nx);
                y = round_i64(ny);
            }
            else if (std::llabs(x) > static_cast<std::int64_t>(kMostCoord) || std::llabs(y) > static_cast<std::int64_t>(kMostCoord))
                return f.set(InvalidData, "the saved shape has impossible coordinates");
            path.emplace_back(x, y);
        }
        (i < closed ? s.closed : s.open).push_back(std::move(path));
    }
    if (!r.ok || r.at != r.n)
        return f.set(InvalidData, "the saved shape has the wrong size");
    return true;
}

bool readPath(const unsigned char* p, std::size_t n, int number, bool open, Shape& s, std::size_t count, Fail& f)
{
    const std::size_t size = number == 1 ? 16 : 8;
    if (count * size > n)
        return f.set(BufferTooSmall, "the buffer ends before that many points");
    Reader r{p, n};
    C2::Path64 path;
    path.reserve(count);
    for (std::size_t i = 0; i < count; i++)
    {
        const double x = r.number(number), y = r.number(number);
        std::int64_t sx, sy;
        if (!toSteps(x, sx, f) || !toSteps(y, sy, f))
            return false;
        path.emplace_back(sx, sy);
    }
    return addPath(s, std::move(path), open, f);
}

bool doubleBoolean(const unsigned char* p, std::size_t n, int op, int fill, int precision, std::vector<unsigned char>& out, Fail& f)
{
    if (op < 1 || op > 4 || fill < 0 || fill > 3)
        return f.set(InvalidArgument, "op must be a ClipperOp, fill a ClipperFill");
    Reader r{p, n};
    C2::PathsD subjects, clips;
    if (!readPaths(r, subjects, f) || !readPaths(r, clips, f) || !precisionOk(precision, subjects, clips, f))
        return false;
    const C2::PathsD result = C2::BooleanOp(static_cast<C2::ClipType>(op), static_cast<C2::FillRule>(fill), subjects, clips, precision);
    writeD(result, out);
    return true;
}

bool doubleOffset(const unsigned char* p, std::size_t n, double delta, int join, int end, double miterLimit, double arcTolerance, int precision,
                  std::vector<unsigned char>& out, Fail& f)
{
    if (!(std::fabs(delta) <= 1e12) || join < 0 || join > 3 || end < 0 || end > 4 || !(miterLimit >= 1 && miterLimit <= 100) ||
        !(arcTolerance >= 0 && arcTolerance <= 1e6))
        return f.set(InvalidArgument, "delta must be a number, join a ClipperJoin, end a ClipperEnd, miter limit 1 to 100, arc tolerance 0 or more");
    Reader r{p, n};
    C2::PathsD paths;
    if (!readPaths(r, paths, f) || !precisionOk(precision, paths, C2::PathsD(), f))
        return false;
    double s = 1;
    for (int i = 0; i < precision; i++)
        s *= 10;
    if (std::fabs(delta) * s > kMostCoord)
        return f.set(NotPossible, "delta is too large for this precision");
    const C2::PathsD result = C2::InflatePaths(paths, delta, joinOf(join), endOf(end), miterLimit, precision, arcTolerance);
    writeD(result, out);
    return true;
}

} // namespace gmclip
