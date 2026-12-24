// Tests of src/core without GameMaker: every function, known areas, wrong input, damaged saved shapes, and random shapes.
// Ends with one checksum of all results: it must be the same on every platform. core_test [rounds of random shapes]
#include "cl_shape.h"

#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>

using namespace gmclip;

static int passed = 0, failed = 0;
static void check(bool ok, const std::string& what)
{
    ok ? passed++ : failed++;
    if (!ok)
        std::printf("FAIL %s\n", what.c_str());
}
static bool near(double a, double b, double tol) { return std::fabs(a - b) <= tol; }

// FNV-1a over everything a test produced
static std::uint64_t sum = 1469598103934665603ull;
static void mix(const void* p, std::size_t n)
{
    const unsigned char* b = static_cast<const unsigned char*>(p);
    for (std::size_t i = 0; i < n; i++)
    {
        sum ^= b[i];
        sum *= 1099511628211ull;
    }
}
static void mixShape(const Shape& s)
{
    std::vector<unsigned char> out;
    save(s, out);
    mix(out.data(), out.size());
}

static unsigned int seed = 1;
static unsigned int rnd()
{
    seed = seed * 1664525u + 1013904223u;
    return seed >> 8;
}
static double rndf(double lo, double hi) { return lo + (hi - lo) * (rnd() % 1000001) / 1000000.0; }

