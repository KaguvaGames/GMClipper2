// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMClipper2Internal_ios.h"
#import "native/GMClipper2Internal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMClipper2Internal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMClipper2Internal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__clipper_get_version
{
    return __EXT_NATIVE__clipper_get_version();
}
- (char*)__EXT_NATIVE__clipper_library_version
{
    return __EXT_NATIVE__clipper_library_version();
}
- (double)__EXT_NATIVE__clipper_is_ready
{
    return __EXT_NATIVE__clipper_is_ready();
}
- (double)__EXT_NATIVE__clipper_last_error_code
{
    return __EXT_NATIVE__clipper_last_error_code();
}
- (char*)__EXT_NATIVE__clipper_last_error
{
    return __EXT_NATIVE__clipper_last_error();
}
- (double)__EXT_NATIVE__clipper_set_scale:(double)scale
{
    return __EXT_NATIVE__clipper_set_scale(scale);
}
- (double)__EXT_NATIVE__clipper_get_scale
{
    return __EXT_NATIVE__clipper_get_scale();
}
- (double)__EXT_NATIVE__clipper_shape_count
{
    return __EXT_NATIVE__clipper_shape_count();
}
- (double)__EXT_NATIVE__clipper_shutdown
{
    return __EXT_NATIVE__clipper_shutdown();
}
- (double)__EXT_NATIVE__clipper_shape_create
{
    return __EXT_NATIVE__clipper_shape_create();
}
- (double)__EXT_NATIVE__clipper_shape_destroy:(double)shape
{
    return __EXT_NATIVE__clipper_shape_destroy(shape);
}
- (double)__EXT_NATIVE__clipper_shape_exists:(double)shape
{
    return __EXT_NATIVE__clipper_shape_exists(shape);
}
- (double)__EXT_NATIVE__clipper_shape_copy:(double)shape
{
    return __EXT_NATIVE__clipper_shape_copy(shape);
}
- (double)__EXT_NATIVE__clipper_shape_clear:(double)shape
{
    return __EXT_NATIVE__clipper_shape_clear(shape);
}
- (double)__EXT_NATIVE__clipper_shape_set_fill:(double)shape arg1:(double)fill
{
    return __EXT_NATIVE__clipper_shape_set_fill(shape, fill);
}
- (double)__EXT_NATIVE__clipper_shape_get_fill:(double)shape
{
    return __EXT_NATIVE__clipper_shape_get_fill(shape);
}
- (double)__EXT_NATIVE__clipper_shape_add_rect:(double)shape arg1:(double)x1 arg2:(double)y1 arg3:(double)x2 arg4:(double)y2
{
    return __EXT_NATIVE__clipper_shape_add_rect(shape, x1, y1, x2, y2);
}
- (double)__EXT_NATIVE__clipper_shape_add_circle:(double)shape arg1:(double)x arg2:(double)y arg3:(double)radius arg4:(double)segments
{
    return __EXT_NATIVE__clipper_shape_add_circle(shape, x, y, radius, segments);
}
- (double)__EXT_NATIVE__clipper_shape_add_ellipse:(double)shape arg1:(double)x arg2:(double)y arg3:(double)radius_x arg4:(double)radius_y arg5:(double)segments
{
    return __EXT_NATIVE__clipper_shape_add_ellipse(shape, x, y, radius_x, radius_y, segments);
}
- (double)__EXT_NATIVE__clipper_shape_add_polygon:(double)shape arg1:(double)x arg2:(double)y arg3:(double)radius arg4:(double)sides arg5:(double)angle
{
    return __EXT_NATIVE__clipper_shape_add_polygon(shape, x, y, radius, sides, angle);
}
- (double)__EXT_NATIVE__clipper_shape_add_shape:(double)shape arg1:(double)from
{
    return __EXT_NATIVE__clipper_shape_add_shape(shape, from);
}
- (double)__EXT_NATIVE__clipper_shape_boolean:(double)a arg1:(double)b arg2:(double)op
{
    return __EXT_NATIVE__clipper_shape_boolean(a, b, op);
}
- (double)__EXT_NATIVE__clipper_shape_apply:(double)a arg1:(double)b arg2:(double)op
{
    return __EXT_NATIVE__clipper_shape_apply(a, b, op);
}
- (double)__EXT_NATIVE__clipper_shape_union_self:(double)shape
{
    return __EXT_NATIVE__clipper_shape_union_self(shape);
}
- (double)__EXT_NATIVE__clipper_shape_intersects:(double)a arg1:(double)b
{
    return __EXT_NATIVE__clipper_shape_intersects(a, b);
}
- (double)__EXT_NATIVE__clipper_shape_offset:(double)shape arg1:(double)delta arg2:(double)join arg3:(double)end arg4:(double)miter_limit arg5:(double)arc_tolerance
{
    return __EXT_NATIVE__clipper_shape_offset(shape, delta, join, end, miter_limit, arc_tolerance);
}
- (double)__EXT_NATIVE__clipper_shape_stroke:(double)shape arg1:(double)width arg2:(double)join arg3:(double)end arg4:(double)miter_limit arg5:(double)arc_tolerance
{
    return __EXT_NATIVE__clipper_shape_stroke(shape, width, join, end, miter_limit, arc_tolerance);
}
- (double)__EXT_NATIVE__clipper_shape_minkowski:(double)pattern arg1:(double)path arg2:(double)difference
{
    return __EXT_NATIVE__clipper_shape_minkowski(pattern, path, difference);
}
- (double)__EXT_NATIVE__clipper_shape_simplify:(double)shape arg1:(double)epsilon
{
    return __EXT_NATIVE__clipper_shape_simplify(shape, epsilon);
}
- (double)__EXT_NATIVE__clipper_shape_remove_small:(double)shape arg1:(double)min_area
{
    return __EXT_NATIVE__clipper_shape_remove_small(shape, min_area);
}
- (double)__EXT_NATIVE__clipper_shape_rect_clip:(double)shape arg1:(double)x1 arg2:(double)y1 arg3:(double)x2 arg4:(double)y2
{
    return __EXT_NATIVE__clipper_shape_rect_clip(shape, x1, y1, x2, y2);
}
- (double)__EXT_NATIVE__clipper_shape_translate:(double)shape arg1:(double)dx arg2:(double)dy
{
    return __EXT_NATIVE__clipper_shape_translate(shape, dx, dy);
}
- (double)__EXT_NATIVE__clipper_shape_scale:(double)shape arg1:(double)scale_x arg2:(double)scale_y arg3:(double)x arg4:(double)y
{
    return __EXT_NATIVE__clipper_shape_scale(shape, scale_x, scale_y, x, y);
}
- (double)__EXT_NATIVE__clipper_shape_rotate:(double)shape arg1:(double)angle arg2:(double)x arg3:(double)y
{
    return __EXT_NATIVE__clipper_shape_rotate(shape, angle, x, y);
}
- (double)__EXT_NATIVE__clipper_shape_get_info:(double)shape arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__clipper_shape_get_info(shape, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__clipper_shape_area:(double)shape
{
    return __EXT_NATIVE__clipper_shape_area(shape);
}
- (double)__EXT_NATIVE__clipper_shape_path_count:(double)shape
{
    return __EXT_NATIVE__clipper_shape_path_count(shape);
}
- (double)__EXT_NATIVE__clipper_shape_point_count:(double)shape
{
    return __EXT_NATIVE__clipper_shape_point_count(shape);
}
- (double)__EXT_NATIVE__clipper_shape_get_bounds:(double)shape arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__clipper_shape_get_bounds(shape, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__clipper_shape_contains_point:(double)shape arg1:(double)x arg2:(double)y
{
    return __EXT_NATIVE__clipper_shape_contains_point(shape, x, y);
}
- (double)__EXT_NATIVE__clipper_shape_path_area:(double)shape arg1:(double)index
{
    return __EXT_NATIVE__clipper_shape_path_area(shape, index);
}
- (double)__EXT_NATIVE____clipper_shape_add_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____clipper_shape_add_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____clipper_hold_paths:(double)shape arg1:(double)what arg2:(double)number
{
    return __EXT_NATIVE____clipper_hold_paths(shape, what, number);
}
- (double)__EXT_NATIVE____clipper_hold_triangles:(double)shape arg1:(double)number
{
    return __EXT_NATIVE____clipper_hold_triangles(shape, number);
}
- (double)__EXT_NATIVE____clipper_hold_vertices:(double)shape arg1:(double)colour arg2:(double)alpha arg3:(double)u_scale arg4:(double)v_scale arg5:(double)u_offset arg6:(double)v_offset arg7:(double)lines
{
    return __EXT_NATIVE____clipper_hold_vertices(shape, colour, alpha, u_scale, v_scale, u_offset, v_offset, lines);
}
- (double)__EXT_NATIVE____clipper_hold_save:(double)shape
{
    return __EXT_NATIVE____clipper_hold_save(shape);
}
- (double)__EXT_NATIVE____clipper_held_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____clipper_held_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____clipper_shape_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____clipper_shape_load(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____clipper_hold_d_boolean:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____clipper_hold_d_boolean(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____clipper_hold_d_offset:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____clipper_hold_d_offset(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMClipper2_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMClipper2_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

