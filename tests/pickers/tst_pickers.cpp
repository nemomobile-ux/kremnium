// SPDX-License-Identifier: LGPL-2.1-or-later

#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusError>
#include <QDBusMessage>
#include <QDBusObjectPath>
#include <QDir>
#include <QFile>
#include <QQmlContext>
#include <QQmlEngine>
#include <QTemporaryDir>
#include <QTimer>
#include <QUrl>
#include <QtQuickTest>

// A Request object of the fake portal: counts Close calls
class FakeRequest : public QObject {
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.freedesktop.portal.Request")
public:
    int closeCount = 0;
public slots:
    Q_SCRIPTABLE void Close() { closeCount++; }
};

// org.freedesktop.portal.FileChooser on its own connection to the private session bus of the test
class FakePortal : public QObject {
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.freedesktop.portal.FileChooser")
    // Response of the next call: 0 accepted, 1 cancelled, -1 no answer, -2 an error instead of a request
    Q_PROPERTY(int response MEMBER m_response)
    Q_PROPERTY(QStringList uris MEMBER m_uris)
    Q_PROPERTY(QString lastTitle MEMBER m_lastTitle)
    Q_PROPERTY(bool lastMultiple MEMBER m_lastMultiple)
    Q_PROPERTY(QString lastFilters MEMBER m_lastFilters)
    Q_PROPERTY(QString lastFolder MEMBER m_lastFolder)
    Q_PROPERTY(int calls MEMBER m_calls)
    Q_PROPERTY(int closeCount READ closeCount)
    Q_PROPERTY(QString dataDir READ dataDir CONSTANT)

public:
    FakePortal()
        : m_bus(QDBusConnection::connectToBus(QDBusConnection::SessionBus, QStringLiteral("fakeportal")))
    {
        m_bus.registerObject(QStringLiteral("/org/freedesktop/portal/desktop"), this,
            QDBusConnection::ExportScriptableSlots);
        setRegistered(true);
        QDir dir(m_dataDir.path());
        dir.mkdir(QStringLiteral("sub"));
        for (const QString& name : { QStringLiteral("a.png"), QStringLiteral("b.txt") }) {
            QFile file(dir.filePath(name));
            if (!file.open(QIODevice::WriteOnly) || file.write("data") != 4) {
                qFatal("Cannot write the test file %s", qPrintable(file.fileName()));
            }
        }
    }

    int closeCount() const { return m_request.closeCount; }
    QString dataDir() const { return m_dataDir.path(); }

    Q_INVOKABLE void setRegistered(bool registered)
    {
        if (registered) {
            m_bus.registerService(QStringLiteral("org.freedesktop.portal.Desktop"));
        } else {
            m_bus.unregisterService(QStringLiteral("org.freedesktop.portal.Desktop"));
        }
    }

public slots:
    Q_SCRIPTABLE QDBusObjectPath OpenFile(
        const QString& parentWindow, const QString& title, const QVariantMap& options, const QDBusMessage& message)
    {
        Q_UNUSED(parentWindow)
        m_calls++;
        m_lastTitle = title;
        m_lastMultiple = options.value(QStringLiteral("multiple")).toBool();
        m_lastFilters = filtersText(options.value(QStringLiteral("filters")));
        m_lastFolder = QString::fromUtf8(options.value(QStringLiteral("current_folder")).toByteArray());
        if (m_response == -2) {
            message.setDelayedReply(true);
            m_bus.send(message.createErrorReply(QDBusError::UnknownInterface, QStringLiteral("No file chooser")));
            return QDBusObjectPath();
        }

        QString sender = message.service().mid(1).replace(QLatin1Char('.'), QLatin1Char('_'));
        QString path = QStringLiteral("/org/freedesktop/portal/desktop/request/%1/%2")
                           .arg(sender, options.value(QStringLiteral("handle_token")).toString());
        m_bus.unregisterObject(m_requestPath);
        m_requestPath = path;
        m_bus.registerObject(path, &m_request, QDBusConnection::ExportScriptableSlots);
        if (m_response >= 0) {
            uint response = m_response;
            QVariantMap results;
            results.insert(QStringLiteral("uris"), m_uris);
            // After the reply, as the real portal answers when the user has chosen
            QTimer::singleShot(0, this, [this, path, response, results]() {
                QDBusMessage signal = QDBusMessage::createSignal(
                    path, QStringLiteral("org.freedesktop.portal.Request"), QStringLiteral("Response"));
                signal << response << results;
                m_bus.send(signal);
            });
        }
        return QDBusObjectPath(path);
    }

private:
    // "name:type:pattern,type:pattern;..." of an a(sa(us)) value
    static QString filtersText(const QVariant& value)
    {
        if (!value.isValid()) {
            return QString();
        }
        const QDBusArgument argument = value.value<QDBusArgument>();
        if (argument.currentSignature() != QLatin1String("a(sa(us))")) {
            return QStringLiteral("signature ") + argument.currentSignature();
        }
        QStringList filters;
        argument.beginArray();
        while (!argument.atEnd()) {
            QString name;
            QStringList rules;
            argument.beginStructure();
            argument >> name;
            argument.beginArray();
            while (!argument.atEnd()) {
                uint type = 0;
                QString pattern;
                argument.beginStructure();
                argument >> type >> pattern;
                argument.endStructure();
                rules.append(QString::number(type) + QLatin1Char(':') + pattern);
            }
            argument.endArray();
            argument.endStructure();
            filters.append(name + QLatin1Char(':') + rules.join(QLatin1Char(',')));
        }
        argument.endArray();
        return filters.join(QLatin1Char(';'));
    }

    QDBusConnection m_bus;
    QTemporaryDir m_dataDir;
    FakeRequest m_request;
    QString m_requestPath;
    int m_response = 0;
    QStringList m_uris;
    QString m_lastTitle;
    bool m_lastMultiple = false;
    QString m_lastFilters;
    QString m_lastFolder;
    int m_calls = 0;
};

class Setup : public QObject {
    Q_OBJECT
public slots:
    void qmlEngineAvailable(QQmlEngine* engine)
    {
        engine->rootContext()->setContextProperty(QStringLiteral("fakePortal"), &m_portal);
    }

private:
    FakePortal m_portal;
};

QUICK_TEST_MAIN_WITH_SETUP(pickers, Setup)

#include "tst_pickers.moc"
