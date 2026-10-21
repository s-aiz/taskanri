cmake_minimum_required(VERSION 3.16)

project(taskanri VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.4 REQUIRED COMPONENTS Quick Sql)

qt_standard_project_setup()

qt_add_executable(apptaskanri
    main.cpp
    src/model/TaskListModel.cpp
    src/model/TaskFilterProxyModel.cpp
    src/viewmodel/TaskViewModel.cpp
    src/repository/TaskRepository.cpp
    src/model/Task.h
    src/model/TaskListModel.h
    src/model/TaskFilterProxyModel.h
    src/viewmodel/TaskViewModel.h
    src/repository/TaskRepository.h
)

qt_add_qml_module(apptaskanri
    URI taskanri
    VERSION 1.0
    QML_FILES
        Main.qml
        qml/components/TaskDialog.qml
        qml/components/TaskItem.qml
        RESOURCES
            qml/assets/icons/delete.svg
            qml/assets/icons/edit.svg
            qml/assets/icons/filter.svg
            qml/assets/icons/sort.svg
            qml/assets/icons/add.svg
            qml/assets/icons/calendar.svg
            qml/assets/icons/arrows.svg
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
    PRIVATE Qt6::Quick Qt6::Sql
)

include(GNUInstallDirs)
install(TARGETS apptaskanri
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
