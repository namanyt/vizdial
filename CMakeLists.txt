cmake_minimum_required(VERSION 3.20)
project(vizdial VERSION 0.1.1 LANGUAGES CXX)

include(GNUInstallDirs)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Widgets OpenGL OpenGLWidgets)
find_package(KF6WindowSystem QUIET)
find_package(PkgConfig REQUIRED)
pkg_check_modules(FFTW3F REQUIRED IMPORTED_TARGET fftw3f)
pkg_check_modules(LIBPULSE REQUIRED IMPORTED_TARGET libpulse)

add_executable(vizdial
    src/main.cpp
    src/config.cpp
    src/spectrum_feed.cpp
    src/radial_widget.cpp
    resources.qrc
)

target_link_libraries(vizdial PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Widgets
    Qt6::OpenGL
    Qt6::OpenGLWidgets
    PkgConfig::FFTW3F
    PkgConfig::LIBPULSE
)

if(KF6WindowSystem_FOUND)
    target_compile_definitions(vizdial PRIVATE HAVE_KF6_WINDOW_SYSTEM=1)
    target_link_libraries(vizdial PRIVATE KF6::WindowSystem)
endif()

target_compile_options(vizdial PRIVATE -Wall -Wextra)
if(NOT CMAKE_BUILD_TYPE)
    target_compile_options(vizdial PRIVATE -O2)
endif()

install(TARGETS vizdial
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
install(FILES shaders/radial.frag config/config.ini
    DESTINATION ${CMAKE_INSTALL_DATADIR}/vizdial
)
install(FILES data/vizdial.desktop
    DESTINATION ${CMAKE_INSTALL_DATADIR}/applications
)
install(FILES data/vizdial.svg
    DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps
)
install(FILES data/vizdial.png
    DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/256x256/apps
)
install(FILES LICENSE
    DESTINATION ${CMAKE_INSTALL_DATADIR}/licenses/vizdial
)

# User-level launcher for local dev builds: `cmake --build build --target launcher-user`
add_custom_target(launcher-user
    COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/scripts/install-launcher.sh --binary $<TARGET_FILE:vizdial>
    DEPENDS vizdial
    COMMENT "Installing Vizdial launcher for the current user"
    VERBATIM
)
