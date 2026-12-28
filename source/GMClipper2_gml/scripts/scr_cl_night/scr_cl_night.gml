// Meteor night: every meteor cuts its crater out of the ground with clipper_shape_boolean. What it cuts loose falls, and becomes part of the
// ground again where it lands. The ground is one Clipper2 shape; a shader gives it its layers, its grass and the light.

#macro NIGHT_LIGHTS 8

function DemoNightPage(_still, _film = false) constructor
{
    title = "Meteor night";
    film = _film;
    small = os_browser != browser_not_a_browser || os_type == os_android || os_type == os_ios;
    wide = small ? 1280 : 1920;
    tall = small ? 720 : 1080;
    scale = wide / DEMO_W;
    time = 0;
    wait = 0.6;
    cuts = 0;
    cut_ms = 0;
    shake = 0;
    meteors = [];  // x, y, vx, vy, radius
    sparks = [];   // x, y, vx, vy, age, life, size, colour
    pieces = [];   // what falls: shape, vertex buffer, path, speed, how far it fell
    flashes = [];  // x, y, age, size
    surfaces = array_create(7, -1); // ground, blurred twice, heat, picture, glow twice
    fresh = [];    // hot craters that are not on the heat picture yet
    seed = random_get_seed();
    random_set_seed(12);

    // hills with arches and hanging rocks
    var _p = [];
    for (var _x = -20; _x <= DEMO_W + 20; _x += 10) array_push(_p, _x, 400 - 62 * dsin(_x * 0.33 + 20) - 30 * dsin(_x * 0.83 + 40) - 9 * dsin(_x * 2.9) - 5 * dsin(_x * 5.3 + 70) - 130 * power(max(0, dsin((_x - 850) * 0.5)), 2) * (_x > 850));
    array_push(_p, DEMO_W + 20, DEMO_H + 40, -20, DEMO_H + 40);
    ground = clipper_shape_from_path(_p);
    clipper_shape_paint_path(ground, [180, 190, 260, 172, 380, 178, 430, 200, 380, 236, 330, 262, 290, 290, 250, 250, 205, 226]);
    clipper_shape_paint_path(ground, [640, 230, 700, 214, 780, 222, 806, 240, 760, 262, 725, 300, 690, 262]);
    clipper_shape_carve_path(ground, [900, 430, 960, 372, 1060, 356, 1150, 380, 1190, 436, 1130, 470, 1040, 456, 960, 476]);
    clipper_shape_carve_path(ground, [300, 560, 370, 520, 470, 516, 540, 560, 500, 610, 400, 620]);
    vb = clipper_shape_to_vertex_buffer(ground, c_white);

    /// The parts of the ground that hang on nothing begin to fall
    static loosen = function()
    {
        var _all = clipper_shape_get_polygons(ground);
        for (var _i = 0; _i < array_length(_all); _i++)
        {
            var _o = _all[_i].outer, _low = 0, _left = 10000, _right = -10000;
            for (var _k = 0; _k < array_length(_o); _k += 2) { _low = max(_low, _o[_k + 1]); _left = min(_left, _o[_k]); _right = max(_right, _o[_k]); }
            if (_low > DEMO_H + 20 || _right - _left > 700) continue;
            var _shape = clipper_shape_from_path(_o);
            for (var _k = 0; _k < array_length(_all[_i].holes); _k++) clipper_shape_carve_path(_shape, _all[_i].holes[_k]);
            clipper_shape_apply(ground, _shape, ClipperOp.Difference);
            clipper_shape_remove_small(ground, 30);
            if (clipper_shape_area(_shape) < 60) { clipper_shape_destroy(_shape); continue; }
            array_push(pieces, { shape: _shape, buffer: clipper_shape_to_vertex_buffer(_shape, c_white), path: _o, speed: 0, fell: 0, x1: _left, x2: _right });
        }
    };

    static redraw = function()
    {
        vertex_delete_buffer(vb);
        vb = clipper_shape_to_vertex_buffer(ground, c_white);
    };

    static crater = function(_x, _y, _r)
    {
        var _t = get_timer(), _path = [], _turn = random(360);
        // a ragged circle
        for (var _i = 0; _i < 26; _i++) { var _q = _r * (0.93 + 0.13 * dsin(_i * 97 + _turn) * dsin(_i * 41)); array_push(_path, _x + lengthdir_x(_q, -_i * 360 / 26), _y + lengthdir_y(_q, -_i * 360 / 26)); }
        clipper_shape_carve_path(ground, _path);
        clipper_shape_remove_small(ground, 30);
        loosen();
        redraw();
        cut_ms = lerp(cut_ms, (get_timer() - _t) / 1000, cuts == 0 ? 1 : 0.3);
        cuts++;
        array_push(fresh, [_x, _y, _r]);
        array_push(flashes, [_x, _y, 0, _r]);
        shake = min(10, shake + _r * 0.1);
        for (var _i = 0; _i < _r * 1.5; _i++)
        {
            var _a = random(360), _s = random_range(60, 420), _hot = random(1) < 0.55;
            array_push(sparks, [_x + lengthdir_x(_r * 0.7, _a), _y + lengthdir_y(_r * 0.7, _a), lengthdir_x(_s, _a), lengthdir_y(_s, _a) - 130, 0, random_range(0.5, 1.7), _hot ? random_range(1, 2.4) : random_range(1.5, 4), _hot ? merge_colour(#ff7a20, #ffd890, random(1)) : #20160f]);
        }
    };

    static launch = function(_x, _y)
    {
        var _from = _x + random_range(180, 420) * choose(-1, 1), _far = point_distance(_from, -60, _x, _y), _s = random_range(560, 760);
        array_push(meteors, [_from, -60, (_x - _from) / _far * _s, (_y + 60) / _far * _s, random_range(26, 58)]);
    };

    static touches = function(_x, _y)
    {
        if (clipper_shape_contains_point(ground, _x, _y)) return true;
        for (var _i = 0; _i < array_length(pieces); _i++) if (_x > pieces[_i].x1 && _x < pieces[_i].x2 && clipper_shape_contains_point(pieces[_i].shape, _x, _y)) return true;
        return false;
    };

    static step = function(_dt)
    {
        if (film) _dt = 1 / 60;
        time += _dt;
        shake *= power(0.02, _dt);
        wait -= _dt;
        if (wait <= 0 && (film ? time < 12.5 : true))
        {
            static _aims = [[300, 250], [1010, 330], [560, 380], [725, 250], [1150, 300], [240, 420], [860, 380], [1060, 420], [420, 430], [960, 480], [700, 460], [150, 380]];
            var _a = film && cuts + array_length(meteors) < array_length(_aims) ? _aims[cuts + array_length(meteors)] : [random_range(40, DEMO_W - 40), 420];
            launch(_a[0], _a[1]);
            wait = film ? max(0.28, 1.1 - time * 0.09) : 1.6;
        }
        if (!film && mouse_check_button_pressed(mb_left) && !obj_cl_app.ui_hit) launch(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0));
        for (var _i = array_length(meteors) - 1; _i >= 0; _i--)
        {
            var _m = meteors[_i], _hit = false;
            for (var _k = 0; _k < 3 && !_hit; _k++) // three short ways, so that a fast one can't jump over a thin roof
            {
                _m[0] += _m[2] * _dt / 3;
                _m[1] += _m[3] * _dt / 3;
                _hit = touches(_m[0], _m[1]);
            }
            repeat (2) array_push(sparks, [_m[0] + random_range(-5, 5), _m[1] + random_range(-5, 5), _m[2] * 0.12 + random_range(-22, 22), _m[3] * 0.12 + random_range(-22, 22), 0, random_range(0.3, 0.9), random_range(1.5, 4.5), merge_colour(#ff6a18, #ffc060, random(1))]);
            if (_hit) crater(_m[0], _m[1], _m[4]);
            if (_hit || _m[1] > DEMO_H + 60) array_delete(meteors, _i, 1);
        }
        for (var _i = array_length(sparks) - 1; _i >= 0; _i--)
        {
            var _s = sparks[_i];
            _s[4] += _dt;
            if (_s[4] > _s[5]) { sparks[_i] = sparks[array_length(sparks) - 1]; array_pop(sparks); continue; }
            _s[3] += 420 * _dt;
            _s[0] += _s[2] * _dt;
            _s[1] += _s[3] * _dt;
        }
        for (var _i = array_length(flashes) - 1; _i >= 0; _i--) { flashes[_i][2] += _dt; if (flashes[_i][2] > 0.8) array_delete(flashes, _i, 1); }
        // pieces fall until a corner touches the ground; then they are a part of it
        for (var _i = array_length(pieces) - 1; _i >= 0; _i--)
        {
            var _p = pieces[_i];
            _p.speed += 620 * _dt;
            var _d = min(_p.speed * _dt, 12), _down = false, _n = array_length(_p.path), _skip = max(1, _n div 160) * 2;
            for (var _k = 0; _k < _n && !_down; _k += _skip) _down = clipper_shape_contains_point(ground, _p.path[_k], _p.path[_k + 1] + _p.fell + _d);
            _p.fell += _d;
            clipper_shape_translate(_p.shape, 0, _d);
            if (_down)
            {
                shake = min(10, shake + 3);
                for (var _k = 0; _k < _n; _k += _skip) if (clipper_shape_contains_point(ground, _p.path[_k], _p.path[_k + 1] + _p.fell)) repeat (2) array_push(sparks, [_p.path[_k], _p.path[_k + 1] + _p.fell, random_range(-120, 120), random_range(-150, -20), 0, random_range(0.3, 0.9), random_range(1.5, 3.5), #20160f]);
                clipper_shape_apply(ground, _p.shape, ClipperOp.Union);
                redraw();
            }
            if (_down || _p.fell > DEMO_H) { clipper_shape_destroy(_p.shape); vertex_delete_buffer(_p.buffer); array_delete(pieces, _i, 1); }
        }
    };

    static canvas = function(_i, _w, _h)
    {
        if (!surface_exists(surfaces[_i]))
        {
            surfaces[_i] = surface_create(_w, _h);
            surface_set_target(surfaces[_i]);
            draw_clear_alpha(c_black, 1);
            surface_reset_target();
        }
        return surfaces[_i];
    };

    static blur = function(_from, _a, _b, _w, _h, _shine)
    {
        var _step = shader_get_uniform(shd_cl_glow, "u_step");
        for (var _i = 0; _i < 2; _i++)
        {
            surface_set_target(canvas(_i ? _b : _a, _w, _h));
            shader_set(shd_cl_glow);
            shader_set_uniform_f(_step, _i ? 0 : 1 / _w, _i ? 1 / _h : 0, _i ? 0 : _shine);
            draw_surface_stretched(_i ? surfaces[_a] : _from, 0, 0, _w, _h);
            shader_reset();
            surface_reset_target();
        }
    };

    static scene = function()
    {
        var _to = matrix_build(0, 0, 0, 0, 0, 0, scale, scale, 1), _none = matrix_build_identity(), _qw = wide div 4, _qh = tall div 4;
        gpu_set_texfilter(true);
        gpu_set_blendenable(false);
        // the ground in white
        surface_set_target(canvas(0, wide, tall));
        draw_clear_alpha(c_black, 1);
        matrix_set(matrix_world, _to);
        vertex_submit(vb, pr_trianglelist, -1);
        for (var _i = 0; _i < array_length(pieces); _i++)
        {
            matrix_set(matrix_world, matrix_build(0, pieces[_i].fell * scale, 0, 0, 0, 0, scale, scale, 1));
            vertex_submit(pieces[_i].buffer, pr_trianglelist, -1);
        }
        matrix_set(matrix_world, _none);
        surface_reset_target();
        blur(surfaces[0], 1, 2, _qw, _qh, 0);
        gpu_set_blendenable(true);
        // hot edges, that cool down
        surface_set_target(canvas(3, _qw, _qh));
        gpu_set_blendmode(bm_subtract);
        draw_rectangle_colour(0, 0, _qw, _qh, #020202, #020202, #020202, #020202, false);
        gpu_set_blendmode(bm_add);
        for (var _i = 0; _i < array_length(fresh); _i++)
        {
            var _f = fresh[_i], _k = _qw / DEMO_W;
            draw_circle_colour(_f[0] * _k, _f[1] * _k, _f[2] * _k * 1.55, c_white, c_black, false);
            draw_circle_colour(_f[0] * _k, _f[1] * _k, _f[2] * _k * 1.3, c_white, c_black, false);
        }
        fresh = [];
        gpu_set_blendmode(bm_normal);
        surface_reset_target();
        // the picture: sky and lit ground in one shader
        var _lights = array_create(NIGHT_LIGHTS * 4, 0), _n = 0;
        for (var _i = 0; _i < array_length(flashes) && _n < NIGHT_LIGHTS; _i++) { var _f = flashes[_i], _s = power(1 - _f[2] / 0.8, 2); _lights[_n * 4] = _f[0]; _lights[_n * 4 + 1] = _f[1]; _lights[_n * 4 + 2] = 20; _lights[_n * 4 + 3] = _s * _f[3] / 28; _n++; }
        for (var _i = 0; _i < array_length(meteors) && _n < NIGHT_LIGHTS; _i++) { var _m = meteors[_i]; _lights[_n * 4] = _m[0]; _lights[_n * 4 + 1] = _m[1]; _lights[_n * 4 + 2] = 30; _lights[_n * 4 + 3] = 0.55; _n++; }
        surface_set_target(canvas(4, wide, tall));
        gpu_set_blendenable(false);
        shader_set(shd_cl_night);
        texture_set_stage(shader_get_sampler_index(shd_cl_night, "u_soft"), surface_get_texture(surfaces[2]));
        texture_set_stage(shader_get_sampler_index(shd_cl_night, "u_heat"), surface_get_texture(surfaces[3]));
        shader_set_uniform_f(shader_get_uniform(shd_cl_night, "u_time"), time);
        shader_set_uniform_f_array(shader_get_uniform(shd_cl_night, "u_lights"), _lights);
        draw_surface(surfaces[0], 0, 0);
        shader_reset();
        gpu_set_blendenable(true);
        matrix_set(matrix_world, _to);
        for (var _i = 0; _i < array_length(sparks); _i++) // earth first, then what shines
        {
            var _s = sparks[_i];
            if (_s[7] != #20160f) continue;
            draw_circle_colour(_s[0], _s[1], _s[6], _s[7], _s[7], false);
        }
        gpu_set_blendmode(bm_add);
        for (var _i = 0; _i < array_length(sparks); _i++)
        {
            var _s = sparks[_i], _k = 1 - _s[4] / _s[5];
            if (_s[7] == #20160f) continue;
            draw_circle_colour(_s[0], _s[1], _s[6] * (0.4 + _k), merge_colour(c_black, _s[7], _k), c_black, false);
        }
        for (var _i = 0; _i < array_length(meteors); _i++)
        {
            var _m = meteors[_i], _d = point_direction(0, 0, _m[2], _m[3]), _r = 5 + _m[4] * 0.12;
            draw_triangle_colour(_m[0] + lengthdir_x(_r, _d + 90), _m[1] + lengthdir_y(_r, _d + 90), _m[0] + lengthdir_x(_r, _d - 90), _m[1] + lengthdir_y(_r, _d - 90), _m[0] - lengthdir_x(150, _d), _m[1] - lengthdir_y(150, _d), #ff8a30, #ff8a30, c_black, false);
            draw_circle_colour(_m[0], _m[1], _r * 5, #7a3208, c_black, false);
            draw_circle_colour(_m[0], _m[1], _r * 1.3, #fff2d0, #ff8a30, false);
        }
        for (var _i = 0; _i < array_length(flashes); _i++)
        {
            var _f = flashes[_i], _k = power(1 - _f[2] / 0.8, 3);
            draw_circle_colour(_f[0], _f[1], _f[3] * (1.2 + _f[2] * 3), merge_colour(c_black, #ffb060, _k), c_black, false);
        }
        gpu_set_blendmode(bm_normal);
        matrix_set(matrix_world, _none);
        surface_reset_target();
        blur(surfaces[4], 5, 6, _qw, _qh, 1);
        if (film)
        {
            surface_set_target(surfaces[4]);
            gpu_set_blendmode(bm_add);
            draw_surface_stretched_ext(surfaces[6], 0, 0, wide, tall, c_white, 0.8);
            gpu_set_blendmode(bm_normal);
            surface_reset_target();
        }
        var _x = shake * dsin(time * 2300), _y = shake * dsin(time * 3100 + 50);
        draw_surface_stretched(surfaces[4], _x - 6, _y - 6, DEMO_W + 12, DEMO_H + 12);
        gpu_set_blendmode(bm_add);
        if (!film) draw_surface_stretched_ext(surfaces[6], _x - 6, _y - 6, DEMO_W + 12, DEMO_H + 12, c_white, 0.8);
        gpu_set_blendmode(bm_normal);
        gpu_set_texfilter(false);
    };

    static draw = function()
    {
        if (film) return;
        demo_text(24, DEMO_H - 44, $"Click: a meteor    {cuts} craters, {clipper_shape_point_count(ground)} corners    a crater with its triangles: {string_format(cut_ms, 1, 2)} ms", DEMO_TEXT, 24);
    };

    static clean = function()
    {
        clipper_shape_destroy(ground);
        vertex_delete_buffer(vb);
        for (var _i = 0; _i < array_length(pieces); _i++) { clipper_shape_destroy(pieces[_i].shape); vertex_delete_buffer(pieces[_i].buffer); }
        for (var _i = 0; _i < 7; _i++) if (surface_exists(surfaces[_i])) surface_free(surfaces[_i]);
        random_set_seed(seed);
    };

    if (_still) // the autotest's picture: craters, and pieces on their way down
    {
        crater(300, 262, 46); crater(560, 400, 52); crater(1010, 340, 44); crater(725, 252, 30);
        repeat (20) step(1 / 60);
    }
}
