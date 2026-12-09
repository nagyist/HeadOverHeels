cmake_minimum_required(VERSION 3.20 FATAL_ERROR)

project(
    HeadOverHeelsGodot
    VERSION 1.4
    DESCRIPTION "Head over Heels - Godot 4 GDExtension"
    LANGUAGES CXX C
)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Detect architecture
if(CMAKE_SYSTEM_PROCESSOR MATCHES "arm64|aarch64" OR CMAKE_OSX_ARCHITECTURES MATCHES "arm64")
    set(GD_PROCESSOR "arm64")
elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "x86_64|AMD64")
    set(GD_PROCESSOR "x86_64")
else()
    message(FATAL_ERROR "Unsupported processor: ${CMAKE_SYSTEM_PROCESSOR}")
endif()

# Detect platform
if(APPLE)
    set(GD_PLATFORM "macos")
    set(GD_LIBRARY_SUFFIX ".dylib")
    add_compile_options(-fPIC -arch arm64)
    add_link_options(-arch arm64)
elseif(UNIX AND NOT APPLE)
    set(GD_PLATFORM "linux")
    set(GD_LIBRARY_SUFFIX ".so")
    add_compile_options(-fPIC)
elseif(WIN32)
    set(GD_PLATFORM "windows")
    set(GD_LIBRARY_SUFFIX ".dll")
else()
    message(FATAL_ERROR "Unsupported platform")
endif()

# Build type
if(CMAKE_BUILD_TYPE MATCHES "Debug")
    set(GD_BUILD_TYPE "debug")
else()
    set(GD_BUILD_TYPE "release")
endif()

# Set output name WITHOUT extension (CMake will add platform-specific suffix)
set(EXTENSION_OUTPUT_NAME "libgodot_headoverheels.${GD_PLATFORM}.${GD_BUILD_TYPE}.${GD_PROCESSOR}")

# Output directory
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_SOURCE_DIR}/../project/bin")

# GDExtension and godot-cpp paths
set(GODOT_CPP_PATH "${CMAKE_SOURCE_DIR}/godot-cpp")
set(GODOT_HEADERS_PATH "${GODOT_CPP_PATH}/godot-headers")

# Check if godot-cpp exists
if(NOT EXISTS "${GODOT_CPP_PATH}")
    message(WARNING "godot-cpp not found at ${GODOT_CPP_PATH}")
    message(STATUS "You may need to clone it: git clone https://github.com/godotengine/godot-cpp.git")
endif()

# Include godot-cpp library
if(EXISTS "${GODOT_CPP_PATH}/CMakeLists.txt")
    add_subdirectory(${GODOT_CPP_PATH} godot-cpp)
endif()

# Source files for GDExtension
set(SOURCES
    src/hoh_library_init.cpp
    src/GameEngineRenderer.cpp
    src/GameEngineWrapper.cpp
    src/AspectRatioViewport.cpp
)

set(HEADERS
    include/GameEngineRenderer.h
    include/GameEngineWrapper.h
    include/AspectRatioViewport.h
)

# Create the extension library
add_library(headoverheels SHARED ${SOURCES} ${HEADERS})

# Link against godot-cpp
target_link_libraries(headoverheels PUBLIC godot-cpp)

# Include directories
target_include_directories(headoverheels PRIVATE include)
target_include_directories(headoverheels PRIVATE ${GODOT_HEADERS_PATH})

# Platform-specific settings
# CMake will construct: PREFIX + OUTPUT_NAME + SUFFIX
set_target_properties(headoverheels PROPERTIES PREFIX "")

if(APPLE)
    set_target_properties(headoverheels PROPERTIES SUFFIX ".dylib")
    target_compile_options(headoverheels PRIVATE -fvisibility=hidden)
elseif(UNIX)
    set_target_properties(headoverheels PROPERTIES SUFFIX ".so")
    target_compile_options(headoverheels PRIVATE -fvisibility=hidden)
elseif(WIN32)
    set_target_properties(headoverheels PROPERTIES SUFFIX ".dll")
endif()

# Set output name (CMake will add platform-specific suffix)
set_target_properties(headoverheels PROPERTIES OUTPUT_NAME ${EXTENSION_OUTPUT_NAME})

# Compiler flags
if(MSVC)
    target_compile_options(headoverheels PRIVATE /W4)
else()
    target_compile_options(headoverheels PRIVATE -Wall -Wextra -Werror)
endif()

# Debug vs Release
if(CMAKE_BUILD_TYPE MATCHES "Debug")
    target_compile_definitions(headoverheels PRIVATE DEBUG_ENABLED)
    if(MSVC)
        target_compile_options(headoverheels PRIVATE /Od /Zi)
    else()
        target_compile_options(headoverheels PRIVATE -g -O0)
    endif()
else()
    if(NOT MSVC)
        target_compile_options(headoverheels PRIVATE -O3)
    endif()
endif()

message(STATUS "Building for ${GD_PLATFORM} ${GD_PROCESSOR} (${GD_BUILD_TYPE})")
message(STATUS "Output: ${EXTENSION_OUTPUT_NAME}")
