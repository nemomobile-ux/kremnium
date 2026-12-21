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

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Window

import Nemo
import Nemo.Controls
import Sailfish.Silica 1.0 as Silica

NemoPage {
    id: page

    // Silica's palette: the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    // A color that is not set here comes from the nearest ancestor with a Silica palette, at the top from Theme.
    override property Silica.Palette palette: Silica.Palette {
        parentPalette: {
            for (let item = page.parent; item; item = item.parent) {
                if (item.palette && item.palette._silicaPalette) {
                    return item.palette
                }
            }
            return null
        }
    }

    readonly property double backGestureThreshold: Theme.itemSizeLarge > 0 ? Theme.itemSizeLarge : 64
    // StackView numbers its states Inactive, Deactivating, Activating, Active; PageStatus (Silica) numbers them
    // Inactive, Activating, Active, Deactivating (0-3)
    property int status: [0, 3, 1, 2][StackView.status]
    property var headerTools
    property bool isPortrait: width <= height || height <= 0
    property bool isLandscape: !isPortrait
    property int orientation: isPortrait ? Qt.PortraitOrientation : Qt.LandscapeOrientation
    property int allowedOrientations: Qt.PortraitOrientation | Qt.LandscapeOrientation | Qt.InvertedPortraitOrientation | Qt.InvertedLandscapeOrientation
    property bool canNavigateForward: false
    property bool showNavigationIndicator: true
    property bool backNavigation: true
    property bool forwardNavigation: true
    property bool highContrast: false
    property var mainPage
    property color backgroundColor: "transparent"
    property bool _backSwipeEnabled: true
    // The last page stack the page was on. In Silica pageStack stays valid in a page that was taken off the stack,
    // e.g. pageStack.clear() followed by pageStack.push() in one handler (harbour-ostos ItemEditPage).
    property var _lastPageStack: null
    onPageStackChanged: {
        if (pageStack)
            _lastPageStack = pageStack
    }

    property var pageStack: {
        var w = page.Window.window
        var app = null
        if (w) {
            var roots = w.contentItem.children
            for (var i = 0; i < roots.length; i++) {
                if (roots[i].pageStack) {
                    app = roots[i]
                    break
                }
            }
        }
        var s = app ? app.pageStack : (StackView.view ? StackView.view : null)
        if (!s) return _lastPageStack
        if (s.currentPage) return s
        // fallback proxy during initialization
        return {
            currentPage: page,
            depth: s.depth ? s.depth : 1,
            push: function(p, pr, op) { return s.push(p, pr, op) },
            pop: function(p, op) { return s.pop(p, op) },
            replace: function(p, pr, op) { return s.replace(p, pr, op) },
            clear: function() { return s.clear() },
            animatorPush: function(p, pr, op) { return s.animatorPush ? s.animatorPush(p, pr, op) : s.push(p, pr, op) },
            animatorPop: function(p, op) { return s.animatorPop ? s.animatorPop(p, op) : s.pop(p, op) },
            animatorReplace: function(p, pr, op) { return s.animatorReplace ? s.animatorReplace(p, pr, op) : s.replace(p, pr, op) },
            pushAttached: function(p, pr) { return s.pushAttached ? s.pushAttached(p, pr) : null },
            popAttached: function(p, op) { return s.popAttached ? s.popAttached(p, op) : null },
            navigateForward: function(op) { return s.navigateForward ? s.navigateForward(op) : null },
            navigateBack: function(op) { return s.navigateBack ? s.navigateBack(op) : (s.pop ? s.pop(undefined, op) : null) },
            completeAnimation: function() { if (s.completeAnimation) s.completeAnimation() },
            _stack: s
        }
    }

    default property alias __content: content.data

    clip: true

    Item {
        id: content
        anchors.fill: parent
        clip: true
    }

    // As in Silica, a swipe to the right anywhere on the page goes back. A handler of the page: it takes over only
    // after a horizontal move, so taps and vertical flicks still reach the content. In a Silica ApplicationWindow the
    // page follows the finger (_backGestureMove of its page stack, the parent of the StackView); elsewhere it goes
    // back on release past the threshold.
    DragHandler {
        id: backSwipeHandler
        property real distance: 0
        readonly property Item stack: page.StackView.view ? page.StackView.view.parent : null
        target: null
        yAxis.enabled: false
        enabled: page._backSwipeEnabled && (page.backNavigation || page.forwardNavigation)
        onActiveTranslationChanged: {
            if (!active)
                return
            distance = activeTranslation.x
            if (page.backNavigation && stack && stack._backGestureMove)
                stack._backGestureMove(distance)
        }
        onActiveChanged: {
            if (active)
                return
            if (stack && stack._backGestureEnd)
                stack._backGestureEnd(centroid.velocity.x)
            else if (page.backNavigation && distance > page.backGestureThreshold && page.pageStack
                     && page.pageStack.depth > 1)
                page.pageStack.navigateBack()
            // As in Silica, a swipe to the left goes to the page attached with pushAttached
            if (page.forwardNavigation && distance < -page.backGestureThreshold) {
                if (stack && stack.navigateForward)
                    stack.navigateForward()
                else if (page.pageStack)
                    page.pageStack.navigateForward()
            }
            distance = 0
        }
    }
}
