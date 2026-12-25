// SPDX-License-Identifier: LGPL-2.1-or-later

#ifndef PORTALFILECHOOSER_H
#define PORTALFILECHOOSER_H

#include <QObject>
#include <QQmlEngine>
#include <QString>
#include <QStringList>
#include <QUrl>
#include <QVariantList>
#include <QVariantMap>

// Asks org.freedesktop.portal.FileChooser for files; the portal shows the picking UI.
class PortalFileChooser : public QObject {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)

public:
    explicit PortalFileChooser(QObject* parent = nullptr);
    ~PortalFileChooser() override;

    bool busy() const;

    // False without a portal on the session bus; then nothing is sent. allFilesName: a second filter for all files
    Q_INVOKABLE bool open(const QString& title, const QUrl& folder, const QString& filterName,
        const QStringList& mimeTypes, const QStringList& patterns, bool multiple, const QString& allFilesName);
    Q_INVOKABLE void close();
    // url, filePath, fileName, mimeType, fileSize and title of a local file, as in Sailfish.Pickers
    // File name patterns of MIME types; "image/*" stands for all image types
    Q_INVOKABLE QStringList globPatterns(const QStringList& mimeTypes) const;
    Q_INVOKABLE QVariantMap contentProperties(const QString& urlOrPath) const;

signals:
    void busyChanged();
    void accepted(const QVariantList& contents);
    void canceled();
    // The portal has no file chooser
    void failed();

private slots:
    void onResponse(uint response, const QVariantMap& results);

private:
    // Asks the portal to end the open request; false when there is none
    bool closeRequest();
    void listen(const QString& path);
    void stopListening();

    QString m_requestPath;
};

#endif // PORTALFILECHOOSER_H
