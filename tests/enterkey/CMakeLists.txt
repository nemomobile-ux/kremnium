find_package(Qt6 COMPONENTS Gui Qml QuickTest REQUIRED)

add_executable(tst_enterkey_inputmethod tst_enterkey_inputmethod.cpp)
target_compile_definitions(tst_enterkey_inputmethod PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(tst_enterkey_inputmethod PRIVATE Qt6::Gui Qt6::Qml Qt6::QuickTest)

add_test(NAME tst_enterkey_inputmethod COMMAND tst_enterkey_inputmethod -import ${CMAKE_BINARY_DIR})
set_tests_properties(tst_enterkey_inputmethod PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
