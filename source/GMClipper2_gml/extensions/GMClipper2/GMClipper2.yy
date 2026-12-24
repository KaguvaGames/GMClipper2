{
  "$GMExtension": "",
  "%Name": "GMClipper2",
  "androidactivityinject": null,
  "androidclassname": "GMClipper2",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMClipper2",
  "copyToTargets": -1,
  "description": "2D polygon booleans, offsets and triangles with Clipper2: carve, merge, grow, shrink, outlines, fog of war, vertex buffers",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMClipper2.ext",
      "final": "clipper_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__clipper_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_library_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__clipper_library_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_library_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__clipper_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_set_scale",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} scale\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_set_scale",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_set_scale",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_get_scale",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_get_scale",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_get_scale",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_create",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_copy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_copy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_copy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_clear",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_set_fill",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} fill\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_set_fill",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_set_fill",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_get_fill",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_get_fill",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_get_fill",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_add_rect",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} x1\n@param {Real} y1\n@param {Real} x2\n@param {Real} y2\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_add_rect",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_add_rect",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_add_circle",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} x\n@param {Real} y\n@param {Real} radius\n@param {Real} segments\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_add_circle",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_add_circle",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_add_ellipse",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} x\n@param {Real} y\n@param {Real} radius_x\n@param {Real} radius_y\n@param {Real} segments\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_add_ellipse",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_add_ellipse",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_add_polygon",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} x\n@param {Real} y\n@param {Real} radius\n@param {Real} sides\n@param {Real} angle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_add_polygon",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_add_polygon",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_add_shape",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} from\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_add_shape",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_add_shape",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_boolean",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} a\n@param {Real} b\n@param {Real} op\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_boolean",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_boolean",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_apply",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} a\n@param {Real} b\n@param {Real} op\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_apply",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_apply",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_union_self",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_union_self",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_union_self",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_intersects",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} a\n@param {Real} b\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_intersects",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_intersects",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_offset",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} delta\n@param {Real} join\n@param {Real} end\n@param {Real} miter_limit\n@param {Real} arc_tolerance\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_offset",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_offset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_stroke",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} width\n@param {Real} join\n@param {Real} end\n@param {Real} miter_limit\n@param {Real} arc_tolerance\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_stroke",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_stroke",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_minkowski",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} pattern\n@param {Real} path\n@param {Real} difference\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_minkowski",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_minkowski",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_simplify",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} epsilon\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_simplify",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_simplify",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_remove_small",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} min_area\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_remove_small",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_remove_small",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_rect_clip",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} x1\n@param {Real} y1\n@param {Real} x2\n@param {Real} y2\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_rect_clip",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_rect_clip",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_translate",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} dx\n@param {Real} dy\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_translate",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_translate",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_scale",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} scale_x\n@param {Real} scale_y\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_scale",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_scale",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_rotate",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} angle\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_rotate",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_rotate",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__clipper_shape_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__clipper_shape_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_area",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_area",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_area",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_path_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_path_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_path_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_point_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_point_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_point_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__clipper_shape_get_bounds",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_get_bounds",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__clipper_shape_get_bounds",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_contains_point",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_contains_point",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_contains_point",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "clipper_shape_path_area",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE__clipper_shape_path_area",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "clipper_shape_path_area",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____clipper_shape_add_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____clipper_shape_add_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____clipper_shape_add_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__clipper_hold_paths",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} what\n@param {Real} number\n@returns {Real}",
          "externalName": "__EXT_NATIVE____clipper_hold_paths",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__clipper_hold_paths",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__clipper_hold_triangles",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} number\n@returns {Real}",
          "externalName": "__EXT_NATIVE____clipper_hold_triangles",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__clipper_hold_triangles",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__clipper_hold_vertices",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} colour\n@param {Real} alpha\n@param {Real} u_scale\n@param {Real} v_scale\n@param {Real} u_offset\n@param {Real} v_offset\n@param {Real} lines\n@returns {Real}",
          "externalName": "__EXT_NATIVE____clipper_hold_vertices",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__clipper_hold_vertices",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__clipper_hold_save",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE____clipper_hold_save",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__clipper_hold_save",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____clipper_held_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____clipper_held_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____clipper_held_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____clipper_shape_load",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____clipper_shape_load",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____clipper_shape_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____clipper_hold_d_boolean",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____clipper_hold_d_boolean",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____clipper_hold_d_boolean",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____clipper_hold_d_offset",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____clipper_hold_d_offset",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____clipper_hold_d_offset",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMClipper2_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMClipper2_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMClipper2_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMClipper2.js",
          "name": "GMClipper2.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMClipper2.dll",
          "name": "GMClipper2.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMClipper2.dylib",
          "name": "libGMClipper2.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMClipper2.so",
          "name": "libGMClipper2.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMClipper2.xcframework",
      "embed": 0,
      "name": "GMClipper2.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMClipper2",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMClipper2",
    "path": "folders/GMClipper2.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}