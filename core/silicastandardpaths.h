// SPDX-License-Identifier: LGPL-2.1-or-later
#ifndef SILICASTANDARDPATHS_H
#define SILICASTANDARDPATHS_H

#include <QObject>
#include <QStandardPaths>

// Silica's StandardPaths singleton: the writable locations of QStandardPaths
class SilicaStandardPaths : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString cache READ cache CONSTANT)
    Q_PROPERTY(QString data READ data CONSTANT)
    Q_PROPERTY(QString documents READ documents CONSTANT)
    Q_PROPERTY(QString download READ download CONSTANT)
    Q_PROPERTY(QString genericData READ genericData CONSTANT)
    Q_PROPERTY(QString music READ music CONSTANT)
    Q_PROPERTY(QString pictures READ pictures CONSTANT)
    Q_PROPERTY(QString videos READ videos CONSTANT)
    Q_PROPERTY(QString home READ home CONSTANT)
    Q_PROPERTY(QString temporary READ temporary CONSTANT)

public:
    explicit SilicaStandardPaths(QObject* parent = nullptr)
        : QObject(parent)
    {
    }

    QString cache() const { return QStandardPaths::writableLocation(QStandardPaths::CacheLocation); }
    QString data() const { return QStandardPaths::writableLocation(QStandardPaths::AppDataLocation); }
    QString documents() const { return QStandardPaths::writableLocation(QStandardPaths::DocumentsLocation); }
    QString download() const { return QStandardPaths::writableLocation(QStandardPaths::DownloadLocation); }
    QString genericData() const { return QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation); }
    QString music() const { return QStandardPaths::writableLocation(QStandardPaths::MusicLocation); }
    QString pictures() const { return QStandardPaths::writableLocation(QStandardPaths::PicturesLocation); }
    QString videos() const { return QStandardPaths::writableLocation(QStandardPaths::MoviesLocation); }
    QString home() const { return QStandardPaths::writableLocation(QStandardPaths::HomeLocation); }
    QString temporary() const { return QStandardPaths::writableLocation(QStandardPaths::TempLocation); }
};

#endif
