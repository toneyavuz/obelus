cmake_minimum_required(VERSION 3.16)
project(obelus-whisper LANGUAGES C CXX)

set(CMAKE_POLICY_DEFAULT_CMP0077 NEW)
set(CMAKE_POLICY_DEFAULT_CMP0091 NEW)
set(CMAKE_MSVC_RUNTIME_LIBRARY MultiThreaded)
set(BUILD_SHARED_LIBS OFF)
set(GGML_NATIVE OFF)
set(GGML_OPENMP OFF)
set(WHISPER_BUILD_EXAMPLES OFF)
set(WHISPER_BUILD_SERVER OFF)
set(WHISPER_BUILD_TESTS OFF)
if(CMAKE_SYSTEM_NAME STREQUAL "Linux" AND CMAKE_SYSTEM_PROCESSOR STREQUAL "aarch64")
  set(GGML_CPU_ARM_ARCH "armv8.2-a+dotprod+fp16")
endif()

include(FetchContent)
FetchContent_Declare(whisper
  URL https://github.com/ggml-org/whisper.cpp/archive/refs/tags/b5907.tar.gz
  URL_HASH SHA256=6896da37782405144d9c26160d51bac9eca265dfe6b15c744b25342aa46fd56b
)
FetchContent_MakeAvailable(whisper)

add_executable(obelus-whisper main.cpp)
target_compile_features(obelus-whisper PRIVATE cxx_std_20)
target_compile_options(obelus-whisper PRIVATE $<$<CXX_COMPILER_ID:MSVC>:/utf-8>)
target_link_libraries(obelus-whisper PRIVATE whisper)
