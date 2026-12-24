/**
 * @function_partial clipper_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial clipper_library_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial clipper_is_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial clipper_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial clipper_set_scale
 * @param {Real} scale
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_get_scale
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shutdown
 * @function_end
 */

/**
 * @function_partial clipper_shape_create
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_destroy
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_exists
 * @param {Real} shape
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial clipper_shape_copy
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_clear
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_set_fill
 * @param {Real} shape
 * @param {Real} fill
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_get_fill
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_add_rect
 * @param {Real} shape
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} x2
 * @param {Real} y2
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_add_circle
 * @param {Real} shape
 * @param {Real} x
 * @param {Real} y
 * @param {Real} radius
 * @param {Real} segments
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_add_ellipse
 * @param {Real} shape
 * @param {Real} x
 * @param {Real} y
 * @param {Real} radius_x
 * @param {Real} radius_y
 * @param {Real} segments
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_add_polygon
 * @param {Real} shape
 * @param {Real} x
 * @param {Real} y
 * @param {Real} radius
 * @param {Real} sides
 * @param {Real} angle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_add_shape
 * @param {Real} shape
 * @param {Real} from
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_boolean
 * @param {Real} a
 * @param {Real} b
 * @param {Real} op
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_apply
 * @param {Real} a
 * @param {Real} b
 * @param {Real} op
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_union_self
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_intersects
 * @param {Real} a
 * @param {Real} b
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial clipper_shape_offset
 * @param {Real} shape
 * @param {Real} delta
 * @param {Real} join
 * @param {Real} end
 * @param {Real} miter_limit
 * @param {Real} arc_tolerance
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_stroke
 * @param {Real} shape
 * @param {Real} width
 * @param {Real} join
 * @param {Real} end
 * @param {Real} miter_limit
 * @param {Real} arc_tolerance
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_minkowski
 * @param {Real} pattern
 * @param {Real} path
 * @param {Bool} difference
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_simplify
 * @param {Real} shape
 * @param {Real} epsilon
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_remove_small
 * @param {Real} shape
 * @param {Real} min_area
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_rect_clip
 * @param {Real} shape
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} x2
 * @param {Real} y2
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_translate
 * @param {Real} shape
 * @param {Real} dx
 * @param {Real} dy
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_scale
 * @param {Real} shape
 * @param {Real} scale_x
 * @param {Real} scale_y
 * @param {Real} x
 * @param {Real} y
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_rotate
 * @param {Real} shape
 * @param {Real} angle
 * @param {Real} x
 * @param {Real} y
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_get_info
 * @param {Real} shape
 * @returns {Struct.ClipperInfo}
 * @function_end
 */

/**
 * @function_partial clipper_shape_area
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_path_count
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_point_count
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial clipper_shape_get_bounds
 * @param {Real} shape
 * @returns {Array[Real]}
 * @function_end
 */

/**
 * @function_partial clipper_shape_contains_point
 * @param {Real} shape
 * @param {Real} x
 * @param {Real} y
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial clipper_shape_path_area
 * @param {Real} shape
 * @param {Real} index
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __clipper_shape_add_buffer
 * @param {Real} shape
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} count
 * @param {Real} number
 * @param {Bool} open
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __clipper_hold_paths
 * @param {Real} shape
 * @param {Real} what
 * @param {Real} number
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __clipper_hold_triangles
 * @param {Real} shape
 * @param {Real} number
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __clipper_hold_vertices
 * @param {Real} shape
 * @param {Real} colour
 * @param {Real} alpha
 * @param {Real} u_scale
 * @param {Real} v_scale
 * @param {Real} u_offset
 * @param {Real} v_offset
 * @param {Bool} lines
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __clipper_hold_save
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __clipper_held_read
 * @param {Buffer} destination
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __clipper_shape_load
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __clipper_hold_d_boolean
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Real} op
 * @param {Real} fill
 * @param {Real} precision
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __clipper_hold_d_offset
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Real} delta
 * @param {Real} join
 * @param {Real} end
 * @param {Real} miter_limit
 * @param {Real} arc_tolerance
 * @param {Real} precision
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial ClipperInfo
 * @member {Real} paths
 * @member {Real} open_paths
 * @member {Real} points
 * @member {Real} polygons
 * @member {Real} holes
 * @member {Real} area
 * @member {Real} fill
 * @member {Array[Real]} bounds
 * @struct_end
 */

/**
 * @enum_partial ClipperError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member OutOfMemory
 * @member BufferTooSmall
 * @member InvalidData
 * @member NotPossible
 * @enum_end
 */

/**
 * @enum_partial ClipperOp
 * @member Intersection
 * @member Union
 * @member Difference
 * @member Xor
 * @enum_end
 */

/**
 * @enum_partial ClipperFill
 * @member EvenOdd
 * @member NonZero
 * @member Positive
 * @member Negative
 * @enum_end
 */

/**
 * @enum_partial ClipperJoin
 * @member Square
 * @member Bevel
 * @member Round
 * @member Miter
 * @enum_end
 */

/**
 * @enum_partial ClipperEnd
 * @member Polygon
 * @member Joined
 * @member Butt
 * @member Square
 * @member Round
 * @enum_end
 */

/**
 * @enum_partial ClipperNumber
 * @member F32
 * @member F64
 * @member S32
 * @enum_end
 */

/**
 * @enum_partial ClipperPaths
 * @member Closed
 * @member Open
 * @member Polygons
 * @enum_end
 */

