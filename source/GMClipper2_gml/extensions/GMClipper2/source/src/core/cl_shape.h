// GMClipper2 core: shapes made of paths, on Clipper2 (booleans, offsets, Minkowski, rectangle clipping) and earcut (triangles).
// No GameMaker in here: src/native/GMClipper2_native.cpp turns the GML functions into calls of these, and tests/core_test.cpp
// uses them alone.
#pragma once

#include "clipper2/clipper.h"

#include <cstdint>
#include <string>
#include <vector>

namespace gmclip
{

namespace C2 = Clipper2Lib; // gmcl2_Clipper2Lib, see gmclipper2_names.h

// The values of ClipperError in spec.gmidl
enum Code : int
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    OutOfMemory = -3,
    BufferTooSmall = -4,
    InvalidData = -5,
    NotPossible = -6
};

struct Fail
{
    int code = Ok;
    std::string message;
    bool set(int c, std::string m)
    {
        code = c;
        message = std::move(m);
        return false;
    }
};

constexpr double kMostCoord = 4.0e15;               // |coordinate * scale| at most: far inside Clipper2's range, exact in doubles
constexpr std::size_t kMostPoints = std::size_t{1} << 26; // of one shape: keeps every size countable in 32-bit programs

// Steps per pixel. One value for all shapes, changed only while none exist
double scale();
bool setScale(double s, Fail& f);

struct Shape
{
    C2::Paths64 closed; // outlines of areas
    C2::Paths64 open;   // lines
    int fill = 1;       // ClipperFill of `closed`: NonZero
    bool simple = true; // `closed` is the output of a union: no overlaps or crossings, outer paths positive, holes negative

    std::size_t points() const;
};

// Numbers to and from the shape's whole steps
bool toSteps(double px, std::int64_t& v, Fail& f);
inline double toPixels(std::int64_t v) { return static_cast<double>(v) / scale(); }

// Building
bool addPath(Shape& s, C2::Path64&& p, bool open, Fail& f);
bool addRect(Shape& s, double x1, double y1, double x2, double y2, Fail& f);
bool addEllipse(Shape& s, double x, double y, double rx, double ry, int segments, Fail& f);
bool addPolygon(Shape& s, double x, double y, double r, int sides, double angle, Fail& f);
bool addShape(Shape& s, const Shape& other, Fail& f);

// The closed paths as a simple set (a union by the shape's fill rule, unless it is simple already)
C2::Paths64 simpleOf(const Shape& s);
void makeSimple(Shape& s);

// Combining. op: Clipper2's ClipType (1 to 4)
Shape boolean(const Shape& a, const Shape& b, int op);
bool intersects(const Shape& a, const Shape& b);

// Changing
bool offset(Shape& s, double delta, int join, int end, double miterLimit, double arcTolerance, Fail& f);
bool stroke(const Shape& s, double width, int join, int end, double miterLimit, double arcTolerance, Shape& out, Fail& f);
bool minkowski(const Shape& pattern, const Shape& path, bool difference, Shape& out, Fail& f);
bool simplify(Shape& s, double epsilon, Fail& f);
int removeSmall(Shape& s, double minArea);
bool rectClip(Shape& s, double x1, double y1, double x2, double y2, Fail& f);
bool translate(Shape& s, double dx, double dy, Fail& f);
bool transform(Shape& s, double a, double b, double c, double d, double ox, double oy, Fail& f); // x' = ox + a(x-ox) + b(y-oy)...

// Asking
struct Polygon
{
    C2::Path64 outer;
    C2::Paths64 holes;
};
std::vector<Polygon> polygonsOf(const Shape& s);
double area(const Shape& s); // square pixels
bool bounds(const Shape& s, double out[4]);
bool contains(const Shape& s, double x, double y);
double pathArea(const C2::Path64& p); // square pixels, positive for outer paths of results

// Triangles of the area: corners in steps, 3 per triangle
void triangulate(const Shape& s, std::vector<C2::Point64>& corners);

// Outputs. number: ClipperNumber (0 f32, 1 f64, 2 s32)
void writePaths(const C2::Paths64& paths, int number, std::vector<unsigned char>& out);
void writePolygons(const std::vector<Polygon>& polygons, int number, std::vector<unsigned char>& out);
void writeTriangles(const std::vector<C2::Point64>& corners, int number, std::vector<unsigned char>& out);
void writeVertices(const Shape& s, std::uint32_t abgr, double us, double vs, double uo, double vo, bool lines, std::vector<unsigned char>& out);
void save(const Shape& s, std::vector<unsigned char>& out);
bool load(const unsigned char* p, std::size_t n, Shape& s, Fail& f);
bool readPath(const unsigned char* p, std::size_t n, int number, bool open, Shape& s, std::size_t count, Fail& f);

// Double precision without shapes (ClipperD). The input as described in spec.gmidl
bool doubleBoolean(const unsigned char* p, std::size_t n, int op, int fill, int precision, std::vector<unsigned char>& out, Fail& f);
bool doubleOffset(const unsigned char* p, std::size_t n, double delta, int join, int end, double miterLimit, double arcTolerance, int precision,
                  std::vector<unsigned char>& out, Fail& f);

} // namespace gmclip
