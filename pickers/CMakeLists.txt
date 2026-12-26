find_package(Qt6 COMPONENTS DBus REQUIRED)

set(QML
    qml/ContentPickerPage.qml
    qml/FilePickerPage.qml
    qml/FolderPicker.qml
    qml/ImagePickerPage.qml
    qml/MultiFilePickerDialog.qml
    qml/MultiImagePickerDialog.qml
    qml/MultiPickerDialog.qml
    qml/MultiVideoPickerDialog.qml
    qml/MusicPickerPage.qml
    qml/PickerPage.qml
    qml/VideoPickerPage.qml)

set_source_files_properties(qml/FolderPicker.qml qml/MultiPickerDialog.qml qml/PickerPage.qml PROPERTIES
    QT_QML_INTERNAL_TYPE TRUE
)

qt6_add_qml_module(kremniumpickersplugin
    URI Sailfish.Pickers
    VERSION 1.0
    PLUGIN_TARGET kremniumpickersplugin
    SOURCES
        portalfilechooser.cpp
        portalfilechooser.h
    QML_FILES
        ${QML}
    OUTPUT_DIRECTORY
        ${CMAKE_BINARY_DIR}/Sailfish/Pickers
)

target_link_libraries(kremniumpickersplugin PUBLIC
    Qt6::Core
    Qt6::DBus
    Qt6::Qml
    Qt6::Quick)

install(TARGETS kremniumpickersplugin
    LIBRARY DESTINATION "${QT_INSTALL_QML}/Sailfish/Pickers"
)
install(FILES
    ${CMAKE_BINARY_DIR}/Sailfish/Pickers/qmldir
    ${CMAKE_BINARY_DIR}/Sailfish/Pickers/kremniumpickersplugin.qmltypes
    DESTINATION ${QT_INSTALL_QML}/Sailfish/Pickers)
