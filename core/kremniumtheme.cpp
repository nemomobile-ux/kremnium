/*
 * Copyright (C) 2025 Chupligin Sergey <neochapay@gmail.com>
 *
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



#include "kremniumtheme.h"
#include <QRegularExpression>

static const float SilicaItemSizeMedium = 100.0f;
// Silica's fontSizeMedium at a pixel ratio of 1
static const float SilicaFontSizeMedium = 32.0f;

KremniumTheme::KremniumTheme(QObject* parent)
    : QObject { parent }
    , m_theme(new Theme(this))
{
    m_fontFamilyHeading = m_theme->fontPath().isEmpty() ? QStringLiteral("sans-serif") : m_theme->fontPath();
    m_fontFamily = m_fontFamilyHeading;
    m_fontSizeTinyBase = m_theme->fontSizeTiny();
    m_fontSizeExtraSmallBase = m_theme->fontSizeSmall();
    m_fontSizeSmallBase = m_theme->fontSizeSmall();
    m_fontSizeMediumBase = m_theme->fontSizeMedium();
    m_fontSizeLargeBase = m_theme->fontSizeLarge();
    m_fontSizeExtraLargeBase = m_theme->fontSizeExtraLarge();
    m_fontSizeHugeBase = m_theme->fontSizeExtraLarge() * 1.2;
    m_fontSizeHuge = m_fontSizeHugeBase;
    m_highlightBackgroundOpacity = 0.3f;
    m_opacityFaint = 0.2f;
    m_opacityLow = 0.4f;
    m_opacityHigh = 0.6f;
    m_opacityOverlay = 0.6f;
    m_horizontalPageMargin = m_theme->itemSpacingLarge();
    m_pageStackIndicatorWidth = m_theme->itemSpacingSmall();
    m_startDragDistance = 20;
    m_minimumPressHighlightTime = 64;
    m_flickDeceleration = 1500.0f;
    m_maximumFlickVelocity = 2500.0f;
    // Silica's icon sizes for its itemSizeMedium of 100; the getters scale them to the item sizes of the Nemo theme
    m_iconSizeExtraSmall = 24;
    m_iconSizeSmall = 32;
    m_iconSizeSmallPlus = 48;
    m_iconSizeMedium = 64;
    m_iconSizeLarge = 96;
    m_iconSizeExtraLarge = 128;
    m_iconSizeLauncher = 86;
    m_buttonWidthExtraSmall = 140;
    m_buttonWidthSmall = 200;
    m_buttonWidthMedium = 300;
    m_buttonWidthLarge = 400;
    // Silica's cover sizes for a pixel ratio of 1; the paddings and fonts of the content scale the same way
    m_coverSizeSmall = QSize(148, 237);
    m_coverSizeLarge = QSize(234, 374);
    m__homePageMargin = m_horizontalPageMargin;
    m_highlightDimmerColor = QColor(QStringLiteral("#000000"));
    m_secondaryColor = QColor(QStringLiteral("#b0ffffff"));
    m_overlayBackgroundColor = QColor(QStringLiteral("#e6000000"));
    m_backgroundGlowColor = QColor(QStringLiteral("#00000000"));
    m_errorColor = QColor(QStringLiteral("#ff4d4d"));
    m__wallpaperOverlayColor = QColor(QStringLiteral("#66000000"));
    m_lightPrimaryColor = QColor(QStringLiteral("#ffffffff"));
    m_lightSecondaryColor = QColor(QStringLiteral("#b0ffffff"));
    m_darkPrimaryColor = QColor(QStringLiteral("#ff000000"));
    m_darkSecondaryColor = QColor(QStringLiteral("#b0000000"));
    m__coverOverlayColor = QColor(QStringLiteral("#33000000"));
    m_colorScheme = LightOnDark;
    m__webviewCustomLayoutWidthScalingFactor = 1.0f;
    connect(m_theme, &Theme::themeUpdated, this, &KremniumTheme::themeChanged);
}

QColor KremniumTheme::rgba(QColor color, float opacity)
{
    color.setAlphaF(qBound(0.0f, opacity, 1.0f));
    return color;
}

// The theme's highlight color stays as it is: the Nemo themes are light on dark and their accent colors are light
// enough. On a light background the color gets darker, so that text in it can be read.
QColor KremniumTheme::highlightFromColor(const QColor& color, int scheme) const
{
    QColor c = color.toRgb();
    c.setAlphaF(1.0f);
    float lightness = c.lightnessF();
    if ((scheme == DarkOnLight && lightness > 0.35f) || (scheme != DarkOnLight && lightness < 0.35f)) {
        c = QColor::fromHslF(c.hslHueF(), c.hslSaturationF(), 0.35f).toRgb();
    }
    return c;
}

QColor KremniumTheme::secondaryHighlightFromColor(const QColor& color, int scheme) const
{
    QColor c = highlightFromColor(color, scheme);
    c.setAlpha(0xb0);
    return c;
}

QColor KremniumTheme::highlightBackgroundFromColor(const QColor& color, int scheme) const
{
    QColor c = highlightFromColor(color, scheme);
    c.setAlphaF(m_highlightBackgroundOpacity);
    return c;
}

// A darker shade of the color on a dark background, a lighter one on a light background
QColor KremniumTheme::highlightDimmerFromColor(const QColor& color, int scheme) const
{
    QColor c = color.toHsl();
    c.setHslF(c.hslHueF(), c.hslSaturationF(), scheme == DarkOnLight ? 0.9f : 0.15f, 1.0f);
    return c.toRgb();
}

float KremniumTheme::pixelRatio() const
{
    // Silica's sizes keep its proportions to the fonts of the Nemo theme
    return m_theme->fontSizeMedium() / SilicaFontSizeMedium;
}

QString KremniumTheme::fontFamilyHeading() const
{
    return m_fontFamilyHeading;
}

QString KremniumTheme::fontFamily() const
{
    return m_fontFamily;
}

int KremniumTheme::fontSizeTiny() const
{
    return m_theme->fontSizeTiny();
}

int KremniumTheme::fontSizeExtraSmall() const
{
    return m_theme->fontSizeSmall()*0.8; //TODO
}

int KremniumTheme::fontSizeSmall() const
{
    return m_theme->fontSizeSmall();
}

int KremniumTheme::fontSizeMedium() const
{
    return m_theme->fontSizeMedium();
}

int KremniumTheme::fontSizeLarge() const
{
    return m_theme->fontSizeLarge();
}

int KremniumTheme::fontSizeExtraLarge() const
{
    return m_theme->fontSizeExtraLarge();
}

int KremniumTheme::fontSizeHuge() const
{
    return m_fontSizeHuge;
}

int KremniumTheme::fontSizeTinyBase() const
{
    return m_fontSizeTinyBase;
}

int KremniumTheme::fontSizeExtraSmallBase() const
{
    return m_fontSizeExtraSmallBase;
}

int KremniumTheme::fontSizeSmallBase() const
{
    return m_fontSizeSmallBase;
}

int KremniumTheme::fontSizeMediumBase() const
{
    return m_fontSizeMediumBase;
}

int KremniumTheme::fontSizeLargeBase() const
{
    return m_fontSizeLargeBase;
}

int KremniumTheme::fontSizeHugeBase() const
{
    return m_fontSizeHugeBase;
}

int KremniumTheme::fontSizeExtraLargeBase() const
{
    return m_fontSizeExtraLargeBase;
}

float KremniumTheme::itemSizeExtraSmall() const
{
    return 70 * pixelRatio();
}

float KremniumTheme::itemSizeSmall() const
{
    return 80 * pixelRatio();
}

float KremniumTheme::itemSizeMedium() const
{
    return 100 * pixelRatio();
}

float KremniumTheme::itemSizeLarge() const
{
    return 110 * pixelRatio();
}

float KremniumTheme::itemSizeExtraLarge() const
{
    return 135 * pixelRatio();
}

float KremniumTheme::itemSizeHuge() const
{
    return 180 * pixelRatio();
}

float KremniumTheme::iconSizeExtraSmall() const
{
    return m_iconSizeExtraSmall * itemSizeMedium() / SilicaItemSizeMedium;
}

float KremniumTheme::iconSizeSmall() const
{
    return m_iconSizeSmall * itemSizeMedium() / SilicaItemSizeMedium;
}

float KremniumTheme::iconSizeSmallPlus() const
{
    return m_iconSizeSmallPlus * itemSizeMedium() / SilicaItemSizeMedium;
}

float KremniumTheme::iconSizeMedium() const
{
    return m_iconSizeMedium * itemSizeMedium() / SilicaItemSizeMedium;
}

float KremniumTheme::iconSizeLarge() const
{
    return m_iconSizeLarge * itemSizeMedium() / SilicaItemSizeMedium;
}

float KremniumTheme::iconSizeExtraLarge() const
{
    return m_iconSizeExtraLarge * itemSizeMedium() / SilicaItemSizeMedium;
}

float KremniumTheme::iconSizeLauncher() const
{
    return m_iconSizeLauncher * itemSizeMedium() / SilicaItemSizeMedium;
}

QStringList KremniumTheme::launcherIconDirectories() const
{
    return m_launcherIconDirectories;
}

float KremniumTheme::buttonWidthExtraSmall() const
{
    return m_buttonWidthExtraSmall;
}

float KremniumTheme::buttonWidthSmall() const
{
    return m_buttonWidthSmall;
}

float KremniumTheme::buttonWidthMedium() const
{
    return m_buttonWidthMedium;
}

float KremniumTheme::buttonWidthLarge() const
{
    return m_buttonWidthLarge;
}

QSize KremniumTheme::coverSizeSmall() const
{
    return (QSizeF(m_coverSizeSmall) * pixelRatio()).toSize();
}

QSize KremniumTheme::coverSizeLarge() const
{
    return (QSizeF(m_coverSizeLarge) * pixelRatio()).toSize();
}

float KremniumTheme::paddingSmall() const
{
    return 6 * pixelRatio();
}

float KremniumTheme::paddingMedium() const
{
    return 12 * pixelRatio();
}

float KremniumTheme::paddingLarge() const
{
    return 24 * pixelRatio();
}

float KremniumTheme::highlightBackgroundOpacity() const
{
    return m_highlightBackgroundOpacity;
}

float KremniumTheme::horizontalPageMargin() const
{
    return paddingLarge();
}

float KremniumTheme::_homePageMargin() const
{
    return m__homePageMargin;
}

float KremniumTheme::opacityOverlay() const
{
    return m_opacityOverlay;
}


QColor KremniumTheme::highlightColor() const
{
    QColor c = m_theme->accentColor();
    return c.isValid() ? c : QColor(QStringLiteral("#00bcd4"));
}

QColor KremniumTheme::highlightBackgroundColor() const
{
    // Silica uses highlight-derived background for highlighted items; ensure contrast with primary text
    QColor base = highlightColor();
    if (!base.isValid())
        base = QColor(QStringLiteral("#00bcd4"));
    base.setAlphaF(qBound(0.0, (double)m_highlightBackgroundOpacity, 1.0));
    return base;
}

QColor KremniumTheme::highlightDimmerColor() const
{
    return m_highlightDimmerColor.isValid() ? m_highlightDimmerColor : QColor(QStringLiteral("#cc000000"));
}

QColor KremniumTheme::primaryColor() const
{
    QColor c = m_theme->textColor();
    return c.isValid() ? c : QColor(QStringLiteral("#ffffffff"));
}

// As in Silica: the text color, dimmed. fillDarkColor of the Nemo theme is a background color, too dark for text.
QColor KremniumTheme::secondaryColor() const
{
    QColor c = primaryColor();
    c.setAlpha(0xb0);
    return c;
}

QColor KremniumTheme::overlayBackgroundColor() const
{
    QColor c = m_theme->backgroundColor();
    if (c.isValid()) return c;
    c = QColor(QStringLiteral("#000000"));
    c.setAlphaF(0.9f);
    return c;
}

QColor KremniumTheme::backgroundGlowColor() const
{
    return m_backgroundGlowColor;
}

QColor KremniumTheme::errorColor() const
{
    return m_errorColor;
}

QColor KremniumTheme::_wallpaperOverlayColor() const
{
    return m__wallpaperOverlayColor;
}

QColor KremniumTheme::lightPrimaryColor() const
{
    return m_lightPrimaryColor;
}

QColor KremniumTheme::lightSecondaryColor() const
{
    return m_lightSecondaryColor;
}

QColor KremniumTheme::darkPrimaryColor() const
{
    return m_darkPrimaryColor;
}

QColor KremniumTheme::darkSecondaryColor() const
{
    return m_darkSecondaryColor;
}

float KremniumTheme::pageStackIndicatorWidth() const
{
    return m_pageStackIndicatorWidth;
}

float KremniumTheme::opacityFaint() const
{
    return m_opacityFaint;
}

float KremniumTheme::opacityLow() const
{
    return m_opacityLow;
}

float KremniumTheme::opacityHigh() const
{
    return m_opacityHigh;
}

// As in Silica: the highlight color, dimmed
QColor KremniumTheme::secondaryHighlightColor() const
{
    QColor c = highlightColor();
    c.setAlpha(0xb0);
    return c;
}

QColor KremniumTheme::_coverOverlayColor() const
{
    return m__coverOverlayColor;
}

KremniumTheme::ColorScheme KremniumTheme::colorScheme() const
{
    return m_colorScheme;
}

int KremniumTheme::lightOnDark() const
{
    return LightOnDark;
}

int KremniumTheme::darkOnLight() const
{
    return DarkOnLight;
}

float KremniumTheme::flickDeceleration() const
{
    return m_flickDeceleration;
}

float KremniumTheme::maximumFlickVelocity() const
{
    return m_maximumFlickVelocity;
}

QUrl KremniumTheme::backgroundImage() const
{
    return m_backgroundImage;
}

QUrl KremniumTheme::_homeBackgroundImage() const
{
    return m__homeBackgroundImage;
}

int KremniumTheme::startDragDistance() const
{
    return m_startDragDistance;
}

int KremniumTheme::minimumPressHighlightTime() const
{
    return m_minimumPressHighlightTime;
}

float KremniumTheme::_webviewCustomLayoutWidthScalingFactor() const
{
    return m__webviewCustomLayoutWidthScalingFactor;
}

QString KremniumTheme::highlightText(const QVariant& text, const QVariant& pattern, const QVariant& color) const
{
    // A delegate that is being removed has an undefined text: show nothing, not "undefined"
    QString escaped = text.toString().toHtmlEscaped();
    QString pat = pattern.toString();
    if (pat.isEmpty())
        return escaped;
    QString patEsc = QRegularExpression::escape(pat);
    QRegularExpression re(QStringLiteral("(%1)").arg(patEsc), QRegularExpression::CaseInsensitiveOption);
    QColor c = color.value<QColor>();
    if (!c.isValid() && color.canConvert<QString>()) c = QColor(color.toString());
    QString col = c.isValid() ? c.name(QColor::HexArgb) : QStringLiteral("#ffffff");
    return QString(escaped).replace(re, QStringLiteral("<font color='%1'>\\1</font>").arg(col));
}
