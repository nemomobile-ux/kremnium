if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
    cmake_minimum_required(VERSION 3.16)
    project(kremnium-office-example LANGUAGES CXX)

    set(CMAKE_CXX_STANDARD 17)
    set(CMAKE_CXX_STANDARD_REQUIRED ON)

    find_package(Qt6 COMPONENTS Core Gui Qml Quick REQUIRED)
endif()

add_executable(kremnium-office
    main.cpp
)

target_compile_definitions(kremnium-office PRIVATE
    KREMNIUM_OFFICE_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
    SAILFISH_OFFICE_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/../../../sailfish-office"
)

target_link_libraries(kremnium-office
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
)

install(TARGETS kremnium-office RUNTIME
    DESTINATION ${CMAKE_INSTALL_BINDIR})
