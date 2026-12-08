# QtGraphicalEffects 1.x for Sailfish OS apps: the module only re-exports Qt5Compat.GraphicalEffects.
configure_file(qmldir ${CMAKE_BINARY_DIR}/QtGraphicalEffects/qmldir COPYONLY)

install(FILES qmldir
    DESTINATION ${QT_INSTALL_QML}/QtGraphicalEffects)