int main(int argc, char** argv)
{
    const int rounds = argc > 1 ? std::atoi(argv[1]) : 2000;
    Fail f;

    // ---------------------------------------------------------------- building and areas
    {
        Shape s;
        check(addRect(s, 0, 0, 100, 50, f), "rect");
        check(near(area(s), 5000, 1e-9), "rect area");
        check(pathArea(s.closed[0]) > 0, "rect is positive like results");
        double b[4];
        check(bounds(s, b) && b[0] == 0 && b[1] == 0 && b[2] == 100 && b[3] == 50, "bounds");
        check(contains(s, 10, 10) && contains(s, 0, 0) && !contains(s, -1, 10), "contains, edge counts as inside");
        mixShape(s);

        Shape c;
        check(addEllipse(c, 0, 0, 100, 100, 0, f), "circle");
        const double a = area(c);
        // 45 corners for an error of 1/4 pixel: the area of that polygon
        check(near(a, 22.5 * 10000 * std::sin(2 * 3.14159265358979 / 45), 1), "circle area " + std::to_string(a));
        check(c.closed[0].size() == 45, "automatic segments");
        check(pathArea(c.closed[0]) > 0, "circle positive");
        mixShape(c);

        Shape p;
        check(addPolygon(p, 0, 0, 10, 4, 45, f), "square polygon");
        check(near(area(p), 200, 1e-2), "polygon area " + std::to_string(area(p)));
        check(pathArea(p.closed[0]) > 0, "polygon positive");
        check(!addPolygon(p, 0, 0, 10, 2, 0, f) && f.code == InvalidArgument, "2 sides refused");
        check(!addRect(p, 0, 0, 1e20, 1, f) && f.code == NotPossible, "too large refused");
        check(!addEllipse(p, 0, 0, -1, 1, 0, f) && f.code == InvalidArgument, "negative radius refused");
        mixShape(p);
    }

    // ---------------------------------------------------------------- booleans
    {
        Shape a, b;
        addRect(a, 0, 0, 100, 100, f);
        addRect(b, 50, 50, 150, 150, f);
        check(near(area(boolean(a, b, 1)), 2500, 1e-9), "intersection");
        check(near(area(boolean(a, b, 2)), 17500, 1e-9), "union");
        check(near(area(boolean(a, b, 3)), 7500, 1e-9), "difference");
        check(near(area(boolean(a, b, 4)), 15000, 1e-9), "xor");
        check(intersects(a, b), "intersects");
        Shape far;
        addRect(far, 100, 0, 200, 100, f);
        check(!intersects(a, far), "touching is not overlapping");
        for (int op = 1; op <= 4; op++)
            mixShape(boolean(a, b, op));

        // carving a hole: one outer path and one hole
        Shape ground, hole;
        addRect(ground, 0, 0, 400, 200, f);
        addEllipse(hole, 200, 100, 50, 50, 64, f);
        Shape carved = boolean(ground, hole, 3);
        const std::vector<Polygon> g = polygonsOf(carved);
        check(g.size() == 1 && g[0].holes.size() == 1, "polygon with a hole");
        check(!contains(carved, 200, 100) && contains(carved, 10, 10), "hole is outside");
        check(near(area(carved), 80000 - area(hole), 1e-6), "carved area");
        std::vector<C2::Point64> tri;
        triangulate(carved, tri);
        double ta = 0;
        for (std::size_t i = 0; i + 2 < tri.size(); i += 3)
            ta += std::fabs(static_cast<double>(tri[i + 1].x - tri[i].x) * static_cast<double>(tri[i + 2].y - tri[i].y) -
                            static_cast<double>(tri[i + 2].x - tri[i].x) * static_cast<double>(tri[i + 1].y - tri[i].y)) / 2;
        ta /= scale() * scale();
        check(tri.size() % 3 == 0 && near(ta, area(carved), 1e-3), "triangles cover the area " + std::to_string(ta));
        check(tri.size() / 3 == 64 + 4 + 2 * 1 - 2, "triangle count of a polygon with one hole: n - 2 + 2h");
        mix(tri.data(), tri.size() * sizeof(C2::Point64));

        // lines through a shape: open subject
        Shape lines;
        addPath(lines, C2::Path64{{-50000, 100000}, {250000, 100000}}, true, f);
        addRect(lines, 0, 0, 10, 10, f); // a small area too
        Shape cut = boolean(lines, b, 1);
        check(cut.open.size() == 1 && cut.open[0].size() == 2, "open path clipped");
        mixShape(cut);

        // self union by fill rule: two nested squares
        Shape nest;
        addRect(nest, 0, 0, 100, 100, f);
        addRect(nest, 25, 25, 75, 75, f);
        nest.fill = 0;
        check(near(area(nest), 7500, 1e-9), "even-odd makes a hole");
        nest.fill = 1;
        nest.simple = false;
        check(near(area(nest), 10000, 1e-9), "non-zero fills it");
        mixShape(nest);
    }

    // ---------------------------------------------------------------- offsets, strokes, Minkowski
    {
        Shape s;
        addRect(s, 0, 0, 100, 100, f);
        Shape g = s;
        check(offset(g, 10, 1, 0, 2, 0, f), "grow bevel");
        check(near(area(g), 14000 + 4 * 50, 1e-6), "bevel grown area " + std::to_string(area(g)));
        Shape m = s;
        offset(m, 10, 3, 0, 2, 0, f);
        check(near(area(m), 14400, 1e-6), "miter grown area");
        Shape r = s;
        offset(r, 10, 2, 0, 2, 0.25, f);
        check(near(area(r), 14000 + 3.14159265 * 100, 15), "round grown area " + std::to_string(area(r)));
        Shape k = s;
        offset(k, -10, 2, 0, 2, 0, f);
        check(near(area(k), 6400, 1e-6), "shrink");
        Shape gone = s;
        offset(gone, -60, 2, 0, 2, 0, f);
        check(gone.closed.empty(), "shrunk to nothing");
        mixShape(g);
        mixShape(m);
        mixShape(r);
        mixShape(k);
        check(!offset(g, 1, 9, 0, 2, 0, f) && f.code == InvalidArgument, "bad join refused");

        Shape ring;
        check(stroke(s, 4, 3, 0, 2, 0, ring, f), "stroke");
        check(near(area(ring), 104 * 104 - 96 * 96, 1e-6), "stroke area " + std::to_string(area(ring)));
        check(polygonsOf(ring).size() == 1 && polygonsOf(ring)[0].holes.size() == 1, "stroke is a ring");
        mixShape(ring);

        Shape line, road;
        addPath(line, C2::Path64{{0, 0}, {100000, 0}}, true, f);
        stroke(line, 10, 2, 2, 2, 0, road, f);
        check(near(area(road), 1000, 1e-6), "butt line area");
        stroke(line, 10, 2, 3, 2, 0, road, f);
        check(near(area(road), 1100, 1e-6), "square end area");
        mixShape(road);

        Shape dot, sq, mk;
        addRect(dot, -5, -5, 5, 5, f);
        addRect(sq, 0, 0, 100, 100, f);
        check(minkowski(dot, sq, false, mk, f), "minkowski sum");
        check(near(area(mk), 110 * 110, 1e-6), "minkowski sum area " + std::to_string(area(mk)));
        Shape band;
        addPath(band, C2::Path64{{0, 0}, {100000, 0}}, true, f);
        check(minkowski(dot, band, false, mk, f) && near(area(mk), 110 * 10, 1e-6), "minkowski along a line");
        check(minkowski(dot, sq, true, mk, f), "minkowski difference");
        mixShape(mk);
        Shape empty;
        check(!minkowski(empty, sq, false, mk, f), "no pattern refused");
    }

    // ---------------------------------------------------------------- other changes
    {
        Shape s;
        addEllipse(s, 0, 0, 100, 100, 0, f);
        const std::size_t before = s.points();
        simplify(s, 2, f);
        check(s.points() < before && near(area(s), 31313, 1500), "simplify " + std::to_string(s.points()) + " " + std::to_string(area(s)));
        mixShape(s);

        Shape crumbs;
        addRect(crumbs, 0, 0, 100, 100, f);
        addRect(crumbs, 200, 0, 201, 1, f);
        addRect(crumbs, 300, 0, 302, 2, f);
        check(removeSmall(crumbs, 10) == 2 && near(area(crumbs), 10000, 1e-9), "remove small");

        Shape big;
        addEllipse(big, 0, 0, 100, 100, 0, f);
        rectClip(big, 0, 0, 200, 200, f);
        check(near(area(big), 31313.976 / 4, 30), "rect clip quarter " + std::to_string(area(big)));
        mixShape(big);

        Shape t;
        addRect(t, 0, 0, 10, 10, f);
        translate(t, 5, 7, f);
        double b[4];
        bounds(t, b);
        check(b[0] == 5 && b[1] == 7 && b[2] == 15 && b[3] == 17, "translate");
        transform(t, 2, 0, 0, 3, 5, 7, f);
        check(near(area(t), 600, 1e-9), "scale");
        Shape rot;
        addRect(rot, 0, 0, 10, 10, f);
        transform(rot, det_cos(kPi / 4), det_sin(kPi / 4), -det_sin(kPi / 4), det_cos(kPi / 4), 0, 0, f);
        check(near(area(rot), 100, 0.05), "rotate keeps area " + std::to_string(area(rot)));
        Shape mir;
        addRect(mir, 0, 0, 10, 10, f);
        transform(mir, -1, 0, 0, 1, 0, 0, f);
        check(near(area(mir), 100, 1e-9) && !mir.simple, "mirror");
        mixShape(rot);
        check(!translate(t, 1e20, 0, f), "far translate refused");
    }

    // ---------------------------------------------------------------- outputs and saving
    {
        Shape s;
        addRect(s, 0, 0, 100, 100, f);
        Shape h;
        addEllipse(h, 50, 50, 20, 20, 16, f);
        s = boolean(s, h, 3);
        addPath(s, C2::Path64{{0, 0}, {5000, 9000}}, true, f);
        std::vector<unsigned char> out;
        for (int n = 0; n < 3; n++)
        {
            out.clear();
            writePaths(s.closed, n, out);
            mix(out.data(), out.size());
            out.clear();
            writePolygons(polygonsOf(s), n, out);
            mix(out.data(), out.size());
        }
        out.clear();
        writeVertices(s, 0xff00ff00u, 1 / 64.0, 1 / 64.0, 0, 0, false, out);
        check(out.size() % (24 * 3) == 0 && !out.empty(), "vertex bytes");
        mix(out.data(), out.size());
        out.clear();
        writeVertices(s, 0xffffffffu, 1, 1, 0, 0, true, out);
        check(out.size() == (4 + 16 + 1) * 2 * 24, "line vertices: every edge once, open path's one edge " + std::to_string(out.size()));
        mix(out.data(), out.size());

        std::vector<unsigned char> saved;
        save(s, saved);
        Shape back;
        check(load(saved.data(), saved.size(), back, f), "load");
        std::vector<unsigned char> again;
        save(back, again);
        check(again == saved, "saved again is the same");
        // damaged: every single byte changed must be noticed
        int noticed = 0;
        for (std::size_t i = 0; i < saved.size(); i++)
        {
            std::vector<unsigned char> d = saved;
            d[i] ^= 0x5a;
            Shape x;
            noticed += load(d.data(), d.size(), x, f) ? 0 : 1;
        }
        check(noticed == static_cast<int>(saved.size()), "every damaged byte noticed");
        for (std::size_t cut = 0; cut < saved.size(); cut += 7)
        {
            Shape x;
            check(!load(saved.data(), cut, x, f), "cut file refused");
        }
        // another scale: the points are scaled
        Fail g;
        const double was = area(s);
        check(setScale(10, g) && load(saved.data(), saved.size(), back, f) && near(area(back), was, 1), "load at another scale " + std::to_string(area(back)));
        check(setScale(1000, g), "scale back");
        check(!setScale(0, g) && !setScale(2e6, g), "bad scales refused");

        // reading a path from bytes
        std::vector<unsigned char> raw;
        for (float v : {0.f, 0.f, 10.f, 0.f, 10.f, 10.f})
        {
            unsigned char b4[4];
            std::memcpy(b4, &v, 4);
            raw.insert(raw.end(), b4, b4 + 4);
        }
        Shape fromRaw;
        check(readPath(raw.data(), raw.size(), 0, false, fromRaw, 3, f) && near(area(fromRaw), 50, 1e-9), "path from f32");
        check(!readPath(raw.data(), raw.size(), 1, false, fromRaw, 3, f) && f.code == BufferTooSmall, "too few bytes refused");
    }

    // ---------------------------------------------------------------- double precision
    {
        auto paths = [](std::vector<unsigned char>& o, const std::vector<std::vector<double>>& ps) {
            auto u32 = [&](std::uint32_t v) {
                for (int k = 0; k < 4; k++)
                    o.push_back(static_cast<unsigned char>(v >> (8 * k)));
            };
            u32(static_cast<std::uint32_t>(ps.size()));
            for (const auto& p : ps)
            {
                u32(static_cast<std::uint32_t>(p.size() / 2));
                for (double d : p)
                {
                    unsigned char b8[8];
                    std::memcpy(b8, &d, 8);
                    o.insert(o.end(), b8, b8 + 8);
                }
            }
        };
        std::vector<unsigned char> in, out;
        paths(in, {{0, 0, 1.5, 0, 1.5, 1.5, 0, 1.5}});
        paths(in, {{0.75, 0.75, 2, 0.75, 2, 2, 0.75, 2}});
        check(doubleBoolean(in.data(), in.size(), 1, 1, 4, out, f), "double boolean");
        check(out.size() == 4 + 4 + 4 * 16, "one square left");
        mix(out.data(), out.size());
        std::vector<unsigned char> one, grown;
        paths(one, {{0, 0, 1, 0, 1, 1, 0, 1}});
        check(doubleOffset(one.data(), one.size(), 0.25, 3, 0, 2, 0, 4, grown, f), "double offset");
        mix(grown.data(), grown.size());
        check(!doubleBoolean(in.data(), in.size(), 1, 1, 9, out, f), "precision 9 refused");
        check(!doubleBoolean(in.data(), 10, 1, 1, 2, out, f), "cut input refused");
    }

    // ---------------------------------------------------------------- random shapes: no crash, areas agree, same results everywhere
    {
        int agree = 0;
        double worst = 0;
        for (int i = 0; i < rounds; i++)
        {
            Shape a, b;
            for (int k = 0, n = 1 + static_cast<int>(rnd() % 4); k < n; k++)
                addEllipse(a, rndf(0, 500), rndf(0, 500), rndf(5, 120), rndf(5, 120), static_cast<int>(rnd() % 40), f);
            C2::Path64 star;
            for (int k = 0, n = 3 + static_cast<int>(rnd() % 30); k < n; k++)
                star.emplace_back(static_cast<std::int64_t>(rndf(0, 500000)), static_cast<std::int64_t>(rndf(0, 500000)));
            addPath(b, std::move(star), false, f);
            b.fill = static_cast<int>(rnd() % 4);
            const Shape u = boolean(a, b, 2), n = boolean(a, b, 1), d = boolean(a, b, 3), x = boolean(a, b, 4);
            const double au = area(u), an = area(n), ad = area(d), ax = area(x), aa = area(a), ab = area(b);
            // |a u b| = |a| + |b| - |a n b|; |a - b| = |a| - |a n b|; xor = union - intersection
            // new corners are rounded to 1/1000 pixel, so the sums differ by a little
            const double e = std::max(std::fabs(au - (aa + ab - an)), std::max(std::fabs(ad - (aa - an)), std::fabs(ax - (au - an))));
            worst = std::max(worst, e);
            if (e <= 1e-5 * (aa + ab) + 0.01)
                agree++;
            Shape g = u;
            offset(g, rndf(-20, 20), static_cast<int>(rnd() % 4), 0, 2, 0, f);
            std::vector<C2::Point64> tri;
            triangulate(x, tri);
            mixShape(u);
            mixShape(n);
            mixShape(d);
            mixShape(x);
            mixShape(g);
            mix(tri.data(), tri.size() * sizeof(C2::Point64));
        }
        std::printf("largest difference of areas: %.6f square pixels\n", worst);
        check(agree == rounds, "areas of the four operations agree in every round: " + std::to_string(agree) + "/" + std::to_string(rounds));
    }

    std::printf("checksum %016llx\n", static_cast<unsigned long long>(sum));
    std::printf("%d passed, %d failed\n", passed, failed);
    return failed == 0 ? 0 : 1;
}
