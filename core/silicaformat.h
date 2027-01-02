#ifndef SILICAFORMAT_H
#define SILICAFORMAT_H
#include <QObject>
#include <QDateTime>
#include <QLocale>
class SilicaFormat : public QObject {
    Q_OBJECT
public:
    // The values of Silica's Formatter
    enum FormatType {
        Timepoint = 0,
        TimepointRelative,
        TimepointRelativeCurrentDay,
        TimepointRelativeCurrentDayDetailed,
        TimepointSectionRelative,
        TimepointSectionHistorical,
        WeekdayNameStandalone,
        DurationElapsed,
        DurationElapsedShort,
        TimeElapsed,
        TimeElapsedShort,
        TimeValueTwelveHours,
        TimeValueTwentyFourHours,
        TimeValue,
        DateFull,
        DateLong,
        MonthNameStandalone,
        MonthNameStandaloneShort,
        DateMedium,
        DateMediumWithoutYear,
        DateFullWithoutYear
    };
    Q_ENUM(FormatType)
    enum DurationType {
        DurationAuto = 0,
        DurationShort,
        DurationLong
    };
    Q_ENUM(DurationType)
    explicit SilicaFormat(QObject *parent = nullptr) : QObject(parent) {}
    Q_INVOKABLE QString formatDate(const QDateTime& date, int format = DateFull) const;
    Q_INVOKABLE QString formatDate(const QDate &date, int format = DateFull) const {
        return formatDate(date.startOfDay(), format);
    }
    Q_INVOKABLE QString formatTime(const QDateTime &date, int format = 0) const {
        Q_UNUSED(format);
        return QLocale().toString(date.time(), QLocale::ShortFormat);
    }
    Q_INVOKABLE QString formatTime(const QTime &time, int format = 0) const {
        Q_UNUSED(format);
        return QLocale().toString(time, QLocale::ShortFormat);
    }
    Q_INVOKABLE QString formatDateTime(const QDateTime &date, int format = 0) const {
        Q_UNUSED(format);
        return QLocale().toString(date, QLocale::ShortFormat);
    }
    Q_INVOKABLE QString formatDuration(int seconds, int format = DurationAuto) const;
    Q_INVOKABLE QString durationText(int seconds, int format = 0) const { Q_UNUSED(format); return QString::number(seconds); }
    Q_INVOKABLE QString formatFileSize(qint64 bytes) const { return QString::number(bytes) + QStringLiteral(" B"); }
    Q_INVOKABLE QString formatFileSize(double bytes) const { return QString::number(bytes) + QStringLiteral(" B"); }
};
#endif
