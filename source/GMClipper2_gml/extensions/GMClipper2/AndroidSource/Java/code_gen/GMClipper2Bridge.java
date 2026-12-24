package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMClipper2Bridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMClipper2");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMClipper2_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__clipper_get_version();
    public static native String __EXT_JNI__clipper_library_version();
    public static native double __EXT_JNI__clipper_is_ready();
    public static native double __EXT_JNI__clipper_last_error_code();
    public static native String __EXT_JNI__clipper_last_error();
    public static native double __EXT_JNI__clipper_set_scale(double scale);
    public static native double __EXT_JNI__clipper_get_scale();
    public static native double __EXT_JNI__clipper_shape_count();
    public static native double __EXT_JNI__clipper_shutdown();
    public static native double __EXT_JNI__clipper_shape_create();
    public static native double __EXT_JNI__clipper_shape_destroy(double shape);
    public static native double __EXT_JNI__clipper_shape_exists(double shape);
    public static native double __EXT_JNI__clipper_shape_copy(double shape);
    public static native double __EXT_JNI__clipper_shape_clear(double shape);
    public static native double __EXT_JNI__clipper_shape_set_fill(double shape, double fill);
    public static native double __EXT_JNI__clipper_shape_get_fill(double shape);
    public static native double __EXT_JNI__clipper_shape_add_rect(double shape, double x1, double y1, double x2, double y2);
    public static native double __EXT_JNI__clipper_shape_add_circle(double shape, double x, double y, double radius, double segments);
    public static native double __EXT_JNI__clipper_shape_add_ellipse(double shape, double x, double y, double radius_x, double radius_y, double segments);
    public static native double __EXT_JNI__clipper_shape_add_polygon(double shape, double x, double y, double radius, double sides, double angle);
    public static native double __EXT_JNI__clipper_shape_add_shape(double shape, double from);
    public static native double __EXT_JNI__clipper_shape_boolean(double a, double b, double op);
    public static native double __EXT_JNI__clipper_shape_apply(double a, double b, double op);
    public static native double __EXT_JNI__clipper_shape_union_self(double shape);
    public static native double __EXT_JNI__clipper_shape_intersects(double a, double b);
    public static native double __EXT_JNI__clipper_shape_offset(double shape, double delta, double join, double end, double miter_limit, double arc_tolerance);
    public static native double __EXT_JNI__clipper_shape_stroke(double shape, double width, double join, double end, double miter_limit, double arc_tolerance);
    public static native double __EXT_JNI__clipper_shape_minkowski(double pattern, double path, double difference);
    public static native double __EXT_JNI__clipper_shape_simplify(double shape, double epsilon);
    public static native double __EXT_JNI__clipper_shape_remove_small(double shape, double min_area);
    public static native double __EXT_JNI__clipper_shape_rect_clip(double shape, double x1, double y1, double x2, double y2);
    public static native double __EXT_JNI__clipper_shape_translate(double shape, double dx, double dy);
    public static native double __EXT_JNI__clipper_shape_scale(double shape, double scale_x, double scale_y, double x, double y);
    public static native double __EXT_JNI__clipper_shape_rotate(double shape, double angle, double x, double y);
    public static native double __EXT_JNI__clipper_shape_get_info(double shape, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__clipper_shape_area(double shape);
    public static native double __EXT_JNI__clipper_shape_path_count(double shape);
    public static native double __EXT_JNI__clipper_shape_point_count(double shape);
    public static native double __EXT_JNI__clipper_shape_get_bounds(double shape, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__clipper_shape_contains_point(double shape, double x, double y);
    public static native double __EXT_JNI__clipper_shape_path_area(double shape, double index);
    public static native double __EXT_JNI____clipper_shape_add_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____clipper_hold_paths(double shape, double what, double number);
    public static native double __EXT_JNI____clipper_hold_triangles(double shape, double number);
    public static native double __EXT_JNI____clipper_hold_vertices(double shape, double colour, double alpha, double u_scale, double v_scale, double u_offset, double v_offset, double lines);
    public static native double __EXT_JNI____clipper_hold_save(double shape);
    public static native double __EXT_JNI____clipper_held_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____clipper_shape_load(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____clipper_hold_d_boolean(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____clipper_hold_d_offset(ByteBuffer __arg_buffer, double __arg_buffer_length);
}