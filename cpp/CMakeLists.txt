cmake_minimum_required(VERSION 3.16)
project(libcolorcontrast VERSION 1.0.0 LANGUAGES CXX)

# This file lets CMake projects and vcpkg build the library. The build2
# files next to it stay the main build for cppget.org.

include(GNUInstallDirs)
include(CMakePackageConfigHelpers)

option(COLORCONTRAST_BUILD_TESTS "Build the tests" ${PROJECT_IS_TOP_LEVEL})

math(EXPR COLORCONTRAST_VERSION_NUMBER
  "${PROJECT_VERSION_MAJOR} * 100000000000000 + ${PROJECT_VERSION_MINOR} * 1000000000 + ${PROJECT_VERSION_PATCH} * 10000")
configure_file(version.cmake.in
  "${CMAKE_CURRENT_BINARY_DIR}/include/libcolorcontrast/version.hxx" @ONLY)

add_library(colorcontrast libcolorcontrast/colorcontrast.cxx)
add_library(colorcontrast::colorcontrast ALIAS colorcontrast)
target_compile_features(colorcontrast PUBLIC cxx_std_11)
target_include_directories(colorcontrast PUBLIC
  "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}>"
  "$<BUILD_INTERFACE:${CMAKE_CURRENT_BINARY_DIR}/include>"
  "$<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>")
if(BUILD_SHARED_LIBS)
  target_compile_definitions(colorcontrast
    PRIVATE LIBCOLORCONTRAST_SHARED_BUILD
    INTERFACE LIBCOLORCONTRAST_SHARED)
else()
  target_compile_definitions(colorcontrast
    PRIVATE LIBCOLORCONTRAST_STATIC_BUILD
    INTERFACE LIBCOLORCONTRAST_STATIC)
endif()
set_target_properties(colorcontrast PROPERTIES
  VERSION ${PROJECT_VERSION}
  SOVERSION ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR})

install(TARGETS colorcontrast EXPORT colorcontrastTargets
  ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
  LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
  RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES
  libcolorcontrast/colorcontrast.hxx
  libcolorcontrast/export.hxx
  "${CMAKE_CURRENT_BINARY_DIR}/include/libcolorcontrast/version.hxx"
  DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/libcolorcontrast)
install(EXPORT colorcontrastTargets
  NAMESPACE colorcontrast::
  DESTINATION ${CMAKE_INSTALL_DATADIR}/colorcontrast)
configure_package_config_file(colorcontrastConfig.cmake.in
  "${CMAKE_CURRENT_BINARY_DIR}/colorcontrastConfig.cmake"
  INSTALL_DESTINATION ${CMAKE_INSTALL_DATADIR}/colorcontrast)
write_basic_package_version_file(
  "${CMAKE_CURRENT_BINARY_DIR}/colorcontrastConfigVersion.cmake"
  COMPATIBILITY SameMajorVersion)
install(FILES
  "${CMAKE_CURRENT_BINARY_DIR}/colorcontrastConfig.cmake"
  "${CMAKE_CURRENT_BINARY_DIR}/colorcontrastConfigVersion.cmake"
  DESTINATION ${CMAKE_INSTALL_DATADIR}/colorcontrast)

if(COLORCONTRAST_BUILD_TESTS)
  enable_testing()
  add_executable(colorcontrast_tests tests/basics/driver.cxx)
  target_link_libraries(colorcontrast_tests PRIVATE colorcontrast)
  add_test(NAME basics COMMAND colorcontrast_tests)
endif()
