#include <QGuiApplication>
#include <QObject>
#include <QQmlContext>
#include <QQmlEngine>
#include <QVariantMap>
#include <QtQuickTest>

// Reads the enter key of the focused editor as the Maliit input context does
// (MInputContext::updateInputMethodExtensions in maliit-framework)
class MaliitInputContext : public QObject {
    Q_OBJECT
public:
    Q_INVOKABLE QVariantMap extensions() const
    {
        QObject* focusObject = QGuiApplication::focusObject();
        if (!focusObject)
            return QVariantMap();
        return focusObject->property("__inputMethodExtensions").toMap();
    }
};

class Setup : public QObject {
    Q_OBJECT
public slots:
    void qmlEngineAvailable(QQmlEngine* engine)
    {
        engine->rootContext()->setContextProperty(QStringLiteral("maliit"), &m_inputContext);
    }

private:
    MaliitInputContext m_inputContext;
};

QUICK_TEST_MAIN_WITH_SETUP(enterkey_inputmethod, Setup)

#include "tst_enterkey_inputmethod.moc"
