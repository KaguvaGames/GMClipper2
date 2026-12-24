cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: Clipper2 2.0.1 (Boost Software License 1.0) and earcut.hpp 3.2.4 (ISC), with the small patches listed in VERSION.txt.
#  - An OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not absorb the static
#    libraries they link. gmclipper2_names.h gives their namespaces names of our own, so another extension's copy can't clash.
#  - No fused multiply-add: results must be the same on every processor.
# =============================================================================

add_library(ext_third_party INTERFACE)

set(CL_ROOT "${CMAKE_CURRENT_LIST_DIR}")
file(GLOB CL_FILES "${CL_ROOT}/Clipper2/src/*.cpp")
add_library(tp_clipper2 OBJECT ${CL_FILES})
set_target_properties(tp_clipper2 PROPERTIES POSITION_INDEPENDENT_CODE ON CXX_VISIBILITY_PRESET hidden VISIBILITY_INLINES_HIDDEN ON CXX_STANDARD 17)
target_include_directories(tp_clipper2 PRIVATE "${CL_ROOT}" "${CL_ROOT}/Clipper2/include")
target_compile_definitions(tp_clipper2 PRIVATE $<$<NOT:$<CONFIG:Debug>>:NDEBUG>)
if(MSVC)
  target_compile_options(tp_clipper2 PRIVATE /W0 /O2 /fp:precise)
else()
  target_compile_options(tp_clipper2 PRIVATE -w -O3 -ffp-contract=off "-ffile-prefix-map=${CMAKE_SOURCE_DIR}=.")
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_clipper2>)
# SYSTEM: our strict build must not see warnings from the headers
target_include_directories(ext_third_party SYSTEM INTERFACE "${CL_ROOT}" "${CL_ROOT}/Clipper2/include" "${CL_ROOT}/earcut")
if(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE m pthread dl)
endif()
