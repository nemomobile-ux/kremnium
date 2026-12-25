// SPDX-License-Identifier: LGPL-2.1-or-later

#include "portalfilechooser.h"

#include <QDBusArgument>
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusMessage>
#include <QDBusMetaType>
#include <QDBusObjectPath>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QFile>
#include <QFileInfo>
#include <QLoggingCategory>
#include <QMimeDatabase>
#include <QUrl>

Q_LOGGING_CATEGORY(lcPickers, "kremnium.pickers")

static const QString PortalService = QStringLiteral("org.freedesktop.portal.Desktop");
static const QString RequestInterface = QStringLiteral("org.freedesktop.portal.Request");

// One rule of a file chooser filter: 0 = glob pattern, 1 = MIME type
struct PortalFilterRule {
    uint type;
    QString pattern;
};

struct PortalFilter {
    QString name;
    QList<PortalFilterRule> rules;
};

Q_DECLARE_METATYPE(PortalFilterRule)
Q_DECLARE_METATYPE(PortalFilter)

QDBusArgument& operator<<(QDBusArgument& argument, const PortalFilterRule& rule)
{
    argument.beginStructure();
    argument << rule.type << rule.pattern;
    argument.endStructure();
    return argument;
}

const QDBusArgument& operator>>(const QDBusArgument& argument, PortalFilterRule& rule)
{
    argument.beginStructure();
    argument >> rule.type >> rule.pattern;
    argument.endStructure();
    return argument;
}

QDBusArgument& operator<<(QDBusArgument& argument, const PortalFilter& filter)
{
    argument.beginStructure();
    argument << filter.name << filter.rules;
    argument.endStructure();
    return argument;
}

const QDBusArgument& operator>>(const QDBusArgument& argument, PortalFilter& filter)
{
    argument.beginStructure();
    argument >> filter.name >> filter.rules;
    argument.endStructure();
    return argument;
}

PortalFileChooser::PortalFileChooser(QObject* parent)
    : QObject(parent)
{
    qDBusRegisterMetaType<PortalFilterRule>();
    qDBusRegisterMetaType<QList<PortalFilterRule>>();
    qDBusRegisterMetaType<PortalFilter>();
    qDBusRegisterMetaType<QList<PortalFilter>>();
}

PortalFileChooser::~PortalFileChooser()
{
    closeRequest();
}

bool PortalFileChooser::busy() const
{
    return !m_requestPath.isEmpty();
}

bool PortalFileChooser::open(const QString& title, const QUrl& folder, const QString& filterName,
    const QStringList& mimeTypes, const QStringList& patterns, bool multiple, const QString& allFilesName)
{
    QDBusConnection bus = QDBusConnection::sessionBus();
    QDBusConnectionInterface* busInterface = bus.interface();
    if (!busInterface) {
        return false;
    }
    if (!busInterface->isServiceRegistered(PortalService).value()
        && !busInterface->activatableServiceNames().value().contains(PortalService)) {
        return false;
    }
    close();

    // The portal sends the answer from a Request object whose path is made of our bus name and this token
    static uint requestNumber = 0;
    requestNumber++;
    QString token = QStringLiteral("kremnium%1").arg(requestNumber);
    QString sender = bus.baseService().mid(1).replace(QLatin1Char('.'), QLatin1Char('_'));
    QString expectedPath = QStringLiteral("/org/freedesktop/portal/desktop/request/%1/%2").arg(sender, token);
    listen(expectedPath);

    QVariantMap options;
    options.insert(QStringLiteral("handle_token"), token);
    options.insert(QStringLiteral("modal"), true);
    options.insert(QStringLiteral("multiple"), multiple);
    if (folder.isLocalFile()) {
        // A file name as a null-terminated byte array (ay)
        options.insert(QStringLiteral("current_folder"), QFile::encodeName(folder.toLocalFile()) + '\0');
    }
    PortalFilter filter;
    filter.name = filterName;
    for (const QString& mimeType : mimeTypes) {
        filter.rules.append({ 1, mimeType });
    }
    for (const QString& pattern : patterns) {
        filter.rules.append({ 0, pattern });
    }
    if (!filter.rules.isEmpty()) {
        QList<PortalFilter> filters { filter };
        if (!allFilesName.isEmpty()) {
            filters.append(PortalFilter { allFilesName, { { 0, QStringLiteral("*") } } });
        }
        options.insert(QStringLiteral("filters"), QVariant::fromValue(filters));
    }

    QDBusMessage call = QDBusMessage::createMethodCall(PortalService, QStringLiteral("/org/freedesktop/portal/desktop"),
        QStringLiteral("org.freedesktop.portal.FileChooser"), QStringLiteral("OpenFile"));
    // No parent window: the compositor has no xdg-foreign to export one
    call << QString() << title << options;
    QDBusPendingCallWatcher* watcher = new QDBusPendingCallWatcher(bus.asyncCall(call), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher, expectedPath]() {
        QDBusPendingReply<QDBusObjectPath> reply = *watcher;
        watcher->deleteLater();
        if (m_requestPath != expectedPath) {
            return;
        }
        if (reply.isError()) {
            qCWarning(lcPickers) << "OpenFile failed:" << reply.error().message();
            stopListening();
            emit busyChanged();
            emit failed();
        } else if (reply.value().path() != expectedPath) {
            // Portals older than 0.9 choose the path themselves
            listen(reply.value().path());
        }
    });
    emit busyChanged();
    return true;
}

