# The org.nemomobile URIs of Sailfish OS apps: the modules only re-export the Nemo ones.
foreach(module notifications configuration)
    configure_file(${module}/qmldir ${CMAKE_BINARY_DIR}/org/nemomobile/${module}/qmldir COPYONLY)
    install(FILES ${module}/qmldir
        DESTINATION ${QT_INSTALL_QML}/org/nemomobile/${module})
endforeach()
