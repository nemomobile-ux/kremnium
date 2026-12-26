// SPDX-License-Identifier: LGPL-2.1-or-later
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QtTest>

class tst_Views : public QObject {
    Q_OBJECT

private slots:
    void listMethodsFromCpp();
};

// harbour-books calls them from C++ (BooksListWatcher)
void tst_Views::listMethodsFromCpp()
{
    QQmlEngine engine;
    engine.addImportPath(QStringLiteral(KREMNIUM_IMPORT_DIR));
    QQmlComponent component(&engine, QUrl::fromLocalFile(QStringLiteral(TEST_DATA_DIR "/views.qml")));
    QScopedPointer<QObject> root(component.create());
    QVERIFY2(root, qPrintable(component.errorString()));
    QObject* list = root->findChild<QObject*>(QStringLiteral("list"));
    QVERIFY(list);

    QVERIFY(QMetaObject::invokeMethod(list, "positionViewAtIndex", Q_ARG(int, 12), Q_ARG(int, 0)));
    QCOMPARE(list->property("contentY").toReal(), 1200.0);

    int index = -1;
    const qreal x = 10.0;
    const qreal y = 1210.0;
    QVERIFY(QMetaObject::invokeMethod(list, "indexAt", Q_RETURN_ARG(int, index), Q_ARG(qreal, x), Q_ARG(qreal, y)));
    QCOMPARE(index, 12);
}

QTEST_MAIN(tst_Views)

#include "tst_views.moc"