void PortalFileChooser::close()
{
    if (closeRequest()) {
        emit busyChanged();
    }
}

bool PortalFileChooser::closeRequest()
{
    if (m_requestPath.isEmpty()) {
        return false;
    }
    QDBusMessage call = QDBusMessage::createMethodCall(PortalService, m_requestPath, RequestInterface,
        QStringLiteral("Close"));
    QDBusConnection::sessionBus().asyncCall(call);
    stopListening();
    return true;
}

QStringList PortalFileChooser::globPatterns(const QStringList& mimeTypes) const
{
    QMimeDatabase mimeDatabase;
    const QList<QMimeType> allTypes = mimeDatabase.allMimeTypes();
    QStringList patterns;
    for (const QString& name : mimeTypes) {
        if (name.endsWith(QLatin1String("/*"))) {
            QString prefix = name.chopped(1);
            for (const QMimeType& mimeType : allTypes) {
                if (mimeType.name().startsWith(prefix)) {
                    patterns.append(mimeType.globPatterns());
                }
            }
        } else {
            patterns.append(mimeDatabase.mimeTypeForName(name).globPatterns());
        }
    }
    patterns.removeDuplicates();
    return patterns;
}

QVariantMap PortalFileChooser::contentProperties(const QString& urlOrPath) const
{
    QUrl url = urlOrPath.startsWith(QLatin1Char('/')) ? QUrl::fromLocalFile(urlOrPath) : QUrl(urlOrPath);
    QFileInfo info(url.toLocalFile());
    QMimeDatabase mimeDatabase;
    QVariantMap properties;
    properties.insert(QStringLiteral("url"), url.toString());
    properties.insert(QStringLiteral("filePath"), info.absoluteFilePath());
    properties.insert(QStringLiteral("fileName"), info.fileName());
    properties.insert(QStringLiteral("mimeType"), mimeDatabase.mimeTypeForFile(info).name());
    properties.insert(QStringLiteral("fileSize"), info.size());
    properties.insert(QStringLiteral("title"), info.completeBaseName());
    return properties;
}

void PortalFileChooser::onResponse(uint response, const QVariantMap& results)
{
    stopListening();
    emit busyChanged();
    if (response != 0) {
        emit canceled();
        return;
    }
    QVariantList contents;
    const QStringList uris = results.value(QStringLiteral("uris")).toStringList();
    for (const QString& uri : uris) {
        contents.append(contentProperties(uri));
    }
    emit accepted(contents);
}

void PortalFileChooser::listen(const QString& path)
{
    stopListening();
    m_requestPath = path;
    QDBusConnection::sessionBus().connect(QString(), path, RequestInterface, QStringLiteral("Response"), this,
        SLOT(onResponse(uint, QVariantMap)));
}

void PortalFileChooser::stopListening()
{
    if (m_requestPath.isEmpty()) {
        return;
    }
    QDBusConnection::sessionBus().disconnect(QString(), m_requestPath, RequestInterface, QStringLiteral("Response"),
        this, SLOT(onResponse(uint, QVariantMap)));
    m_requestPath.clear();
}
