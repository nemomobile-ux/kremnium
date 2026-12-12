#ifndef THEMEIMAGEPROVIDER_H
#define THEMEIMAGEPROVIDER_H

#include <QHash>
#include <QPixmap>
#include <QQuickImageProvider>

class KremniumTheme;

// image://theme/NAME[?COLOR]: Silica icon names (icon-m-add) are drawn with the Glacier theme's icons, at the size of
// their prefix; Glacier names (icon-app-browser, plus) load as they are, as with the Nemo provider.
class ThemeImageProvider : public QQuickImageProvider {
public:
    explicit ThemeImageProvider(KremniumTheme* theme);

    QPixmap requestPixmap(const QString& id, QSize* size, const QSize& requestedSize) override;

private:
    QString findFile(const QString& name) const;

    KremniumTheme* m_theme;
    QHash<QString, QString> m_files;
};

#endif
