cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: FluidSynth (LGPL-2.1, linked dynamically) + the vendored single-file libraries.
#
#  - FluidSynth's headers are in third_party/fluidsynth/include.
#  - Its libraries are prebuilt from the unmodified v2.6.3 source with tools/build_fluidsynth_* (no audio drivers, no
#    glib, no libsndfile) into third_party/fluidsynth/lib/<platform>. Set FLUIDSYNTH_LIB_ROOT to use another build.
#  - Desktop / Android: the shared library is copied next to ours (dynamic linking keeps the LGPL obligations simple:
#    anyone can replace it with their own build).
#  - miniaudio (MIT-0 / public domain) and stb_vorbis (MIT / public domain) are compiled into our library.
# =============================================================================

add_library(ext_third_party INTERFACE)

target_include_directories(ext_third_party INTERFACE
  "${CMAKE_CURRENT_LIST_DIR}/fluidsynth/include"
  "${CMAKE_CURRENT_LIST_DIR}/vendor/miniaudio"
  "${CMAKE_CURRENT_LIST_DIR}/vendor/stb")

set(_EXT_TP_RUNTIME_DLLS "")

if(NOT FLUIDSYNTH_LIB_ROOT AND DEFINED ENV{FLUIDSYNTH_LIB_ROOT})
  set(FLUIDSYNTH_LIB_ROOT "$ENV{FLUIDSYNTH_LIB_ROOT}")
endif()
if(NOT FLUIDSYNTH_LIB_ROOT)
  set(FLUIDSYNTH_LIB_ROOT "${CMAKE_CURRENT_LIST_DIR}/fluidsynth/lib")
endif()
set(FLUIDSYNTH_LIB_ROOT "${FLUIDSYNTH_LIB_ROOT}" CACHE PATH "Folder with the prebuilt FluidSynth libraries (<platform>/...)")
message(STATUS "[third_party] FLUIDSYNTH_LIB_ROOT = ${FLUIDSYNTH_LIB_ROOT}")

function(_fs_require path)
  if(NOT EXISTS "${path}")
    message(FATAL_ERROR
      "[third_party] FluidSynth library not found: ${path}\n"
      "Build it with the scripts in tools/ (build_fluidsynth_windows.cmd, build_fluidsynth_unix.sh) or set "
      "FLUIDSYNTH_LIB_ROOT (searched: ${FLUIDSYNTH_LIB_ROOT}).")
  endif()
endfunction()

if(WIN32)
  set(_imp "${FLUIDSYNTH_LIB_ROOT}/windows-x64/libfluidsynth-3.lib")
  set(_dll "${FLUIDSYNTH_LIB_ROOT}/windows-x64/libfluidsynth-3.dll")
  _fs_require("${_imp}")
  _fs_require("${_dll}")
  add_library(fluidsynth_lib SHARED IMPORTED GLOBAL)
  set_target_properties(fluidsynth_lib PROPERTIES IMPORTED_IMPLIB "${_imp}" IMPORTED_LOCATION "${_dll}")
  target_link_libraries(ext_third_party INTERFACE fluidsynth_lib)
  list(APPEND _EXT_TP_RUNTIME_DLLS "${_dll}")

elseif(APPLE)
  if((CMAKE_OSX_SYSROOT MATCHES "iphone") OR (CMAKE_SYSTEM_NAME STREQUAL "iOS"))
    # iOS: FluidSynth as a dynamic framework embedded in the app (LGPL: replaceable). Built by build_fluidsynth_unix.sh ios
    if(CMAKE_OSX_SYSROOT MATCHES "simulator")
      set(_fw "${FLUIDSYNTH_LIB_ROOT}/ios-simulator/fluidsynth.framework")
    else()
      set(_fw "${FLUIDSYNTH_LIB_ROOT}/ios-arm64/fluidsynth.framework")
    endif()
    _fs_require("${_fw}")
    get_filename_component(_fw_dir "${_fw}" DIRECTORY)
    target_compile_options(ext_third_party INTERFACE "-F${_fw_dir}")
    target_link_options(ext_third_party INTERFACE "-F${_fw_dir}" "-framework" "fluidsynth")
  else()
    set(_dylib "${FLUIDSYNTH_LIB_ROOT}/macos/libfluidsynth.dylib")
    _fs_require("${_dylib}")
    add_library(fluidsynth_lib SHARED IMPORTED GLOBAL)
    set_target_properties(fluidsynth_lib PROPERTIES IMPORTED_LOCATION "${_dylib}" IMPORTED_SONAME "@loader_path/libfluidsynth.dylib")
    target_link_libraries(ext_third_party INTERFACE fluidsynth_lib)
    list(APPEND _EXT_TP_RUNTIME_DLLS "${_dylib}")
  endif()

elseif(ANDROID)
  set(_so "${FLUIDSYNTH_LIB_ROOT}/android-${CMAKE_ANDROID_ARCH_ABI}/libfluidsynth.so")
  _fs_require("${_so}")
  add_library(fluidsynth_lib SHARED IMPORTED GLOBAL)
  set_target_properties(fluidsynth_lib PROPERTIES IMPORTED_LOCATION "${_so}")
  target_link_libraries(ext_third_party INTERFACE fluidsynth_lib log OpenSLES)
  list(APPEND _EXT_TP_RUNTIME_DLLS "${_so}")

elseif(UNIX)
  set(_so "${FLUIDSYNTH_LIB_ROOT}/linux-x64/libfluidsynth.so")
  _fs_require("${_so}")
  add_library(fluidsynth_lib SHARED IMPORTED GLOBAL)
  set_target_properties(fluidsynth_lib PROPERTIES IMPORTED_LOCATION "${_so}")
  target_link_libraries(ext_third_party INTERFACE fluidsynth_lib pthread dl m)
  list(APPEND _EXT_TP_RUNTIME_DLLS "${_so}")
endif()

set(EXT_TP_RUNTIME_DLLS "${_EXT_TP_RUNTIME_DLLS}" PARENT_SCOPE)
