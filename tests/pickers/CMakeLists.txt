find_package(Qt6 COMPONENTS DBus Qml QuickTest REQUIRED)
find_program(DBUS_RUN_SESSION dbus-run-session)

add_executable(tst_pickers tst_pickers.cpp)
target_compile_definitions(tst_pickers PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(tst_pickers PRIVATE Qt6::DBus Qt6::Qml Qt6::QuickTest)

# The fake portal and the pickers meet on a private session bus that starts no services
if(DBUS_RUN_SESSION)
    add_test(NAME tst_pickers COMMAND ${DBUS_RUN_SESSION}
        --config-file=${CMAKE_CURRENT_SOURCE_DIR}/session.conf -- $<TARGET_FILE:tst_pickers> -import ${CMAKE_BINARY_DIR})
    set_tests_properties(tst_pickers PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
else()
    message(WARNING "dbus-run-session not found: tst_pickers is not run")
endif()
