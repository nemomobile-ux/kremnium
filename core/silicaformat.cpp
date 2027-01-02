// SPDX-License-Identifier: LGPL-2.1-or-later
#include "silicaformat.h"

// Days between date and today: 0 today, 1 yesterday
static qint64 daysAgo(const QDateTime& date)
{
    return date.toLocalTime().date().daysTo(QDate::currentDate());
}

static QString relativeDay(const QDateTime& date, bool historical)
{
    QLocale locale;
    qint64 days = daysAgo(date);
    if (days == 0)
        return SilicaFormat::tr("Today");
    if (days == 1)
        return SilicaFormat::tr("Yesterday");
    if (days > 1 && days < 7 && !historical)
        return locale.standaloneDayName(date.date().dayOfWeek());
    return locale.toString(date.date(), QLocale::ShortFormat);
}

// "5 minutes ago", or "5 min" when short
static QString elapsed(const QDateTime& date, bool shortForm)
{
    qint64 seconds = date.secsTo(QDateTime::currentDateTime());
    if (seconds < 0)
        seconds = 0;
    if (seconds < 60)
        return SilicaFormat::tr("Now");
    if (seconds < 3600) {
        int n = seconds / 60;
        if (shortForm)
            return SilicaFormat::tr("%1 min").arg(n);
        return n == 1 ? SilicaFormat::tr("1 minute ago") : SilicaFormat::tr("%1 minutes ago").arg(n);
    }
    if (seconds < 24 * 3600) {
        int n = seconds / 3600;
        if (shortForm)
            return SilicaFormat::tr("%1 h").arg(n);
        return n == 1 ? SilicaFormat::tr("1 hour ago") : SilicaFormat::tr("%1 hours ago").arg(n);
    }
    if (seconds < 7 * 24 * 3600) {
        int n = seconds / (24 * 3600);
        if (shortForm)
            return SilicaFormat::tr("%1 d").arg(n);
        return n == 1 ? SilicaFormat::tr("1 day ago") : SilicaFormat::tr("%1 days ago").arg(n);
    }
    return QLocale().toString(date.date(), QLocale::ShortFormat);
}

QString SilicaFormat::formatDate(const QDateTime& date, int format) const
{
    QLocale locale;
    QDateTime local = date.toLocalTime();
    switch (format) {
    case Timepoint:
        return locale.toString(local, QLocale::ShortFormat);
    case TimepointRelative:
        if (daysAgo(local) == 0)
            return locale.toString(local.time(), QLocale::ShortFormat);
        return relativeDay(local, false);
    case TimepointRelativeCurrentDay:
    case TimepointRelativeCurrentDayDetailed:
        if (daysAgo(local) == 0)
            return elapsed(local, false);
        return relativeDay(local, false);
    case TimepointSectionRelative:
        return relativeDay(local, false);
    case TimepointSectionHistorical:
        return relativeDay(local, true);
    case WeekdayNameStandalone:
        return locale.standaloneDayName(local.date().dayOfWeek());
    case DurationElapsed:
    case TimeElapsed:
        return elapsed(local, false);
    case DurationElapsedShort:
    case TimeElapsedShort:
        return elapsed(local, true);
    case TimeValueTwelveHours:
        return locale.toString(local.time(), QStringLiteral("h:mm AP"));
    case TimeValueTwentyFourHours:
        return locale.toString(local.time(), QStringLiteral("HH:mm"));
    case TimeValue:
        return locale.toString(local.time(), QLocale::ShortFormat);
    case MonthNameStandalone:
        return locale.standaloneMonthName(local.date().month(), QLocale::LongFormat);
    case MonthNameStandaloneShort:
        return locale.standaloneMonthName(local.date().month(), QLocale::ShortFormat);
    case DateMedium:
        return locale.toString(local.date(), QStringLiteral("d MMM yyyy"));
    case DateMediumWithoutYear:
        return locale.toString(local.date(), QStringLiteral("d MMM"));
    case DateFullWithoutYear:
        return locale.toString(local.date(), QStringLiteral("dddd d MMMM"));
    case DateLong:
    case DateFull:
    default:
        return locale.toString(local.date(), QLocale::LongFormat);
    }
}

// Short "m:ss", long "h:mm:ss"; auto is long from one hour
QString SilicaFormat::formatDuration(int seconds, int format) const
{
    int hours = seconds / 3600;
    int minutes = seconds / 60 % 60;
    QString secondsText = QString::number(seconds % 60).rightJustified(2, QLatin1Char('0'));
    if (format == DurationLong || (format == DurationAuto && hours > 0)) {
        QString minutesText = QString::number(minutes).rightJustified(2, QLatin1Char('0'));
        return QStringLiteral("%1:%2:%3").arg(hours).arg(minutesText, secondsText);
    }
    return QStringLiteral("%1:%2").arg(seconds / 60).arg(secondsText);
}
