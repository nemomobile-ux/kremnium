find_package(Qt6 COMPONENTS Test REQUIRED)

add_executable(tst_applicationwindow tst_applicationwindow.cpp)
target_compile_definitions(tst_applicationwindow PRIVATE
    TEST_DATA_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
    KREMNIUM_IMPORT_DIR="${CMAKE_BINARY_DIR}")
target_link_libraries(tst_applicationwindow PRIVATE Qt6::Gui Qt6::Qml Qt6::Quick Qt6::Test)

# One process per function: a second QML engine crashes in Nemo.Controls (singleton ownership, qtquickcontrols-nemo 6.5.2).
foreach(function rootOfQuickView withoutParent landscapeScreen appCompletedBeforeInitialPage)
    add_test(NAME tst_applicationwindow_${function} COMMAND tst_applicationwindow ${function})
    set_tests_properties(tst_applicationwindow_${function} PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
endforeach()
set_tests_properties(tst_applicationwindow_landscapeScreen PROPERTIES ENVIRONMENT
    "QT_QPA_PLATFORM=offscreen:configfile=${CMAKE_CURRENT_SOURCE_DIR}/landscape-screen.json")
