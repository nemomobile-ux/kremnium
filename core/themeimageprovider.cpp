#include "themeimageprovider.h"
#include "kremniumtheme.h"

#include <QColor>
#include <QDirIterator>
#include <QFileInfo>
#include <QIcon>
#include <QImage>
#include <QPainter>
#include <QRegularExpression>

// Silica icon names without the size prefix (icon-m-) -> Font Awesome names of the Glacier theme
// (nemo-theme-glacier: /usr/share/themes/glacier/fontawesome/icons). Names that exist in both, such as search, are
// listed only if the Glacier icon looks different. Silica names: the image://theme/ sources of the Sailfish OS apps on Chum and the
// components gallery; Font Awesome names: https://fontawesome.com/v5/search?o=r&m=free
static const QHash<QString, QString> silicaToGlacier = {
    { "10s-back", "undo" },
    { "10s-forward", "redo" },
    { "about", "info-circle" },
    { "accept", "check" },
    { "acknowledge", "check" },
    { "add", "plus" },
    { "alarm", "bell" },
    { "ambience", "image" },
    { "annotation", "comment-alt" },
    { "attach", "paperclip" },
    { "attention", "exclamation-circle" },
    { "back", "chevron-left" },
    { "backup", "history" },
    { "blocked", "ban" },
    { "bluetooth", "bluetooth-b" },
    { "bluetooth-device", "bluetooth-b" },
    { "branch", "code-branch" },
    { "browser-notifications", "bell" },
    { "call", "phone" },
    { "call-recording-off", "microphone-slash" },
    { "call-recording-on", "microphone" },
    { "call-recording-on-dark", "microphone" },
    { "cancel", "times" },
    { "certificates", "certificate" },
    { "change-type", "exchange-alt" },
    { "chat", "comment" },
    { "checkmark", "check" },
    { "clear", "times-circle" },
    { "clear-opaque-cross", "times-circle" },
    { "commit", "circle" },
    { "company", "building" },
    { "component-gallery", "th" },
    { "computer", "desktop" },
    { "contact", "user" },
    { "date", "calendar" },
    { "day", "sun" },
    { "default", "circle" },
    { "delete", "trash-alt" },
    { "developer-mode", "cogs" },
    { "device", "mobile-alt" },
    { "device-lock", "lock" },
    { "diagnostic", "stethoscope" },
    { "dialpad", "th" },
    { "dismiss", "times" },
    { "document", "file-alt" },
    { "dot", "circle" },
    { "down", "chevron-down" },
    { "duration", "hourglass" },
    { "edit-selected", "edit" },
    { "emoji", "smile" },
    { "enter-accept", "check" },
    { "enter-close", "times" },
    { "enter-next", "arrow-right" },
    { "error", "exclamation-circle" },
    { "events", "calendar-alt" },
    { "favorite", "star-o" },
    { "favorite-selected", "star" },
    { "file-archive-folder", "file-archive" },
    { "file-document-light", "file-alt" },
    { "file-folder", "folder" },
    { "file-formatted-light", "file-code" },
    { "file-other-dark", "file" },
    { "file-other-light", "file" },
    { "files-changed", "copy" },
    { "filled-warning", "exclamation-triangle" },
    { "flip", "exchange-alt" },
    { "follow", "user-plus" },
    { "font-size", "text-height" },
    { "fork", "code-fork" },
    { "gesture", "hand-pointer" },
    { "gps", "crosshairs" },
    { "group-chat", "comments" },
    { "hide-password", "eye-slash" },
    { "high-importance", "exclamation" },
    { "installed", "check-circle" },
    { "invitation", "envelope" },
    { "issue", "dot-circle" },
    { "keys", "key" },
    { "left", "chevron-left" },
    { "levels", "sliders-h" },
    { "light-contrast", "adjust" },
    { "like", "thumbs-up" },
    { "location", "map-marker-alt" },
    { "mail", "envelope" },
    { "mail-open", "envelope-open" },
    { "media-artists", "user" },
    { "menu", "bars" },
    { "merged", "code-branch" },
    { "message", "comment" },
    { "message-forward", "share" },
    { "mobile-network", "signal" },
    { "new", "plus" },
    { "next", "step-forward" },
    { "nfc", "icon_nfc_normal" },
    { "night", "moon" },
    { "note", "sticky-note" },
    { "notifications", "bell" },
    { "ok", "check" },
    { "other", "ellipsis-h" },
    { "outline-chat", "comment-o" },
    { "outline-secure", "lock" },
    { "page-down", "chevron-down" },
    { "people", "users" },
    { "presence", "user-circle" },
    { "previous", "step-backward" },
    { "profile", "user" },
    { "pull-request", "code-branch" },
    { "qr", "qrcode" },
    { "region", "globe" },
    { "reload", "refresh" },
    { "remove", "minus" },
    { "repost", "retweet" },
    { "reset", "undo" },
    { "right", "chevron-right" },
    { "sailfish", "fish" },
    { "scale", "expand" },
    { "screenlock", "lock" },
    { "search-on-page", "search" },
    { "secure", "lock" },
    { "select-all", "check-square" },
    { "setting", "cog" },
    { "shortcut", "external-link-alt" },
    { "show-password", "eye" },
    { "shuffle", "random" },
    { "silent", "volume-mute" },
    { "speaker", "volume-up" },
    { "swipe", "hand-point-left" },
    { "task", "tasks" },
    { "tether", "wifi" },
    { "time", "clock" },
    { "toy", "gamepad" },
    { "transfer", "exchange-alt" },
    { "trending", "chart-line" },
    { "up", "chevron-up" },
    { "vibration", "mobile-alt" },
    { "vpn", "shield-alt" },
    { "watch", "clock" },
    { "weather-d212-light", "sun" },
    { "website", "globe" },
    { "whereami", "location-arrow" },
    { "wlan", "wifi" },
};

