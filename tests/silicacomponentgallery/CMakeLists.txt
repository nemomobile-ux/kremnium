if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
    cmake_minimum_required(VERSION 3.16)
    project(kremnium-silicacomponentgallery-example LANGUAGES CXX)

    set(CMAKE_CXX_STANDARD 17)
    set(CMAKE_CXX_STANDARD_REQUIRED ON)

    find_package(Qt6 COMPONENTS Core Gui Qml Quick REQUIRED)
    include(GNUInstallDirs)
endif()

add_executable(kremnium-silicacomponentgallery
    main.cpp
)

target_compile_definitions(kremnium-silicacomponentgallery PRIVATE
    KREMNIUM_GALLERY_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
)

target_link_libraries(kremnium-silicacomponentgallery
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
)

# The program looks for componentgallery.qml and pages/ next to itself
set(GALLERY_INSTALL_DIR ${CMAKE_INSTALL_LIBEXECDIR}/kremnium-silicacomponentgallery)
install(TARGETS kremnium-silicacomponentgallery RUNTIME
    DESTINATION ${GALLERY_INSTALL_DIR})
install(FILES componentgallery.qml
    DESTINATION ${GALLERY_INSTALL_DIR})
install(DIRECTORY pages
    DESTINATION ${GALLERY_INSTALL_DIR})
install(FILES kremnium-silicacomponentgallery.desktop
    DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
install(FILES kremnium-silicacomponentgallery.svg
    DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps)
