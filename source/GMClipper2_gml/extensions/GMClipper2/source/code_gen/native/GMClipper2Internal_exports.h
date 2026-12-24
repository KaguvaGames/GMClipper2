// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMClipper2_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__clipper_get_version();
GMEXPORT char* __EXT_NATIVE__clipper_library_version();
GMEXPORT double __EXT_NATIVE__clipper_is_ready();
GMEXPORT double __EXT_NATIVE__clipper_last_error_code();
GMEXPORT char* __EXT_NATIVE__clipper_last_error();
GMEXPORT double __EXT_NATIVE__clipper_set_scale(double scale);
GMEXPORT double __EXT_NATIVE__clipper_get_scale();
GMEXPORT double __EXT_NATIVE__clipper_shape_count();
GMEXPORT double __EXT_NATIVE__clipper_shutdown();
GMEXPORT double __EXT_NATIVE__clipper_shape_create();
GMEXPORT double __EXT_NATIVE__clipper_shape_destroy(double shape);
GMEXPORT double __EXT_NATIVE__clipper_shape_exists(double shape);
GMEXPORT double __EXT_NATIVE__clipper_shape_copy(double shape);
GMEXPORT double __EXT_NATIVE__clipper_shape_clear(double shape);
GMEXPORT double __EXT_NATIVE__clipper_shape_set_fill(double shape, double fill);
GMEXPORT double __EXT_NATIVE__clipper_shape_get_fill(double shape);
GMEXPORT double __EXT_NATIVE__clipper_shape_add_rect(double shape, double x1, double y1, double x2, double y2);
GMEXPORT double __EXT_NATIVE__clipper_shape_add_circle(double shape, double x, double y, double radius, double segments);
GMEXPORT double __EXT_NATIVE__clipper_shape_add_ellipse(double shape, double x, double y, double radius_x, double radius_y, double segments);
GMEXPORT double __EXT_NATIVE__clipper_shape_add_polygon(double shape, double x, double y, double radius, double sides, double angle);
GMEXPORT double __EXT_NATIVE__clipper_shape_add_shape(double shape, double from);
GMEXPORT double __EXT_NATIVE__clipper_shape_boolean(double a, double b, double op);
GMEXPORT double __EXT_NATIVE__clipper_shape_apply(double a, double b, double op);
GMEXPORT double __EXT_NATIVE__clipper_shape_union_self(double shape);
GMEXPORT double __EXT_NATIVE__clipper_shape_intersects(double a, double b);
GMEXPORT double __EXT_NATIVE__clipper_shape_offset(double shape, double delta, double join, double end, double miter_limit, double arc_tolerance);
GMEXPORT double __EXT_NATIVE__clipper_shape_stroke(double shape, double width, double join, double end, double miter_limit, double arc_tolerance);
GMEXPORT double __EXT_NATIVE__clipper_shape_minkowski(double pattern, double path, double difference);
GMEXPORT double __EXT_NATIVE__clipper_shape_simplify(double shape, double epsilon);
GMEXPORT double __EXT_NATIVE__clipper_shape_remove_small(double shape, double min_area);
GMEXPORT double __EXT_NATIVE__clipper_shape_rect_clip(double shape, double x1, double y1, double x2, double y2);
GMEXPORT double __EXT_NATIVE__clipper_shape_translate(double shape, double dx, double dy);
GMEXPORT double __EXT_NATIVE__clipper_shape_scale(double shape, double scale_x, double scale_y, double x, double y);
GMEXPORT double __EXT_NATIVE__clipper_shape_rotate(double shape, double angle, double x, double y);
GMEXPORT double __EXT_NATIVE__clipper_shape_get_info(double shape, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__clipper_shape_area(double shape);
GMEXPORT double __EXT_NATIVE__clipper_shape_path_count(double shape);
GMEXPORT double __EXT_NATIVE__clipper_shape_point_count(double shape);
GMEXPORT double __EXT_NATIVE__clipper_shape_get_bounds(double shape, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__clipper_shape_contains_point(double shape, double x, double y);
GMEXPORT double __EXT_NATIVE__clipper_shape_path_area(double shape, double index);
GMEXPORT double __EXT_NATIVE____clipper_shape_add_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____clipper_hold_paths(double shape, double what, double number);
GMEXPORT double __EXT_NATIVE____clipper_hold_triangles(double shape, double number);
GMEXPORT double __EXT_NATIVE____clipper_hold_vertices(double shape, double colour, double alpha, double u_scale, double v_scale, double u_offset, double v_offset, double lines);
GMEXPORT double __EXT_NATIVE____clipper_hold_save(double shape);
GMEXPORT double __EXT_NATIVE____clipper_held_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____clipper_shape_load(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____clipper_hold_d_boolean(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____clipper_hold_d_offset(char* __arg_buffer, double __arg_buffer_length);

