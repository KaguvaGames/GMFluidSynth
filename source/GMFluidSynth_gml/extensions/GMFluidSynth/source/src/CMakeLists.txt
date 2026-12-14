set(SRC_DIR ${CMAKE_CURRENT_LIST_DIR})

# =============================================================================
# GameMaker iOS integration (optional)
# =============================================================================
set(EXT_GM_XCODEPROJ_OVERRIDE "/ABS/PATH/TO/GAME.xcodeproj" CACHE STRING "" FORCE)
set(EXT_GM_APP_TARGET_OVERRIDE "" CACHE STRING "" FORCE)

# =============================================================================
# Public headers for Apple XCFramework packaging
# =============================================================================
set(EXT_PUBLIC_HEADERS_IOS
    "${CMAKE_SOURCE_DIR}/src/ios/${PROJECT_NAME}_ios.h;${CMAKE_SOURCE_DIR}/code_gen/ios/${PROJECT_NAME}Internal_ios.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the iOS xcframework")

set(EXT_PUBLIC_HEADERS_TVOS
    "${CMAKE_SOURCE_DIR}/src/tvos/${PROJECT_NAME}_tvos.h;${CMAKE_SOURCE_DIR}/code_gen/tvos/${PROJECT_NAME}Internal_tvos.h"
    CACHE STRING "Semicolon-separated list of public headers to embed in the tvOS xcframework")

# =============================================================================
# Sources: one engine (src/native) on every platform; iOS adds its Objective-C++ entry points.
# =============================================================================
file(GLOB TARGET_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/native/*.cpp")

if(APPLE)
  if(CMAKE_OSX_SYSROOT MATCHES "iphone")
    file(GLOB _IOS_SRCS CONFIGURE_DEPENDS "${SRC_DIR}/ios/*.mm" "${SRC_DIR}/ios/*.cpp")
    list(APPEND TARGET_SRCS ${_IOS_SRCS})
  endif()
  # miniaudio uses CoreAudio through Objective-C on Apple platforms: compiled through an .mm wrapper
  list(REMOVE_ITEM TARGET_SRCS "${SRC_DIR}/native/fs_miniaudio.cpp")
  list(APPEND TARGET_SRCS "${SRC_DIR}/apple/fs_miniaudio_apple.mm")
  target_link_libraries(${PROJECT_NAME} PRIVATE "-framework CoreAudio" "-framework AudioToolbox" "-framework AVFoundation" "-framework Foundation")
endif()

target_sources(${PROJECT_NAME} PRIVATE ${TARGET_SRCS})

# Android 15+ devices may use 16 KB memory pages: NDK r27 still aligns shared libraries for 4 KB by default
if(ANDROID)
  target_link_options(${PROJECT_NAME} PRIVATE "-Wl,-z,max-page-size=16384")
endif()
target_include_directories(${PROJECT_NAME} PRIVATE "${SRC_DIR}" "${SRC_DIR}/native")
