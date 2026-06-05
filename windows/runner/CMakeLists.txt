cmake_minimum_required(VERSION 3.14)
project(ankeshxeditor LANGUAGES CXX)

set(BINARY_NAME "ankeshxeditor")

cmake_policy(SET CMP0063 NEW)

set(CMAKE_INSTALL_RPATH "$ORIGIN/lib")

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>")

if(DEFINED BAZEL_BUILD)
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -DBAZEL_BUILD")
endif()

if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
  set(CMAKE_INSTALL_PREFIX "${CMAKE_BINARY_DIR}/install" CACHE PATH "..." FORCE)
endif()

set(FLUTTER_MANAGED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/flutter")

add_subdirectory(${FLUTTER_MANAGED_DIR})

target_compile_options(${BINARY_NAME} PRIVATE "$<$<NOT:$<CXX_COMPILER_ID:MSVC>>:-Wall>$<$<NOT:$<CXX_COMPILER_ID:MSVC>>:-Wextra>$<$<NOT:$<CXX_COMPILER_ID:MSVC>>:-Wno-unused-parameter>")

target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION=${FLUTTER_VERSION}")

add_custom_command(
    TARGET ${BINARY_NAME} POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E env
    ${FLUTTER_TOOL_DIR}/cmake/..${FLUTTER_ROOT}/bin/flutter
    ${FLUTTER_TOOL_DIR}/cmake/..${FLUTTER_ROOT}/bin/dart
    build-bundle
    ${BINARY_NAME}
    ${CMAKE_BINARY_DIR}
)

include(GNUInstallDirs)
install(TARGETS ${BINARY_NAME} RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
