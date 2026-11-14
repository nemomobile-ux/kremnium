#include <QDebug>
#include <QDir>
#include <QFileInfo>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QUrl>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("kremnium-office"));

    QQmlApplicationEngine engine;

    const QString appDir = QFileInfo(QString::fromUtf8(argv[0])).absolutePath();
    const QString cwd = QDir::currentPath();

    QStringList searchDirs = {appDir, QDir(appDir).filePath(QStringLiteral("..")), cwd};
    searchDirs << QDir(appDir).filePath(QStringLiteral("../.."));
#ifdef KREMNIUM_OFFICE_SOURCE_DIR
    searchDirs << QStringLiteral(KREMNIUM_OFFICE_SOURCE_DIR);
#endif
#ifdef SAILFISH_OFFICE_SOURCE_DIR
    searchDirs << QStringLiteral(SAILFISH_OFFICE_SOURCE_DIR);
    searchDirs << QDir(QStringLiteral(SAILFISH_OFFICE_SOURCE_DIR)).filePath(QStringLiteral("qml"));
    searchDirs << QDir(QStringLiteral(SAILFISH_OFFICE_SOURCE_DIR)).filePath(QStringLiteral("plugin"));
#endif

    QStringList importPaths = engine.importPathList();
    const QString qmlImportPath = QString::fromLocal8Bit(qgetenv("QML_IMPORT_PATH"));
    if (!qmlImportPath.isEmpty()) {
        const QStringList envPaths = qmlImportPath.split(QLatin1Char(':'));
        for (int i = envPaths.size() - 1; i >= 0; --i) {
            if (!envPaths[i].isEmpty())
                importPaths.prepend(envPaths[i]);
        }
    }
    for (int i = searchDirs.size() - 1; i >= 0; --i) {
        importPaths.prepend(searchDirs[i]);
    }
    importPaths.removeDuplicates();
    engine.setImportPathList(importPaths);

    auto findFile = [&](const QString &rel) -> QString {
        for (const QString &dir : searchDirs) {
            const QString p = QDir(dir).filePath(rel);
            if (QFileInfo::exists(p))
                return QDir(p).absolutePath();
        }
        return QString();
    };

    const QString mainQml = findFile(QStringLiteral("main.qml"));
    qInfo() << "kremnium-office: mainQml" << mainQml;
    if (mainQml.isEmpty()) {
        qWarning("kremnium-office: cannot find main.qml");
        return -1;
    }

    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
                     &app, []() { QCoreApplication::exit(-1); }, Qt::QueuedConnection);
    engine.load(QUrl::fromLocalFile(mainQml));
    qInfo() << "kremnium-office: rootObjects after main" << engine.rootObjects().size();

    return app.exec();
}
