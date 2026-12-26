find_package(Qt6 COMPONENTS Test REQUIRED)

add_executable(tst_views tst_views.cpp)
target_compile_definitions(tst_views PRIVATE
    TEST_DATA_DIR="${CMAKE_CURRENT_SOURCE_DIR}"
    KREMNIUM_IMPORT_DIR="${CMAKE_BINARY_DIR}")
target_link_libraries(tst_views PRIVATE Qt6::Gui Qt6::Qml Qt6::Quick Qt6::Test)

add_test(NAME tst_views COMMAND tst_views)
set_tests_properties(tst_views PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
