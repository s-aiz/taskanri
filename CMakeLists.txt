cmake_minimum_required(VERSION 3.16)

project(taskanri VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Quick Sql Widgets)

qt_standard_project_setup()

if(Qt6_VERSION VERSION_GREATER_EQUAL "6.8.0")
    qt_policy(SET QTP0001 NEW)
    qt_policy(SET QTP0004 NEW)
endif()

qt_add_executable(apptaskanri
    main.cpp
    src/model/TaskListModel.cpp
    src/model/TaskFilterProxyModel.cpp
    src/viewmodel/TaskViewModel.cpp
    src/repository/TaskRepository.cpp
    src/service/ExportService.cpp
    src/service/ImportService.cpp
    src/service/TaskJsonCodec.cpp
    src/service/TaskFileAccess.h
    src/service/TaskDatabasePersistence.h
    src/model/Task.h
    src/model/TaskListModel.h
    src/model/TaskFilterProxyModel.h
    src/viewmodel/TaskViewModel.h
    src/repository/TaskRepository.h
    src/service/ExportService.h
    src/service/ImportService.h
    src/service/TaskJsonCodec.h
)

if(WIN32 AND NOT EMSCRIPTEN)
    set(APP_ICON_FILE "${CMAKE_CURRENT_SOURCE_DIR}/qml/assets/icons/kokeko.ico")
    configure_file(windows_icon.rc.in windows_icon.rc @ONLY)
    target_sources(apptaskanri PRIVATE "${CMAKE_CURRENT_BINARY_DIR}/windows_icon.rc")
endif()

if(EMSCRIPTEN)
    target_compile_definitions(apptaskanri PRIVATE TASKANRI_WASM_BUILD)
    target_sources(apptaskanri PRIVATE src/service/TaskFileAccessWasm.cpp)
    target_sources(apptaskanri PRIVATE src/service/TaskDatabasePersistenceWasm.cpp)
    target_link_libraries(apptaskanri PRIVATE "-lidbfs.js")
    target_link_options(apptaskanri PRIVATE "-sFORCE_FILESYSTEM")
else()
    target_sources(apptaskanri PRIVATE src/service/TaskFileAccessNative.cpp)
    target_sources(apptaskanri PRIVATE src/service/TaskDatabasePersistenceNative.cpp)
endif()

set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

qt_add_qml_module(apptaskanri
    URI taskanri
    VERSION 1.0
    QML_FILES
        Theme.qml
        Main.qml
        qml/components/BaseDialog.qml
        qml/components/MessageDialog.qml
        qml/components/SubmitDialog.qml
        qml/components/ConfirmDialog.qml
        qml/components/DeleteConfirmDialog.qml
        qml/components/BaseButton.qml
        qml/components/RepeatingButton.qml
        qml/components/IconButton.qml
        qml/components/TaskItem.qml
        qml/components/FocusModeDialog.qml
        qml/components/MotivationalCharacter.qml
        qml/components/CharacterSpeechBubble.qml
        qml/components/CompletionEffects.qml
        qml/components/PetCharacter.qml
        qml/components/PetSprite.qml
        qml/components/PetStatusText.qml
        qml/components/SettingsDialog.qml
        qml/components/ThemeSelectionDialog.qml
        qml/components/StorageStartupError.qml
        RESOURCES
            qml/assets/icons/kokeko.ico
            qml/assets/icons/delete.svg
            qml/assets/icons/delete-white.svg
            qml/assets/icons/edit.svg
            qml/assets/icons/edit-white.svg
            qml/assets/icons/filter.svg
            qml/assets/icons/sort.svg
            qml/assets/icons/add.svg
            qml/assets/icons/calendar.svg
            qml/assets/icons/arrows.svg
            qml/assets/icons/palette.svg
            qml/assets/icons/bird.svg
            qml/assets/icons/gear.svg
            qml/assets/icons/export.svg
            qml/assets/icons/import.svg
            qml/assets/icons/kokeko.svg
            qml/assets/icons/kokeko-white.svg
            qml/assets/images/awakeflat.png
            qml/assets/images/food1.png
            qml/assets/images/food2.png
            qml/assets/images/jump.png
            qml/assets/images/kokeko.png
            qml/assets/images/prejump.png
            qml/assets/images/sleepflat.png
            qml/assets/images/stand.png
            qml/assets/images/step.png
            qml/assets/images/watch.png
            qml/assets/effects/confetti.svg
            qml/assets/fonts/MPLUS1p-Regular.ttf
            qml/assets/fonts/OFL.txt
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(apptaskanri PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.apptaskanri
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(apptaskanri
    PRIVATE Qt6::Quick Qt6::Sql Qt6::Widgets
)

include(GNUInstallDirs)
install(TARGETS apptaskanri
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
