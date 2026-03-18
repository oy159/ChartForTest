#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QtQml>
#include <QIcon>
#include <QLoggingCategory>

#include "MainBackend.h"

int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);

    QLoggingCategory::setFilterRules(QStringLiteral(
        "qt.multimedia.ffmpeg.*=false\n"
        "qt.multimedia.audio.*=false\n"
        "qt.multimedia.playback.*=false\n"
        "qt.multimedia.video.*=false\n"
    ));

    // 设置应用程序图标
    app.setWindowIcon(QIcon(":/new/prefix1/fonts/icon.ico"));

    qDebug() << "=== Listing Available Resources ===";
    QDirIterator it(":", QDirIterator::Subdirectories);
    while (it.hasNext()) {
        QString resourcePath = it.next();
        if (resourcePath.contains("ChartTest", Qt::CaseInsensitive)) {
            qDebug() << "Found:" << resourcePath;
        }
    }
    qDebug() << "===================================";
    QQmlApplicationEngine engine;
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.load(QUrl("qrc:/ChartTest/ChartGrid.qml"));
    MainBackend::instance(engine.rootObjects().first());
    auto mainBackend = getMainBackend();

    return app.exec();
}
