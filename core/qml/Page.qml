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
    override property Silica.Palette palette: Silica.Palette {}

    readonly property double backGestureThreshold: Theme.itemSizeLarge > 0 ? Theme.itemSizeLarge : 64
    // StackView numbers its states Inactive, Deactivating, Activating, Active; PageStatus (Silica) numbers them
    // Inactive, Activating, Active, Deactivating (0-3)
    property int status: [0, 3, 1, 2][StackView.status]
    property var headerTools
    property bool isPortrait: width <= height || height <= 0
    property bool isLandscape: !isPortrait
    property int orientation: isPortrait ? Qt.PortraitOrientation : Qt.LandscapeOrientation
    property int allowedOrientations: Qt.PortraitOrientation | Qt.LandscapeOrientation | Qt.InvertedPortraitOrientation | Qt.InvertedLandscapeOrientation
    // As in Silica, the app can stop the swipe to the attached page (harbour-fahrplan2: until both stations are set)
    property bool canNavigateForward: true
    property bool showNavigationIndicator: true
    property bool backNavigation: true
    // As in Silica, on when a page is attached to this page (pushAttached)
    property bool forwardNavigation: _hasAttachedPage
    readonly property bool _hasAttachedPage: StackView.view !== null && StackView.view.parent._attachedTo === page
    readonly property bool _canSwipeForward: forwardNavigation && canNavigateForward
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
        // Before the window is set (an initial page that activates while the window loads), the page stack of a
        // Silica ApplicationWindow is the parent of the StackView
        var view = StackView.view
        var s = app ? app.pageStack : (view && view.parent && view.parent.pushAttached ? view.parent : view)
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
            previousPage: function(p) { return s.previousPage ? s.previousPage(p) : null },
            nextPage: function(p) { return s.nextPage ? s.nextPage(p) : null },
            find: function(f) { return s.find ? s.find(f) : null },
            completeAnimation: function() { if (s.completeAnimation) s.completeAnimation() },
            _stack: s
        }
    }

    // Silica's private height of the screen in the page orientation (harbour-plotter, harbour-solver)
    readonly property real _screenHeight: isPortrait ? Silica.Screen.height : Silica.Screen.width

    clip: true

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
        // As in Silica, the first page cannot go back: its content keeps sideways drags (harbour-papocchio)
        enabled: page._backSwipeEnabled && ((page.backNavigation && page.StackView.index > 0) || page._canSwipeForward)
        // As in Silica, content that scrolls sideways keeps the drag (harbour-sailmines board)
        onGrabChanged: function(transition, point) {
            if (transition !== PointerDevice.GrabPassive)
                return
            var position = page.mapFromItem(null, point.scenePosition.x, point.scenePosition.y)
            if (page._sidewaysFlickableAt(position.x, position.y))
                grabPermissions = PointerHandler.CanTakeOverFromHandlersOfSameType | PointerHandler.ApprovesTakeOverByAnything
            else
                grabPermissions = PointerHandler.CanTakeOverFromItems | PointerHandler.CanTakeOverFromHandlersOfDifferentType
                                  | PointerHandler.ApprovesTakeOverByAnything
        }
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
            if (page._canSwipeForward && distance < -page.backGestureThreshold) {
                if (stack && stack.navigateForward)
                    stack.navigateForward()
                else if (page.pageStack)
                    page.pageStack.navigateForward()
            }
            distance = 0
        }
    }

    function _sidewaysFlickableAt(x, y) {
        var item = page.childAt(x, y)
        var position = Qt.point(x, y)
        while (item) {
            if (item instanceof Flickable && item.interactive && item.flickableDirection !== Flickable.VerticalFlick
                    && item.contentWidth > item.width)
                return true
            position = item.parent.mapToItem(item, position.x, position.y)
            item = item.childAt(position.x, position.y)
        }
        return false
    }

    // As in Silica, a glow at the right edge tells that a swipe to the left goes to the attached page
    Rectangle {
        objectName: "forwardIndicator"
        visible: page.showNavigationIndicator && page._hasAttachedPage && page._canSwipeForward
        x: page.width - width / 2
        // Theme is Nemo's here: itemHeightLarge and itemSpacingLarge are Silica's itemSizeLarge and paddingLarge
        y: Math.round((Theme.itemHeightLarge - height) / 2)
        z: 1000
        width: Theme.itemSpacingLarge
        height: width
        radius: width / 2
        color: page.palette.highlightColor
    }
}
