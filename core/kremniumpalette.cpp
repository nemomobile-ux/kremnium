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

#include "kremniumpalette.h"
#include "kremniumtheme.h"

static QPointer<KremniumTheme> s_theme;

KremniumPalette::KremniumPalette(QObject* parent)
    : QObject(parent)
    , m_colorScheme(-1)
{
    if (s_theme) {
        connect(s_theme, &KremniumTheme::themeChanged, this, &KremniumPalette::paletteChanged);
    }
}

void KremniumPalette::setTheme(KremniumTheme* theme)
{
    s_theme = theme;
}

KremniumPalette* KremniumPalette::parentPalette() const
{
    return m_parentPalette;
}

void KremniumPalette::setParentPalette(KremniumPalette* palette)
{
    if (palette == m_parentPalette || palette == this) {
        return;
    }
    if (m_parentPalette) {
        disconnect(m_parentPalette, &KremniumPalette::paletteChanged, this, &KremniumPalette::paletteChanged);
    }
    m_parentPalette = palette;
    if (m_parentPalette) {
        connect(m_parentPalette, &KremniumPalette::paletteChanged, this, &KremniumPalette::paletteChanged);
    }
    emit parentPaletteChanged();
    emit paletteChanged();
}

bool KremniumPalette::isSilicaPalette() const
{
    return true;
}

int KremniumPalette::colorScheme() const
{
    if (m_colorScheme >= 0) {
        return m_colorScheme;
    }
    if (m_parentPalette) {
        return m_parentPalette->colorScheme();
    }
    if (s_theme) {
        return s_theme->colorScheme();
    }
    return KremniumTheme::LightOnDark;
}

void KremniumPalette::setColorScheme(int colorScheme)
{
    if (colorScheme == m_colorScheme) {
        return;
    }
    m_colorScheme = colorScheme;
    emit paletteChanged();
}

void KremniumPalette::resetColorScheme()
{
    setColorScheme(-1);
}

QColor KremniumPalette::primaryColor() const
{
    if (m_primaryColor.isValid()) {
        return m_primaryColor;
    }
    // A palette with its own color scheme has the text colors of that scheme
    if (m_colorScheme >= 0 && s_theme) {
        if (m_colorScheme == KremniumTheme::DarkOnLight) {
            return s_theme->darkPrimaryColor();
        }
        return s_theme->lightPrimaryColor();
    }
    if (m_parentPalette) {
        return m_parentPalette->primaryColor();
    }
    if (s_theme) {
        return s_theme->primaryColor();
    }
    return QColor();
}

void KremniumPalette::setPrimaryColor(const QColor& color)
{
    setColor(m_primaryColor, color);
}

void KremniumPalette::resetPrimaryColor()
{
    resetColor(m_primaryColor);
}

QColor KremniumPalette::secondaryColor() const
{
    if (m_secondaryColor.isValid()) {
        return m_secondaryColor;
    }
    // A palette with its own color scheme has the text colors of that scheme
    if (m_colorScheme >= 0 && s_theme) {
        if (m_colorScheme == KremniumTheme::DarkOnLight) {
            return s_theme->darkSecondaryColor();
        }
        return s_theme->lightSecondaryColor();
    }
    if (m_parentPalette) {
        return m_parentPalette->secondaryColor();
    }
    if (s_theme) {
        return s_theme->secondaryColor();
    }
    return QColor();
}

void KremniumPalette::setSecondaryColor(const QColor& color)
{
    setColor(m_secondaryColor, color);
}

void KremniumPalette::resetSecondaryColor()
{
    resetColor(m_secondaryColor);
}

QColor KremniumPalette::highlightColor() const
{
    if (m_highlightColor.isValid()) {
        return m_highlightColor;
    }
    if (m_parentPalette) {
        return m_parentPalette->highlightColor();
    }
    if (s_theme) {
        return s_theme->highlightColor();
    }
    return QColor();
}

void KremniumPalette::setHighlightColor(const QColor& color)
{
    setColor(m_highlightColor, color);
}

