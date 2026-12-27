add_subdirectory(kremnium-calculator)
add_subdirectory(kremnium-clock)
add_subdirectory(silicacomponentgallery)
add_subdirectory(applicationwindow)

# QML tests: qmltestrunner with the built Sailfish.Silica module first in the import path.
find_program(QMLTESTRUNNER qmltestrunner PATHS ${QT6_INSTALL_PREFIX}/${QT6_INSTALL_BINS} /usr/lib64/qt6/bin /usr/lib/qt6/bin)
if(QMLTESTRUNNER)
    add_test(NAME tst_qml
        COMMAND ${QMLTESTRUNNER} -import ${CMAKE_BINARY_DIR} -input ${CMAKE_CURRENT_SOURCE_DIR}/qml)
    # The Quick Controls style of the Nemo session (lipstick starts apps with it).
    set_tests_properties(tst_qml PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_CONTROLS_STYLE=Nemo;M_THEME_DIR=${CMAKE_CURRENT_SOURCE_DIR}/qml/data/themes")
    # An output scale of 2 (lipstick on a phone): the sizes must not double
    add_test(NAME tst_qml_scale2
        COMMAND ${QMLTESTRUNNER} -import ${CMAKE_BINARY_DIR} -input ${CMAKE_CURRENT_SOURCE_DIR}/qml/tst_theme.qml)
    set_tests_properties(tst_qml_scale2 PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_SCALE_FACTOR=2;QT_QUICK_CONTROLS_STYLE=Nemo;M_THEME_DIR=${CMAKE_CURRENT_SOURCE_DIR}/qml/data/themes")
endif()
add_subdirectory(flickable)
add_subdirectory(components)
add_subdirectory(graphicaleffects)
add_subdirectory(legacy)
add_subdirectory(enterkey)
add_subdirectory(pickers)
add_subdirectory(views)
