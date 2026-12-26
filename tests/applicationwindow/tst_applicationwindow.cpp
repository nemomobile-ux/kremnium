#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickItem>
#include <QQuickView>
#include <QQuickWindow>
#include <QScreen>
#include <QtTest>

// ApplicationWindow must work as the root of a QQuickView (libsailfishapp) and on its own
// (QQmlApplicationEngine), where it shows itself in a window.
class tst_ApplicationWindow : public QObject {
    Q_OBJECT

private slots:
    void rootOfQuickView();
    void withoutParent();
    void landscapeScreen();
    void appCompletedBeforeInitialPage();
};

static QUrl appQml()
{
    return QUrl::fromLocalFile(QStringLiteral(TEST_DATA_DIR "/app.qml"));
}

static QUrl landscapeQml()
{
    return QUrl::fromLocalFile(QStringLiteral(TEST_DATA_DIR "/landscape.qml"));
}

void tst_ApplicationWindow::rootOfQuickView()
{
    QQuickView view;
    view.engine()->addImportPath(QStringLiteral(KREMNIUM_IMPORT_DIR));
    view.setResizeMode(QQuickView::SizeRootObjectToView);
    view.setSource(appQml());
    QCOMPARE(view.status(), QQuickView::Ready);
    QQuickItem* root = view.rootObject();
    QVERIFY(root);

    view.resize(480, 800);
    view.show();
    QVERIFY(QTest::qWaitForWindowExposed(&view));

    QTRY_VERIFY(root->findChild<QQuickItem*>(QStringLiteral("initialPage")));
    QQuickItem* page = root->findChild<QQuickItem*>(QStringLiteral("initialPage"));
    QTRY_VERIFY(page->isVisible());
    QTRY_VERIFY(page->width() > 0 && page->height() > 0);
    QCOMPARE(page->window(), &view);
    QObject* pageStack = root->property("pageStack").value<QObject*>();
    QVERIFY(pageStack);
    QTRY_COMPARE(page->property("pageStack").value<QObject*>(), pageStack);
    QCOMPARE(root->width(), 480.0);
    QCOMPARE(root->height(), 800.0);
    QCOMPARE(root->property("orientation").toInt(), int(Qt::PortraitOrientation));
    view.resize(800, 480);
    QTRY_COMPARE(root->property("orientation").toInt(), int(Qt::LandscapeOrientation));
    QTRY_COMPARE(page->width(), 800.0);

    // Screen keeps its portrait size in a landscape window, as in Silica.
    QObject* screen = view.engine()->singletonInstance<QObject*>("Sailfish.Silica", "Screen");
    QVERIFY(screen);
    QCOMPARE(screen->property("width").toInt(), 480);
    QCOMPARE(screen->property("height").toInt(), 800);

    // No second window next to the view.
    QCoreApplication::processEvents();
    QCOMPARE(QGuiApplication::topLevelWindows().size(), 1);
}

void tst_ApplicationWindow::withoutParent()
{
    QQmlApplicationEngine engine;
    engine.addImportPath(QStringLiteral(KREMNIUM_IMPORT_DIR));
    engine.load(appQml());
    QCOMPARE(engine.rootObjects().size(), 1);
    QQuickItem* root = qobject_cast<QQuickItem*>(engine.rootObjects().first());
    QVERIFY(root);

    QTRY_VERIFY(root->window());
    QQuickWindow* window = root->window();
    QVERIFY(QTest::qWaitForWindowExposed(window));

    QQuickItem* page = root->findChild<QQuickItem*>(QStringLiteral("initialPage"));
    QVERIFY(page);
    QTRY_VERIFY(page->isVisible());
    QTRY_VERIFY(page->width() > 0 && page->height() > 0);
    QCOMPARE(root->width(), qreal(window->width()));
}

// On a landscape screen the first page is created in landscape, as on Sailfish OS, where the window is full screen
// from the start. A page created in portrait and turned later kept the portrait anchor position (harbour-sudoku).
void tst_ApplicationWindow::landscapeScreen()
{
    QScreen* screen = QGuiApplication::primaryScreen();
    QVERIFY(screen->size().width() > screen->size().height());

    QQuickView view;
    view.engine()->addImportPath(QStringLiteral(KREMNIUM_IMPORT_DIR));
    view.setResizeMode(QQuickView::SizeRootObjectToView);
    view.setSource(landscapeQml());
    QCOMPARE(view.status(), QQuickView::Ready);
    QQuickItem* root = view.rootObject();
    QVERIFY(root);
    QCOMPARE(root->size(), QSizeF(screen->size()));

    view.showFullScreen();
    QVERIFY(QTest::qWaitForWindowExposed(&view));

    QQuickItem* page = root->findChild<QQuickItem*>(QStringLiteral("initialPage"));
    QVERIFY(page);
    QTRY_VERIFY(page->property("isLandscape").toBool());
    QQuickItem* pad = root->findChild<QQuickItem*>(QStringLiteral("pad"));
    QVERIFY(pad);
    QCOMPARE(pad->x(), 300.0);
}

// The app's Component.onCompleted runs before the initial page is created, and the page exists when setSource()
// returns (harbour-sailconnect4).
void tst_ApplicationWindow::appCompletedBeforeInitialPage()
{
    QQuickView view;
    view.engine()->addImportPath(QStringLiteral(KREMNIUM_IMPORT_DIR));
    view.setResizeMode(QQuickView::SizeRootObjectToView);
    view.setSource(QUrl::fromLocalFile(QStringLiteral(TEST_DATA_DIR "/order.qml")));
    QCOMPARE(view.status(), QQuickView::Ready);
    QQuickItem* root = view.rootObject();
    QVERIFY(root);

    QVERIFY(root->findChild<QQuickItem*>(QStringLiteral("initialPage")));
    QVERIFY(root->property("startedBeforePage").toBool());
    // harbour-heebo runs its game timer only while the app is active
    QVERIFY(root->property("applicationActive").isValid());
    QCOMPARE(root->property("applicationActive").toBool(), QGuiApplication::applicationState() == Qt::ApplicationActive);
}

QTEST_MAIN(tst_ApplicationWindow)

#include "tst_applicationwindow.moc"
