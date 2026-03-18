cmake_minimum_required(VERSION 4.0)
project(ChartForTest VERSION 1.0)

set(CMAKE_CXX_STANDARD 20)

# Enable Qt meta-object and resource automation required by qt_add_qml_module
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)


find_package(Qt6 REQUIRED COMPONENTS Quick Multimedia Network)

qt_add_executable(ChartForTest
        main.cpp
        MainBackend.cpp
        MainBackend.h
        TCPClient.cpp
        TCPClient.h
)

file(GLOB QML_COMPONENTS CONFIGURE_DEPENDS RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} "components/*.qml")
file(GLOB QML_PAGES CONFIGURE_DEPENDS RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} "pages/*.qml")

qt_add_qml_module(ChartForTest
        URI ChartTest
        VERSION 1.0
        SOURCES
            ChartBackend.h
            ChartBackend.cpp
        QML_FILES
            Main.qml
            TestAreaChart.qml
            ChartGrid.qml
            ${QML_COMPONENTS}
            ${QML_PAGES}
)

qt_add_resources(APP_RESOURCES
        src.qrc
)

target_sources(ChartForTest PRIVATE ${APP_RESOURCES})

set_target_properties(ChartForTest PROPERTIES
        MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
        MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
        MACOSX_BUNDLE TRUE
        WIN32_EXECUTABLE TRUE
)

target_link_libraries(ChartForTest
        PRIVATE Qt6::Quick Qt6::Multimedia Qt6::Network
)
