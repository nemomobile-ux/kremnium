// SPDX-License-Identifier: LGPL-2.1-or-later
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickItem>
#include <QQuickView>
#include <QtTest>

class tst_Views : public QObject {
    Q_OBJECT

private slots:
    void listMethodsFromCpp();
    void horizontalListFromCpp();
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

// harbour-books: the page in the middle of a horizontal list, and a jump to a page with ListView.Center
void tst_Views::horizontalListFromCpp()
{
    // Shown: the list creates the pages only when it lays out
    QQuickView view;
    view.engine()->addImportPath(QStringLiteral(KREMNIUM_IMPORT_DIR));
    view.setSource(QUrl::fromLocalFile(QStringLiteral(TEST_DATA_DIR "/views.qml")));
    QVERIFY(view.rootObject());
    view.show();
    QVERIFY(QTest::qWaitForWindowExposed(&view));
    QObject* row = view.rootObject()->findChild<QObject*>(QStringLiteral("row"));
    QVERIFY(row);

    QCOMPARE(row->property("contentWidth").toReal(), 10 * 480.0 + 9 * 10.0);
    QVERIFY(QMetaObject::invokeMethod(row, "positionViewAtIndex", Q_ARG(int, 3), Q_ARG(int, 1)));
    QCOMPARE(row->property("contentX").toReal(), 3 * 490.0);
    QCOMPARE(row->property("contentY").toReal(), 0.0);

    int index = -1;
    const qreal x = row->property("contentX").toReal() + 240.0;
    const qreal y = 200.0;
    QVERIFY(QMetaObject::invokeMethod(row, "indexAt", Q_RETURN_ARG(int, index), Q_ARG(qreal, x), Q_ARG(qreal, y)));
    QCOMPARE(index, 3);
}

QTEST_MAIN(tst_Views)

#include "tst_views.moc"
