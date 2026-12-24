// The demo's pages: destructible ground, fog of war, growing and outlines, and a boolean playground. The speed page and the
// self-test page are in scr_cl_tests. Every page has step(seconds), scene() (the shapes), draw() (texts and buttons) and clean().

// ------------------------------------------------------------------------------------------------------------- ground

/// Destructible ground: click to blow holes into it, right click (or the Build button) to add earth
function DemoTerrainPage(_still) constructor
{
    title = "Destructible ground";
    still = _still;
    radius = 46;
    build = false;
    ground = -1;
    vb_ground = -1;
    vb_rock = -1;
    vb_grass = -1;
    vb_edge = -1;
    dirty = true;
    last_ms = 0;
    carves = 0;
    booms = []; // [x, y, radius, age]
    info = undefined;
    frames = 0;

    static reset = function()
    {
        if (ground >= 0) clipper_shape_destroy(ground);
        // hills: a skyline of points, closed along the bottom of the screen
        var _p = [];
        for (var _x = 0; _x <= DEMO_W; _x += 16) array_push(_p, _x, 430 - 70 * dsin(_x * 0.35) - 34 * dsin(_x * 0.9 + 40) - 120 * (_x > 860) * dsin(min(180, (_x - 860) * 0.6)));
        array_push(_p, DEMO_W, DEMO_H + 20, 0, DEMO_H + 20);
        ground = clipper_shape_from_path(_p);
        // a floating island, and a cave
        clipper_shape_paint_circle(ground, 300, 200, 50, 0);
        clipper_shape_paint_path(ground, [230, 200, 370, 200, 330, 250, 270, 250]);
        clipper_shape_carve_circle(ground, 520, 560, 70);
        clipper_shape_carve_circle(ground, 600, 590, 60);
        dirty = true;
        carves = 0;
    };
    reset();

    static carve = function(_x, _y, _r, _add)
    {
        var _t = get_timer();
        if (_add) clipper_shape_paint_circle(ground, _x, _y, _r, 0);
        else
        {
            clipper_shape_carve_circle(ground, _x, _y, _r, 0);
            clipper_shape_remove_small(ground, 40); // loose crumbs fall away
        }
        clipper_shape_rect_clip(ground, -10, 64, DEMO_W + 10, DEMO_H + 30);
        last_ms = (get_timer() - _t) / 1000;
        carves++;
        dirty = true;
        if (!_add) array_push(booms, [_x, _y, _r, 0]);
    };
    if (still)
    {
        // the autotest: the same craters every time, all made before the first picture, without flashes
        for (var _f = 1; _f <= 14; _f++) carve(150 + _f * 72, 330 + 40 * ((_f * 7) mod 5), 30 + (_f mod 4) * 12, false);
        carve(300, 210, 34, true);
        booms = [];
    }

    static rebuild = function()
    {
        var _t = get_timer();
        vb_ground = demo_vbuff_free(vb_ground);
        vb_grass = demo_vbuff_free(vb_grass);
        vb_edge = demo_vbuff_free(vb_edge);
        vb_ground = clipper_shape_to_vertex_buffer(ground, #8a5a3b);
        // rock below a depth: the ground and a rectangle, intersected
        vb_rock = demo_vbuff_free(vb_rock);
        var _deep = clipper_shape_from_rect(-10, 590, DEMO_W + 10, DEMO_H + 30), _rock = clipper_intersection(ground, _deep);
        vb_rock = clipper_shape_to_vertex_buffer(_rock, #5d4f4a);
        clipper_shape_destroy(_deep);
        clipper_shape_destroy(_rock);
        // grass grows only where the ground faces up: the ground without itself moved 9 pixels down
        var _below = clipper_shape_copy(ground);
        clipper_shape_translate(_below, 0, 9);
        var _grass = clipper_difference(ground, _below);
        clipper_shape_remove_small(_grass, 6);
        vb_grass = clipper_shape_to_vertex_buffer(_grass, #6fcf6a, 1, 64);
        vb_edge = clipper_shape_to_line_buffer(ground, #2a1d14, 1);
        clipper_shape_destroy(_below);
        clipper_shape_destroy(_grass);
        info = clipper_shape_get_info(ground);
        rebuild_ms = (get_timer() - _t) / 1000;
        dirty = false;
    };
    rebuild_ms = 0;

    static step = function(_seconds)
    {
        frames++;
        if (!still && !demo_over_ui())
        {
            var _mx = demo_mouse_x(), _my = demo_mouse_y();
            if (mouse_check_button_pressed(mb_left)) carve(_mx, _my, radius, build);
            if (mouse_check_button(mb_right) && frames mod 3 == 0) carve(_mx, _my, radius * 0.6, true);
        }
        for (var _i = array_length(booms) - 1; _i >= 0; _i--)
        {
            booms[_i][3] += _seconds;
            if (booms[_i][3] > 0.5) array_delete(booms, _i, 1);
        }
    };
    static scene = function()
    {
        if (dirty) rebuild();
        draw_rectangle_colour(0, 0, DEMO_W, DEMO_H, #1d3557, #1d3557, #457b9d, #457b9d, false);
        demo_submit(vb_ground);
        demo_submit(vb_rock);
        demo_submit(vb_grass, pr_trianglelist);
        demo_submit(vb_edge, pr_linelist);
        for (var _i = 0; _i < array_length(booms); _i++)
        {
            var _b = booms[_i], _k = _b[3] / 0.5;
            draw_set_alpha(1 - _k);
            draw_circle_colour(_b[0], _b[1], _b[2] * (0.6 + _k), #ffd166, #ef476f, false);
            draw_set_alpha(1);
        }
        if (!still && !demo_over_ui())
        {
            draw_set_alpha(0.5);
            draw_circle_colour(demo_mouse_x(), demo_mouse_y(), radius, c_white, c_white, true);
            draw_set_alpha(1);
        }
    };
    static draw = function()
    {
        demo_panel(DEMO_W - 316, 72, 304, 280);
        var _x = DEMO_W - 296;
        radius = demo_slider("crater", _x, 84, 264, "Crater radius", radius, 10, 120);
        build = demo_choice(_x, 150, 264, ["Blow up", "Build"], build) == 1;
        if (demo_button(_x, 200, 264, 40, "Reset", false, 20)) reset();
        if (info != undefined)
        {
            demo_text(_x, 250, $"{info.polygons} parts, {info.holes} holes, {demo_count(info.points)} points", DEMO_SOFT, 18);
            demo_text(_x, 274, $"Last change {string_format(last_ms, 1, 2)} ms", DEMO_SOFT, 18);
            demo_text(_x, 298, $"New triangles {string_format(rebuild_ms, 1, 2)} ms", DEMO_SOFT, 18);
        }
        demo_text(24, DEMO_H - 34, "Click to blow a hole. Hold the right button to add earth. Grass is where the ground faces up.", DEMO_TEXT, 20);
    };
    static clean = function()
    {
        vb_ground = demo_vbuff_free(vb_ground);
        vb_rock = demo_vbuff_free(vb_rock);
        vb_grass = demo_vbuff_free(vb_grass);
        vb_edge = demo_vbuff_free(vb_edge);
        if (ground >= 0) clipper_shape_destroy(ground);
        ground = -1;
    };
}

// ------------------------------------------------------------------------------------------------------------- fog

/// Fog of war: three scouts walk around; what they have seen stays revealed. Click to light a beacon
function DemoFogPage(_still) constructor
{
    title = "Fog of war";
    still = _still;
    seen = clipper_shape_create();
    vb_fog = -1;
    vb_mist = -1;
    dirty = true;
    time = 0;
    scouts = [[0, 0, -1000, -1000], [0, 0, -1000, -1000], [0, 0, -1000, -1000]]; // x, y, last revealed x, y
    sight = 80;
    paints = 0;
    paint_ms = 0;
    info = undefined;

    static ground_color = function(_i, _j)
    {
        var _h = (_i * 73 + _j * 151 + (_i * _j) mod 7) mod 11;
        return _h < 2 ? #2f6d3c : (_h < 4 ? #3c7a45 : (_h < 9 ? #4f8a4a : #8a7f5a));
    };
    static walk = function(_seconds)
    {
        time += _seconds;
        for (var _k = 0; _k < 3; _k++)
        {
            var _t = time * (0.21 + 0.05 * _k) + _k * 2.1;
            scouts[_k][0] = DEMO_W / 2 + (DEMO_W / 2 - 90) * sin(_t * (1 + _k * 0.31)) * cos(_t * 0.37 + _k);
            scouts[_k][1] = 392 + 250 * sin(_t * (1.7 - _k * 0.2) + _k * 1.3);
            var _s = scouts[_k];
            if (point_distance(_s[0], _s[1], _s[2], _s[3]) > 14)
            {
                var _t0 = get_timer();
                clipper_shape_paint_circle(seen, _s[0], _s[1], sight, 24);
                paint_ms = (get_timer() - _t0) / 1000;
                paints++;
                // many circles make many points: tidy them now and then
                if (paints mod 40 == 0) clipper_shape_simplify(seen, 0.5);
                scouts[_k][2] = _s[0];
                scouts[_k][3] = _s[1];
                dirty = true;
            }
        }
    };
    if (still) repeat (900) walk(1 / 30); // the autotest: the same walk every time, then a picture

    static rebuild = function()
    {
        vb_fog = demo_vbuff_free(vb_fog);
        vb_mist = demo_vbuff_free(vb_mist);
        var _all = clipper_shape_from_rect(0, 64, DEMO_W, DEMO_H);
        // two layers: dark fog where nothing was seen, lighter mist in a band around the seen area
        var _near = clipper_shape_copy(seen);
        clipper_shape_grow(_near, 26);
        var _fog = clipper_difference(_all, _near), _mist = clipper_difference(_all, seen);
        vb_fog = clipper_shape_to_vertex_buffer(_fog, #0b0e14, 0.82);
        vb_mist = clipper_shape_to_vertex_buffer(_mist, #0b0e14, 0.3);
        info = clipper_shape_get_info(seen);
        clipper_shape_destroy(_all);
        clipper_shape_destroy(_near);
        clipper_shape_destroy(_fog);
        clipper_shape_destroy(_mist);
        dirty = false;
    };
    static step = function(_seconds)
    {
        if (still) return;
        walk(_seconds);
        if (mouse_check_button_pressed(mb_left) && !demo_over_ui())
        {
            clipper_shape_paint_circle(seen, demo_mouse_x(), demo_mouse_y(), 150, 0);
            dirty = true;
        }
    };
    static scene = function()
    {
        if (dirty) rebuild();
        for (var _j = 0; _j < 21; _j++) for (var _i = 0; _i < 40; _i++)
        {
            var _c = ground_color(_i, _j);
            draw_rectangle_colour(_i * 32, 64 + _j * 32, _i * 32 + 31, 64 + _j * 32 + 31, _c, _c, _c, _c, false);
            if ((_i * 13 + _j * 7) mod 9 == 0) demo_dot(_i * 32 + 16, 64 + _j * 32 + 14, 10, #1f4d2a);
        }
        for (var _k = 0; _k < 3; _k++)
        {
            var _s = scouts[_k];
            demo_dot(_s[0], _s[1], 11, c_black);
            demo_dot(_s[0], _s[1], 8, [DEMO_HOT, DEMO_COOL, DEMO_LILAC][_k]);
        }
        demo_submit(vb_mist, pr_trianglelist);
        demo_submit(vb_fog, pr_trianglelist);
    };
    static draw = function()
    {
        demo_panel(DEMO_W - 316, 72, 304, 196);
        var _x = DEMO_W - 296;
        sight = demo_slider("sight", _x, 84, 264, "Scouts see", sight, 30, 160);
        if (demo_button(_x, 150, 264, 40, "Cover all again", false, 20))
        {
            clipper_shape_clear(seen);
            dirty = true;
        }
        if (info != undefined)
        {
            demo_text(_x, 200, $"Seen {string_format(100 * info.area / (DEMO_W * (DEMO_H - 64)), 1, 1)} %, {demo_count(info.points)} points", DEMO_SOFT, 18);
            demo_text(_x, 224, $"{paints} circles added, last {string_format(paint_ms, 1, 2)} ms", DEMO_SOFT, 18);
        }
        demo_text(24, DEMO_H - 34, "Each scout adds a circle when it moves. Click to light a beacon.", DEMO_TEXT, 20);
    };
    static clean = function()
    {
        vb_fog = demo_vbuff_free(vb_fog);
        vb_mist = demo_vbuff_free(vb_mist);
        clipper_shape_destroy(seen);
    };
}

// ------------------------------------------------------------------------------------------------------------- growing

/// Growing and shrinking with the four kinds of corners, and widths for lines with the four kinds of ends
function DemoOffsetPage() constructor
{
    title = "Grow, shrink and outline";
    delta = 22;
    join = ClipperJoin.Round;
    ends = ClipperEnd.Round;
    miter = 2;
    // an arrow, a star with a hole, and a zigzag line
    base = clipper_shape_from_path([110, 300, 300, 160, 300, 240, 470, 240, 470, 360, 300, 360, 300, 440]);
    clipper_shape_add_path(base, demo_star(640, 300, 140, 60, 5));
    clipper_shape_add_circle(base, 640, 300, 40, 0);
    clipper_shape_set_fill(base, ClipperFill.EvenOdd);
    line = clipper_shape_from_path([120, 610, 260, 520, 400, 620, 560, 540, 700, 610, 830, 520], true);
    grown = -1;
    road = -1;
    vb = [-1, -1, -1, -1];
    paths_base = clipper_shape_get_paths(base);
    paths_line = clipper_shape_get_paths(line, ClipperPaths.Open);
    key = "";
    ms = 0;

    static rebuild = function()
    {
        for (var _i = 0; _i < 4; _i++) vb[_i] = demo_vbuff_free(vb[_i]);
        if (grown >= 0) clipper_shape_destroy(grown);
        if (road >= 0) clipper_shape_destroy(road);
        var _t = get_timer();
        grown = clipper_shape_copy(base);
        clipper_shape_grow(grown, delta, join, ends, miter);
        road = clipper_shape_copy(line);
        clipper_shape_grow(road, max(1, abs(delta)), join, ends, miter);
        var _ring = clipper_shape_outline(grown, 4, join, ends, miter);
        ms = (get_timer() - _t) / 1000;
        vb[0] = clipper_shape_to_vertex_buffer(grown, delta >= 0 ? DEMO_COOL : DEMO_LILAC, 0.45);
        vb[1] = clipper_shape_to_vertex_buffer(road, DEMO_HOT, 0.6);
        vb[2] = clipper_shape_to_vertex_buffer(_ring, c_white, 0.9);
        vb[3] = clipper_shape_to_line_buffer(road, #7a4b12, 1);
        clipper_shape_destroy(_ring);
    };
    static step = function(_seconds) {};
    static scene = function()
    {
        var _k = $"{round(delta)} {join} {ends} {round(miter * 10)}";
        if (_k != key) { key = _k; rebuild(); }
        demo_submit(vb[0]);
        demo_submit(vb[1]);
        demo_submit(vb[3], pr_linelist);
        demo_submit(vb[2], pr_trianglelist);
        demo_draw_paths(paths_base, DEMO_TEXT, 0.9);
        demo_draw_paths(paths_line, DEMO_TEXT, 0.9, false);
    };
    static draw = function()
    {
        demo_panel(DEMO_W - 356, 72, 344, 380);
        var _x = DEMO_W - 336;
        delta = demo_slider("delta", _x, 84, 304, "Grow by (pixels)", delta, -40, 60);
        demo_text(_x, 150, "Corners", DEMO_SOFT, 20);
        join = demo_choice(_x, 178, 304, ["Square", "Bevel", "Round", "Miter"], join, 18);
        demo_text(_x, 230, "Ends of the line", DEMO_SOFT, 20);
        var _e = demo_choice(_x, 258, 304, ["Butt", "Square", "Round", "Joined"], ends - 2 + (ends == ClipperEnd.Joined ? 4 : 0), 18);
        ends = _e == 3 ? ClipperEnd.Joined : _e + 2;
        miter = demo_slider("miter", _x, 312, 304, "Miter limit", miter, 1, 6, 1);
        demo_text(_x, 380, $"{string_format(ms, 1, 2)} ms for the three shapes", DEMO_SOFT, 18);
        demo_text(_x, 404, "White: clipper_shape_outline", DEMO_SOFT, 18);
        demo_text(24, DEMO_H - 34, "Thin lines: the paths as they were. Blue: grown or shrunk. Orange: the line with a width.", DEMO_TEXT, 20);
    };
    static clean = function()
    {
        for (var _i = 0; _i < 4; _i++) vb[_i] = demo_vbuff_free(vb[_i]);
        clipper_shape_destroy(base);
        clipper_shape_destroy(line);
        if (grown >= 0) clipper_shape_destroy(grown);
        if (road >= 0) clipper_shape_destroy(road);
    };
}

// ------------------------------------------------------------------------------------------------------------- booleans

/// Two shapes to drag around, and the four operations
function DemoBooleanPage() constructor
{
    title = "Union, intersection, difference, xor";
    op = ClipperOp.Difference;
    show_triangles = false;
    a = clipper_shape_from_path(demo_star(0, 0, 190, 80, 7));
    b = clipper_shape_from_circle(0, 0, 150);
    clipper_shape_add_circle(b, 0, 0, 80, 0);
    clipper_shape_add_rect(b, -230, -30, 230, 30);
    clipper_shape_set_fill(b, ClipperFill.EvenOdd);
    pos = [[420, 380], [620, 400]];
    clipper_shape_translate(a, pos[0][0], pos[0][1]);
    clipper_shape_translate(b, pos[1][0], pos[1][1]);
    held = -1;
    key = "";
    result = -1;
    vb_fill = -1;
    vb_lines = -1;
    vb_tri = -1;
    paths_a = [];
    paths_b = [];
    info = undefined;
    tri_count = 0;
    ms = 0;

    static rebuild = function()
    {
        vb_fill = demo_vbuff_free(vb_fill);
        vb_lines = demo_vbuff_free(vb_lines);
        vb_tri = demo_vbuff_free(vb_tri);
        if (result >= 0) clipper_shape_destroy(result);
        var _t = get_timer();
        result = clipper_shape_boolean(a, b, op);
        ms = (get_timer() - _t) / 1000;
        vb_fill = clipper_shape_to_vertex_buffer(result, DEMO_GOOD, 0.75);
        vb_lines = clipper_shape_to_line_buffer(result, c_white, 1);
        // the triangles as lines
        var _tri = clipper_shape_get_triangles(result);
        tri_count = array_length(_tri) div 6;
        if (tri_count > 0)
        {
            vb_tri = vertex_create_buffer();
            vertex_begin(vb_tri, clipper_vertex_format());
            for (var _i = 0; _i < tri_count * 6; _i += 6) for (var _k = 0; _k < 3; _k++)
            {
                var _p = _i + _k * 2, _q = _i + ((_k + 1) mod 3) * 2;
                vertex_position_3d(vb_tri, _tri[_p], _tri[_p + 1], 0); vertex_colour(vb_tri, #1f5c33, 1); vertex_texcoord(vb_tri, 0, 0);
                vertex_position_3d(vb_tri, _tri[_q], _tri[_q + 1], 0); vertex_colour(vb_tri, #1f5c33, 1); vertex_texcoord(vb_tri, 0, 0);
            }
            vertex_end(vb_tri);
        }
        paths_a = clipper_shape_get_paths(a);
        paths_b = clipper_shape_get_paths(b);
        info = clipper_shape_get_info(result);
    };
    static step = function(_seconds)
    {
        if (obj_cl_app.autotest) return;
        var _mx = demo_mouse_x(), _my = demo_mouse_y();
        if (mouse_check_button_pressed(mb_left) && !demo_over_ui())
        {
            // the point test of the extension picks the shape
            held = clipper_shape_contains_point(a, _mx, _my) ? 0 : (clipper_shape_contains_point(b, _mx, _my) ? 1 : -1);
            grab = [_mx, _my];
        }
        if (!mouse_check_button(mb_left)) held = -1;
        if (held >= 0 && (grab[0] != _mx || grab[1] != _my))
        {
            clipper_shape_translate(held == 0 ? a : b, _mx - grab[0], _my - grab[1]);
            pos[held][0] += _mx - grab[0];
            pos[held][1] += _my - grab[1];
            grab = [_mx, _my];
        }
    };
    grab = [0, 0];
    static scene = function()
    {
        var _k = $"{op} {pos}";
        if (_k != key) { key = _k; rebuild(); }
        demo_submit(vb_fill, pr_trianglelist);
        if (show_triangles) demo_submit(vb_tri, pr_linelist);
        demo_submit(vb_lines, pr_linelist);
        demo_draw_paths(paths_a, DEMO_LILAC, 0.8);
        demo_draw_paths(paths_b, DEMO_COOL, 0.8);
    };
    static draw = function()
    {
        demo_panel(DEMO_W - 356, 72, 344, 330);
        var _x = DEMO_W - 336;
        op = 1 + demo_choice(_x, 84, 304, ["And", "Or", "Minus", "Xor"], op - 1, 18);
        demo_text(_x, 134, ["", "Intersection: where both are", "Union: where either is", "Difference: the star without the ring", "Xor: where only one is"][op], DEMO_SOFT, 18);
        if (demo_button(_x, 166, 304, 40, show_triangles ? "Hide the triangles" : "Show the triangles", show_triangles, 20)) show_triangles = !show_triangles;
        if (info != undefined)
        {
            demo_text(_x, 222, $"Area {demo_count(info.area)} square pixels", DEMO_TEXT, 20);
            demo_text(_x, 252, $"{info.polygons} {info.polygons == 1 ? "polygon" : "polygons"}, {info.holes} {info.holes == 1 ? "hole" : "holes"}", DEMO_SOFT, 18);
            demo_text(_x, 276, $"{demo_count(info.points)} points, {tri_count} triangles", DEMO_SOFT, 18);
            demo_text(_x, 300, $"{string_format(ms, 1, 3)} ms for the operation", DEMO_SOFT, 18);
            var _over = clipper_shape_contains_point(result, demo_mouse_x(), demo_mouse_y());
            demo_text(_x, 340, _over ? "The pointer is inside the result" : "The pointer is outside", _over ? DEMO_GOOD : DEMO_SOFT, 18);
        }
        demo_text(24, DEMO_H - 34, "Drag the star (lilac) and the ring (blue). The ring is read with the even-odd rule: its inner circle is a hole.", DEMO_TEXT, 20);
    };
    static clean = function()
    {
        vb_fill = demo_vbuff_free(vb_fill);
        vb_lines = demo_vbuff_free(vb_lines);
        vb_tri = demo_vbuff_free(vb_tri);
        clipper_shape_destroy(a);
        clipper_shape_destroy(b);
        if (result >= 0) clipper_shape_destroy(result);
    };
}
