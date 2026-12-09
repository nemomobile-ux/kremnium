find_package(Qt6 COMPONENTS QuickTest REQUIRED)

add_executable(tst_components tst_components.cpp)
target_compile_definitions(tst_components PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(tst_components PRIVATE Qt6::QuickTest)

add_test(NAME tst_components COMMAND tst_components -import ${CMAKE_BINARY_DIR})
set_tests_properties(tst_components PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
