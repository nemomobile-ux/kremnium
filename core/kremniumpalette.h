/*
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this library; see the file COPYING.LIB.  If not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301, USA.
 */

#ifndef KREMNIUMPALETTE_H
#define KREMNIUMPALETTE_H

#include <QColor>
#include <QList>
#include <QObject>
#include <QPointer>
#include <QQmlParserStatus>
#include <QtQml/qqmlregistration.h>

class KremniumTheme;
class QQuickItem;

// The palette of a Silica item. A color that is not set comes from the palette of the nearest ancestor
// (parentPalette), and at the top from the theme. Writing undefined in QML resets a color.
// As in Silica, an own highlightColor or colorScheme changes the default of the colors derived from it.
// The palette of an item (its QObject parent) finds the parent palette itself, also after the item moves.
class KremniumPalette : public QObject, public QQmlParserStatus {
    Q_OBJECT
    QML_NAMED_ELEMENT(Palette)
    Q_INTERFACES(QQmlParserStatus)
    Q_PROPERTY(KremniumPalette* parentPalette READ parentPalette WRITE setParentPalette NOTIFY parentPaletteChanged)
    Q_PROPERTY(bool _silicaPalette READ isSilicaPalette CONSTANT)
    Q_PROPERTY(int colorScheme READ colorScheme WRITE setColorScheme RESET resetColorScheme NOTIFY paletteChanged)
    Q_PROPERTY(QColor primaryColor READ primaryColor WRITE setPrimaryColor RESET resetPrimaryColor NOTIFY paletteChanged)
    Q_PROPERTY(QColor secondaryColor READ secondaryColor WRITE setSecondaryColor RESET resetSecondaryColor
            NOTIFY paletteChanged)
    Q_PROPERTY(QColor highlightColor READ highlightColor WRITE setHighlightColor RESET resetHighlightColor
            NOTIFY paletteChanged)
    Q_PROPERTY(QColor secondaryHighlightColor READ secondaryHighlightColor WRITE setSecondaryHighlightColor
            RESET resetSecondaryHighlightColor NOTIFY paletteChanged)
    Q_PROPERTY(QColor highlightBackgroundColor READ highlightBackgroundColor WRITE setHighlightBackgroundColor
            RESET resetHighlightBackgroundColor NOTIFY paletteChanged)
    Q_PROPERTY(QColor highlightDimmerColor READ highlightDimmerColor WRITE setHighlightDimmerColor
            RESET resetHighlightDimmerColor NOTIFY paletteChanged)
    Q_PROPERTY(QColor overlayBackgroundColor READ overlayBackgroundColor WRITE setOverlayBackgroundColor
            RESET resetOverlayBackgroundColor NOTIFY paletteChanged)
    Q_PROPERTY(QColor backgroundGlowColor READ backgroundGlowColor WRITE setBackgroundGlowColor
            RESET resetBackgroundGlowColor NOTIFY paletteChanged)
    Q_PROPERTY(QColor errorColor READ errorColor WRITE setErrorColor RESET resetErrorColor NOTIFY paletteChanged)

public:
    explicit KremniumPalette(QObject* parent = nullptr);

    // The theme gives the colors that no palette sets; the plugin sets it once
    static void setTheme(KremniumTheme* theme);

    KremniumPalette* parentPalette() const;
    void setParentPalette(KremniumPalette* palette);
    bool isSilicaPalette() const;

    void classBegin() override;
    void componentComplete() override;

    int colorScheme() const;
    void setColorScheme(int colorScheme);
    void resetColorScheme();

    QColor primaryColor() const;
    void setPrimaryColor(const QColor& color);
    void resetPrimaryColor();
    QColor secondaryColor() const;
    void setSecondaryColor(const QColor& color);
    void resetSecondaryColor();
    QColor highlightColor() const;
    void setHighlightColor(const QColor& color);
    void resetHighlightColor();
    QColor secondaryHighlightColor() const;
    void setSecondaryHighlightColor(const QColor& color);
    void resetSecondaryHighlightColor();
    QColor highlightBackgroundColor() const;
    void setHighlightBackgroundColor(const QColor& color);
    void resetHighlightBackgroundColor();
    QColor highlightDimmerColor() const;
    void setHighlightDimmerColor(const QColor& color);
    void resetHighlightDimmerColor();
    QColor overlayBackgroundColor() const;
    void setOverlayBackgroundColor(const QColor& color);
    void resetOverlayBackgroundColor();
    QColor backgroundGlowColor() const;
    void setBackgroundGlowColor(const QColor& color);
    void resetBackgroundGlowColor();
    QColor errorColor() const;
    void setErrorColor(const QColor& color);
    void resetErrorColor();

signals:
    void parentPaletteChanged();
    void paletteChanged();

private:
    void setColor(QColor& own, const QColor& color);
    void resetColor(QColor& own);
    void findParentPalette();
    bool derivesHighlightColors() const;

    QPointer<KremniumPalette> m_parentPalette;
    // The item whose palette this is, and the parentChanged connections of it and its ancestors
    QPointer<QQuickItem> m_item;
    QList<QMetaObject::Connection> m_ancestorConnections;
    // -1: not set here, the scheme of the parent palette or the theme
    int m_colorScheme;
    // An invalid QColor: not set here
    QColor m_primaryColor;
    QColor m_secondaryColor;
    QColor m_highlightColor;
    QColor m_secondaryHighlightColor;
    QColor m_highlightBackgroundColor;
    QColor m_highlightDimmerColor;
    QColor m_overlayBackgroundColor;
    QColor m_backgroundGlowColor;
    QColor m_errorColor;
};

#endif // KREMNIUMPALETTE_H
