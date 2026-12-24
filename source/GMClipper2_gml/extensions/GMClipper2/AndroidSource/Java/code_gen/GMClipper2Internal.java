package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMClipper2Bridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMClipper2Internal extends RunnerSocial {
    public double __EXT_NATIVE__GMClipper2_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMClipper2_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__clipper_get_version()
    {
        return __EXT_JNI__clipper_get_version();
    }
    public String __EXT_NATIVE__clipper_library_version()
    {
        return __EXT_JNI__clipper_library_version();
    }
    public double __EXT_NATIVE__clipper_is_ready()
    {
        return __EXT_JNI__clipper_is_ready();
    }
    public double __EXT_NATIVE__clipper_last_error_code()
    {
        return __EXT_JNI__clipper_last_error_code();
    }
    public String __EXT_NATIVE__clipper_last_error()
    {
        return __EXT_JNI__clipper_last_error();
    }
    public double __EXT_NATIVE__clipper_set_scale(double scale)
    {
        return __EXT_JNI__clipper_set_scale(scale);
    }
    public double __EXT_NATIVE__clipper_get_scale()
    {
        return __EXT_JNI__clipper_get_scale();
    }
    public double __EXT_NATIVE__clipper_shape_count()
    {
        return __EXT_JNI__clipper_shape_count();
    }
    public double __EXT_NATIVE__clipper_shutdown()
    {
        return __EXT_JNI__clipper_shutdown();
    }
    public double __EXT_NATIVE__clipper_shape_create()
    {
        return __EXT_JNI__clipper_shape_create();
    }
    public double __EXT_NATIVE__clipper_shape_destroy(double shape)
    {
        return __EXT_JNI__clipper_shape_destroy(shape);
    }
    public double __EXT_NATIVE__clipper_shape_exists(double shape)
    {
        return __EXT_JNI__clipper_shape_exists(shape);
    }
    public double __EXT_NATIVE__clipper_shape_copy(double shape)
    {
        return __EXT_JNI__clipper_shape_copy(shape);
    }
    public double __EXT_NATIVE__clipper_shape_clear(double shape)
    {
        return __EXT_JNI__clipper_shape_clear(shape);
    }
    public double __EXT_NATIVE__clipper_shape_set_fill(double shape, double fill)
    {
        return __EXT_JNI__clipper_shape_set_fill(shape, fill);
    }
    public double __EXT_NATIVE__clipper_shape_get_fill(double shape)
    {
        return __EXT_JNI__clipper_shape_get_fill(shape);
    }
    public double __EXT_NATIVE__clipper_shape_add_rect(double shape, double x1, double y1, double x2, double y2)
    {
        return __EXT_JNI__clipper_shape_add_rect(shape, x1, y1, x2, y2);
    }
    public double __EXT_NATIVE__clipper_shape_add_circle(double shape, double x, double y, double radius, double segments)
    {
        return __EXT_JNI__clipper_shape_add_circle(shape, x, y, radius, segments);
    }
    public double __EXT_NATIVE__clipper_shape_add_ellipse(double shape, double x, double y, double radius_x, double radius_y, double segments)
    {
        return __EXT_JNI__clipper_shape_add_ellipse(shape, x, y, radius_x, radius_y, segments);
    }
    public double __EXT_NATIVE__clipper_shape_add_polygon(double shape, double x, double y, double radius, double sides, double angle)
    {
        return __EXT_JNI__clipper_shape_add_polygon(shape, x, y, radius, sides, angle);
    }
    public double __EXT_NATIVE__clipper_shape_add_shape(double shape, double from)
    {
        return __EXT_JNI__clipper_shape_add_shape(shape, from);
    }
    public double __EXT_NATIVE__clipper_shape_boolean(double a, double b, double op)
    {
        return __EXT_JNI__clipper_shape_boolean(a, b, op);
    }
    public double __EXT_NATIVE__clipper_shape_apply(double a, double b, double op)
    {
        return __EXT_JNI__clipper_shape_apply(a, b, op);
    }
    public double __EXT_NATIVE__clipper_shape_union_self(double shape)
    {
        return __EXT_JNI__clipper_shape_union_self(shape);
    }
    public double __EXT_NATIVE__clipper_shape_intersects(double a, double b)
    {
        return __EXT_JNI__clipper_shape_intersects(a, b);
    }
    public double __EXT_NATIVE__clipper_shape_offset(double shape, double delta, double join, double end, double miter_limit, double arc_tolerance)
    {
        return __EXT_JNI__clipper_shape_offset(shape, delta, join, end, miter_limit, arc_tolerance);
    }
    public double __EXT_NATIVE__clipper_shape_stroke(double shape, double width, double join, double end, double miter_limit, double arc_tolerance)
    {
        return __EXT_JNI__clipper_shape_stroke(shape, width, join, end, miter_limit, arc_tolerance);
    }
    public double __EXT_NATIVE__clipper_shape_minkowski(double pattern, double path, double difference)
    {
        return __EXT_JNI__clipper_shape_minkowski(pattern, path, difference);
    }
    public double __EXT_NATIVE__clipper_shape_simplify(double shape, double epsilon)
    {
        return __EXT_JNI__clipper_shape_simplify(shape, epsilon);
    }
    public double __EXT_NATIVE__clipper_shape_remove_small(double shape, double min_area)
    {
        return __EXT_JNI__clipper_shape_remove_small(shape, min_area);
    }
    public double __EXT_NATIVE__clipper_shape_rect_clip(double shape, double x1, double y1, double x2, double y2)
    {
        return __EXT_JNI__clipper_shape_rect_clip(shape, x1, y1, x2, y2);
    }
    public double __EXT_NATIVE__clipper_shape_translate(double shape, double dx, double dy)
    {
        return __EXT_JNI__clipper_shape_translate(shape, dx, dy);
    }
    public double __EXT_NATIVE__clipper_shape_scale(double shape, double scale_x, double scale_y, double x, double y)
    {
        return __EXT_JNI__clipper_shape_scale(shape, scale_x, scale_y, x, y);
    }
    public double __EXT_NATIVE__clipper_shape_rotate(double shape, double angle, double x, double y)
    {
        return __EXT_JNI__clipper_shape_rotate(shape, angle, x, y);
    }
    public double __EXT_NATIVE__clipper_shape_get_info(double shape, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__clipper_shape_get_info(shape, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__clipper_shape_area(double shape)
    {
        return __EXT_JNI__clipper_shape_area(shape);
    }
    public double __EXT_NATIVE__clipper_shape_path_count(double shape)
    {
        return __EXT_JNI__clipper_shape_path_count(shape);
    }
    public double __EXT_NATIVE__clipper_shape_point_count(double shape)
    {
        return __EXT_JNI__clipper_shape_point_count(shape);
    }
    public double __EXT_NATIVE__clipper_shape_get_bounds(double shape, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__clipper_shape_get_bounds(shape, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__clipper_shape_contains_point(double shape, double x, double y)
    {
        return __EXT_JNI__clipper_shape_contains_point(shape, x, y);
    }
    public double __EXT_NATIVE__clipper_shape_path_area(double shape, double index)
    {
        return __EXT_JNI__clipper_shape_path_area(shape, index);
    }
    public double __EXT_NATIVE____clipper_shape_add_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____clipper_shape_add_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____clipper_hold_paths(double shape, double what, double number)
    {
        return __EXT_JNI____clipper_hold_paths(shape, what, number);
    }
    public double __EXT_NATIVE____clipper_hold_triangles(double shape, double number)
    {
        return __EXT_JNI____clipper_hold_triangles(shape, number);
    }
    public double __EXT_NATIVE____clipper_hold_vertices(double shape, double colour, double alpha, double u_scale, double v_scale, double u_offset, double v_offset, double lines)
    {
        return __EXT_JNI____clipper_hold_vertices(shape, colour, alpha, u_scale, v_scale, u_offset, v_offset, lines);
    }
    public double __EXT_NATIVE____clipper_hold_save(double shape)
    {
        return __EXT_JNI____clipper_hold_save(shape);
    }
    public double __EXT_NATIVE____clipper_held_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____clipper_held_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____clipper_shape_load(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____clipper_shape_load(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____clipper_hold_d_boolean(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____clipper_hold_d_boolean(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____clipper_hold_d_offset(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____clipper_hold_d_offset(__arg_buffer, __arg_buffer_length);
    }
}