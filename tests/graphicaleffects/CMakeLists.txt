find_package(Qt6 COMPONENTS QuickTest REQUIRED)

add_executable(tst_graphicaleffects tst_graphicaleffects.cpp)
target_compile_definitions(tst_graphicaleffects PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(tst_graphicaleffects PRIVATE Qt6::QuickTest)

# imports/ holds a stub Qt5Compat.GraphicalEffects, so the test runs without Qt5Compat installed.
add_test(NAME tst_graphicaleffects COMMAND tst_graphicaleffects
    -import ${CMAKE_BINARY_DIR}
    -import ${CMAKE_CURRENT_SOURCE_DIR}/imports)
set_tests_properties(tst_graphicaleffects PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