void KremniumPalette::resetHighlightColor()
{
    resetColor(m_highlightColor);
}

QColor KremniumPalette::secondaryHighlightColor() const
{
    if (m_secondaryHighlightColor.isValid()) {
        return m_secondaryHighlightColor;
    }
    if (m_parentPalette) {
        return m_parentPalette->secondaryHighlightColor();
    }
    if (s_theme) {
        return s_theme->secondaryHighlightColor();
    }
    return QColor();
}

void KremniumPalette::setSecondaryHighlightColor(const QColor& color)
{
    setColor(m_secondaryHighlightColor, color);
}

void KremniumPalette::resetSecondaryHighlightColor()
{
    resetColor(m_secondaryHighlightColor);
}

QColor KremniumPalette::highlightBackgroundColor() const
{
    if (m_highlightBackgroundColor.isValid()) {
        return m_highlightBackgroundColor;
    }
    if (m_parentPalette) {
        return m_parentPalette->highlightBackgroundColor();
    }
    if (s_theme) {
        return s_theme->highlightBackgroundColor();
    }
    return QColor();
}

void KremniumPalette::setHighlightBackgroundColor(const QColor& color)
{
    setColor(m_highlightBackgroundColor, color);
}

void KremniumPalette::resetHighlightBackgroundColor()
{
    resetColor(m_highlightBackgroundColor);
}

QColor KremniumPalette::highlightDimmerColor() const
{
    if (m_highlightDimmerColor.isValid()) {
        return m_highlightDimmerColor;
    }
    if (m_parentPalette) {
        return m_parentPalette->highlightDimmerColor();
    }
    if (s_theme) {
        return s_theme->highlightDimmerColor();
    }
    return QColor();
}

void KremniumPalette::setHighlightDimmerColor(const QColor& color)
{
    setColor(m_highlightDimmerColor, color);
}

void KremniumPalette::resetHighlightDimmerColor()
{
    resetColor(m_highlightDimmerColor);
}

QColor KremniumPalette::overlayBackgroundColor() const
{
    if (m_overlayBackgroundColor.isValid()) {
        return m_overlayBackgroundColor;
    }
    if (m_parentPalette) {
        return m_parentPalette->overlayBackgroundColor();
    }
    if (s_theme) {
        return s_theme->overlayBackgroundColor();
    }
    return QColor();
}

void KremniumPalette::setOverlayBackgroundColor(const QColor& color)
{
    setColor(m_overlayBackgroundColor, color);
}

void KremniumPalette::resetOverlayBackgroundColor()
{
    resetColor(m_overlayBackgroundColor);
}

QColor KremniumPalette::backgroundGlowColor() const
{
    if (m_backgroundGlowColor.isValid()) {
        return m_backgroundGlowColor;
    }
    if (m_parentPalette) {
        return m_parentPalette->backgroundGlowColor();
    }
    if (s_theme) {
        return s_theme->backgroundGlowColor();
    }
    return QColor();
}

void KremniumPalette::setBackgroundGlowColor(const QColor& color)
{
    setColor(m_backgroundGlowColor, color);
}

void KremniumPalette::resetBackgroundGlowColor()
{
    resetColor(m_backgroundGlowColor);
}

QColor KremniumPalette::errorColor() const
{
    if (m_errorColor.isValid()) {
        return m_errorColor;
    }
    if (m_parentPalette) {
        return m_parentPalette->errorColor();
    }
    if (s_theme) {
        return s_theme->errorColor();
    }
    return QColor();
}

void KremniumPalette::setErrorColor(const QColor& color)
{
    setColor(m_errorColor, color);
}

void KremniumPalette::resetErrorColor()
{
    resetColor(m_errorColor);
}

void KremniumPalette::setColor(QColor& own, const QColor& color)
{
    if (own == color) {
        return;
    }
    own = color;
    emit paletteChanged();
}

void KremniumPalette::resetColor(QColor& own)
{
    if (!own.isValid()) {
        return;
    }
    own = QColor();
    emit paletteChanged();
}