// icon-SIZE-NAME; SIZE: s, splus, m, l, ...
static const QRegularExpression silicaName("^icon-(s|splus|m|l|cover|lock|launcher|camera|status|system)-(.+)$");

ThemeImageProvider::ThemeImageProvider(KremniumTheme* theme)
    : QQuickImageProvider(QQuickImageProvider::Pixmap)
    , m_theme(theme)
{
    // The same theme folders as the Nemo provider; a later folder wins, as there
    QString themeRoot = qEnvironmentVariable("M_THEME_DIR", QStringLiteral("/usr/share/themes"));
    const QStringList iconDirs = { themeRoot + "/glacier/fontawesome/icons", themeRoot + "/glacier/meegotouch/icons" };
    for (const QString& iconDir : iconDirs) {
        QDirIterator it(iconDir, { "*.png", "*.svg" }, QDir::Files, QDirIterator::Subdirectories);
        while (it.hasNext()) {
            QFileInfo file(it.next());
            m_files.insert(file.completeBaseName(), file.filePath());
        }
    }
}

QString ThemeImageProvider::findFile(const QString& name) const
{
    if (m_files.contains(name))
        return m_files.value(name);

    QRegularExpressionMatch match = silicaName.match(name);
    if (!match.hasMatch())
        return QString();
    QString baseName = match.captured(2);
    return m_files.value(silicaToGlacier.value(baseName, baseName));
}

QPixmap ThemeImageProvider::requestPixmap(const QString& id, QSize* size, const QSize& requestedSize)
{
    // id may carry a color: "icon-m-clipboard?#ffffff"
    QString name = id.section('?', 0, 0);
    QColor color(id.section('?', 1, 1));

    // Without a sourceSize a Silica icon gets the size of its prefix, as in Silica
    int side = qMax(requestedSize.width(), requestedSize.height());
    QRegularExpressionMatch match = silicaName.match(name);
    if (side <= 0 && match.hasMatch()) {
        QString prefix = match.captured(1);
        if (prefix == "s")
            side = m_theme->iconSizeSmall();
        else if (prefix == "splus")
            side = m_theme->iconSizeSmallPlus();
        else if (prefix == "l")
            side = m_theme->iconSizeLarge();
        else if (prefix == "launcher")
            side = m_theme->iconSizeLauncher();
        else
            side = m_theme->iconSizeMedium();
    }

    QImage image;
    // An absolute path or a resource (":/...") is a file to color, as HighlightImage asks for it
    QString file = name.startsWith('/') || name.startsWith(':') ? name : findFile(name);
    if (!file.isEmpty())
        image.load(file);
    if (image.isNull()) {
        QIcon icon = QIcon::fromTheme(name);
        if (!icon.isNull())
            image = icon.pixmap(side > 0 ? side : 64).toImage();
    }
    if (image.isNull()) {
        // Unknown: an empty square instead of a big placeholder
        image = QImage(side > 0 ? side : 64, side > 0 ? side : 64, QImage::Format_ARGB32_Premultiplied);
        image.fill(Qt::transparent);
    }

    if (side > 0 && image.size() != QSize(side, side))
        image = image.scaled(side, side, Qt::KeepAspectRatio, Qt::SmoothTransformation);

    if (color.isValid()) {
        image = image.convertToFormat(QImage::Format_ARGB32_Premultiplied);
        QPainter painter(&image);
        painter.setCompositionMode(QPainter::CompositionMode_SourceIn);
        painter.fillRect(image.rect(), color);
    }

    if (size)
        *size = image.size();
    return QPixmap::fromImage(image);
}
