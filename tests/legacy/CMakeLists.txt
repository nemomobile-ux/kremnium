# imports/ holds stubs of Nemo.Notifications and Nemo.Configuration, so the test runs without them installed.
if(QMLTESTRUNNER)
    add_test(NAME tst_legacyuris
        COMMAND ${QMLTESTRUNNER} -import ${CMAKE_BINARY_DIR} -import ${CMAKE_CURRENT_SOURCE_DIR}/imports
            -input ${CMAKE_CURRENT_SOURCE_DIR}/tst_legacyuris.qml)
    set_tests_properties(tst_legacyuris PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
endif()
