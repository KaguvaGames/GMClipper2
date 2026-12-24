// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMClipper2Internal : NSObject
- (char*)__EXT_NATIVE__clipper_get_version;
- (char*)__EXT_NATIVE__clipper_library_version;
- (double)__EXT_NATIVE__clipper_is_ready;
- (double)__EXT_NATIVE__clipper_last_error_code;
- (char*)__EXT_NATIVE__clipper_last_error;
- (double)__EXT_NATIVE__clipper_set_scale:(double)scale;
- (double)__EXT_NATIVE__clipper_get_scale;
- (double)__EXT_NATIVE__clipper_shape_count;
- (double)__EXT_NATIVE__clipper_shutdown;
- (double)__EXT_NATIVE__clipper_shape_create;
- (double)__EXT_NATIVE__clipper_shape_destroy:(double)shape;
- (double)__EXT_NATIVE__clipper_shape_exists:(double)shape;
- (double)__EXT_NATIVE__clipper_shape_copy:(double)shape;
- (double)__EXT_NATIVE__clipper_shape_clear:(double)shape;
- (double)__EXT_NATIVE__clipper_shape_set_fill:(double)shape arg1:(double)fill;
- (double)__EXT_NATIVE__clipper_shape_get_fill:(double)shape;
- (double)__EXT_NATIVE__clipper_shape_add_rect:(double)shape arg1:(double)x1 arg2:(double)y1 arg3:(double)x2 arg4:(double)y2;
- (double)__EXT_NATIVE__clipper_shape_add_circle:(double)shape arg1:(double)x arg2:(double)y arg3:(double)radius arg4:(double)segments;
- (double)__EXT_NATIVE__clipper_shape_add_ellipse:(double)shape arg1:(double)x arg2:(double)y arg3:(double)radius_x arg4:(double)radius_y arg5:(double)segments;
- (double)__EXT_NATIVE__clipper_shape_add_polygon:(double)shape arg1:(double)x arg2:(double)y arg3:(double)radius arg4:(double)sides arg5:(double)angle;
- (double)__EXT_NATIVE__clipper_shape_add_shape:(double)shape arg1:(double)from;
- (double)__EXT_NATIVE__clipper_shape_boolean:(double)a arg1:(double)b arg2:(double)op;
- (double)__EXT_NATIVE__clipper_shape_apply:(double)a arg1:(double)b arg2:(double)op;
- (double)__EXT_NATIVE__clipper_shape_union_self:(double)shape;
- (double)__EXT_NATIVE__clipper_shape_intersects:(double)a arg1:(double)b;
- (double)__EXT_NATIVE__clipper_shape_offset:(double)shape arg1:(double)delta arg2:(double)join arg3:(double)end arg4:(double)miter_limit arg5:(double)arc_tolerance;
- (double)__EXT_NATIVE__clipper_shape_stroke:(double)shape arg1:(double)width arg2:(double)join arg3:(double)end arg4:(double)miter_limit arg5:(double)arc_tolerance;
- (double)__EXT_NATIVE__clipper_shape_minkowski:(double)pattern arg1:(double)path arg2:(double)difference;
- (double)__EXT_NATIVE__clipper_shape_simplify:(double)shape arg1:(double)epsilon;
- (double)__EXT_NATIVE__clipper_shape_remove_small:(double)shape arg1:(double)min_area;
- (double)__EXT_NATIVE__clipper_shape_rect_clip:(double)shape arg1:(double)x1 arg2:(double)y1 arg3:(double)x2 arg4:(double)y2;
- (double)__EXT_NATIVE__clipper_shape_translate:(double)shape arg1:(double)dx arg2:(double)dy;
- (double)__EXT_NATIVE__clipper_shape_scale:(double)shape arg1:(double)scale_x arg2:(double)scale_y arg3:(double)x arg4:(double)y;
- (double)__EXT_NATIVE__clipper_shape_rotate:(double)shape arg1:(double)angle arg2:(double)x arg3:(double)y;
- (double)__EXT_NATIVE__clipper_shape_get_info:(double)shape arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__clipper_shape_area:(double)shape;
- (double)__EXT_NATIVE__clipper_shape_path_count:(double)shape;
- (double)__EXT_NATIVE__clipper_shape_point_count:(double)shape;
- (double)__EXT_NATIVE__clipper_shape_get_bounds:(double)shape arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__clipper_shape_contains_point:(double)shape arg1:(double)x arg2:(double)y;
- (double)__EXT_NATIVE__clipper_shape_path_area:(double)shape arg1:(double)index;
- (double)__EXT_NATIVE____clipper_shape_add_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____clipper_hold_paths:(double)shape arg1:(double)what arg2:(double)number;
- (double)__EXT_NATIVE____clipper_hold_triangles:(double)shape arg1:(double)number;
- (double)__EXT_NATIVE____clipper_hold_vertices:(double)shape arg1:(double)colour arg2:(double)alpha arg3:(double)u_scale arg4:(double)v_scale arg5:(double)u_offset arg6:(double)v_offset arg7:(double)lines;
- (double)__EXT_NATIVE____clipper_hold_save:(double)shape;
- (double)__EXT_NATIVE____clipper_held_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____clipper_shape_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____clipper_hold_d_boolean:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____clipper_hold_d_offset:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__GMClipper2_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

