find_package(Qt6 COMPONENTS QuickTest REQUIRED)

add_executable(tst_flickable tst_flickable.cpp)
target_compile_definitions(tst_flickable PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(tst_flickable PRIVATE Qt6::QuickTest)

add_test(NAME tst_flickable COMMAND tst_flickable -import ${CMAKE_BINARY_DIR})
set_tests_properties(tst_flickable PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
