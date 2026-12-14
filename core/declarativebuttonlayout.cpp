#include "declarativebuttonlayout.h"
#include <QtQml>

DeclarativeButtonLayout::DeclarativeButtonLayout(QQuickItem *parent) : QQuickItem(parent)
{
}

void DeclarativeButtonLayout::setPreferredWidth(int v)
{
    if (m_preferredWidth == v) return;
    m_preferredWidth = v;
    emit preferredWidthChanged();
    polish();
}

void DeclarativeButtonLayout::componentComplete()
{
    QQuickItem::componentComplete();
    polish();
}

void DeclarativeButtonLayout::updatePolish()
{
    relayout();
}

void DeclarativeButtonLayout::itemChange(ItemChange change, const ItemChangeData &value)
{
    QQuickItem::itemChange(change, value);
    if (change == ItemChildAddedChange) {
        // Button text and visibility often change after the button is added.
        connect(value.item, &QQuickItem::implicitWidthChanged, this, &QQuickItem::polish);
        connect(value.item, &QQuickItem::implicitHeightChanged, this, &QQuickItem::polish);
        connect(value.item, &QQuickItem::visibleChanged, this, &QQuickItem::polish);
        polish();
    } else if (change == ItemChildRemovedChange) {
        disconnect(value.item, nullptr, this, nullptr);
        polish();
    } else if (change == ItemParentHasChanged) {
        // As in Silica, the layout is as wide as its parent unless a width is set.
        if (m_parentItem)
            disconnect(m_parentItem, &QQuickItem::widthChanged, this, &DeclarativeButtonLayout::updateImplicitWidth);
        m_parentItem = value.item;
        if (m_parentItem)
            connect(m_parentItem, &QQuickItem::widthChanged, this, &DeclarativeButtonLayout::updateImplicitWidth);
        updateImplicitWidth();
    }
}

void DeclarativeButtonLayout::updateImplicitWidth()
{
    setImplicitWidth(m_parentItem ? m_parentItem->width() : 0);
}

void DeclarativeButtonLayout::geometryChange(const QRectF &newGeometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(newGeometry, oldGeometry);
    if (newGeometry.width() != oldGeometry.width())
        polish();
}

// Silica rules: buttons on a row have equal width (the widest button or preferredWidth), rows are centered.
void DeclarativeButtonLayout::relayout()
{
    const QList<QQuickItem*> kids = childItems();
    const qreal spacing = 16;
    const qreal w = width();
    QList<QList<QQuickItem*>> rows;
    QList<qreal> rowWidths;
    qreal rowWidth = 0;
    for (QQuickItem *c : kids) {
        if (!c || !c->isVisible())
            continue;
        bool nl = false;
        QObject *attObj = qmlAttachedPropertiesObject<DeclarativeButtonLayout>(c, false);
        if (ButtonLayoutAttached* att = qobject_cast<ButtonLayoutAttached*>(attObj))
            nl = att->newLine();
        qreal cw = c->implicitWidth() > 0 ? c->implicitWidth() : c->width();
        if (m_preferredWidth > cw)
            cw = m_preferredWidth;
        bool full = !rows.isEmpty() && w > 0 && (rows.last().size() + 1) * (qMax(rowWidth, cw) + spacing) - spacing > w;
        if (rows.isEmpty() || (nl && !rows.last().isEmpty()) || full) {
            rows.append(QList<QQuickItem*>());
            rowWidths.append(0);
            rowWidth = 0;
        }
        rows.last().append(c);
        rowWidth = qMax(rowWidth, cw);
        rowWidths.last() = rowWidth;
    }
    qreal y = 0;
    for (int r = 0; r < rows.size(); ++r) {
        const QList<QQuickItem*>& row = rows.at(r);
        const qreal cw = rowWidths.at(r);
        qreal x = (w - row.size() * (cw + spacing) + spacing) / 2;
        if (x < 0)
            x = 0;
        qreal rowH = 0;
        for (QQuickItem* c : row) {
            c->setX(x);
            c->setY(y);
            c->setWidth(cw);
            x += cw + spacing;
            const qreal ch = c->implicitHeight() > 0 ? c->implicitHeight() : c->height();
            if (ch > rowH)
                rowH = ch;
        }
        y += rowH + (r + 1 < rows.size() ? spacing : 0);
    }
    setImplicitHeight(y);
}
