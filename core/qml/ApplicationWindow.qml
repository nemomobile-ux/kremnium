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

// An Item, as in Silica: libsailfishapp loads it into a QQuickView, which discards a window root.
// Without a parent (QQmlApplicationEngine, createObject(null)) it shows itself in its own NemoWindow.
Item {
    id: applicationWindow

    property var cover
    property var initialPage
    property Item mainPage
    property int allowedOrientations: Qt.PortraitOrientation | Qt.LandscapeOrientation | Qt.InvertedPortraitOrientation | Qt.InvertedLandscapeOrientation
    property int defaultAllowedOrientations: allowedOrientations
    readonly property int orientation: width > height ? Qt.LandscapeOrientation : Qt.PortraitOrientation
    property int _defaultPageOrientations: 15 // Orientation.All
    property int _defaultLabelFormat: Text.AutoText
    property real bottomMargin: 0
    property alias contentItem: content
    readonly property bool applicationActive: Qt.application.state === Qt.ApplicationActive

    // Silica-like page stack wrapper
    property alias pageStack: pageStackItem

    property var _hostWindow: null

    // As in Silica, the pages leave the space of the keyboard free; the keyboard rectangle is in window coordinates
    property real _keyboardHeight: {
        let rect = Qt.inputMethod.keyboardRectangle
        if (!Qt.application.active || !Qt.inputMethod.visible || rect.height <= 0)
            return 0
        return Math.max(0, Math.min(height, height - rect.y))
    }
    on_KeyboardHeightChanged: Qt.callLater(_showActiveFocusItem)

    // Scrolls the flickable around the focused item so that the item is not under the keyboard
    function _showActiveFocusItem() {
        let window = applicationWindow.Window.window
        let item = window ? window.activeFocusItem : null
        if (!item || _keyboardHeight <= 0)
            return
        let parentItem = item.parent
        // SilicaListView scrolls a ListView that does not flick itself
        while (parentItem && !(parentItem instanceof Flickable && parentItem.interactive))
            parentItem = parentItem.parent
        let flickable = parentItem as Flickable
        if (!flickable)
            return
        let top = item.mapToItem(flickable.contentItem, 0, 0).y - Theme.itemSpacingMedium
        let bottom = item.mapToItem(flickable.contentItem, 0, item.height).y + Theme.itemSpacingMedium
        let contentY = flickable.contentY
        if (bottom > contentY + flickable.height)
            contentY = bottom - flickable.height
        if (top < contentY)
            contentY = top
        let minContentY = flickable.originY - flickable.topMargin
        let maxContentY = flickable.originY + flickable.contentHeight + flickable.bottomMargin - flickable.height
        flickable.contentY = Math.max(minContentY, Math.min(contentY, maxContentY))
    }
    Connections {
        target: applicationWindow.Window.window
        function onActiveFocusItemChanged() {
            Qt.callLater(applicationWindow._showActiveFocusItem)
        }
    }

    function activate() {
        var w = applicationWindow.Window.window
        if (w) {
            w.raise()
            w.requestActivate()
        }
    }

    function _pushInitialPage() {
        if (initialPage)
            pageStackItem.push(initialPage)
    }

    function _showInOwnWindow() {
        if (parent)
            return
        _hostWindow = hostWindowComponent.createObject(null, { width: width, height: height })
        parent = _hostWindow.contentItem
        anchors.fill = parent
    }

    width: Qt.application.screens.length > 0 ? Qt.application.screens[0].width : 540
    height: Qt.application.screens.length > 0 ? Qt.application.screens[0].height : 960

    property bool _screenSync: {
        if (Screen && Screen._overrideWidth !== undefined) {
            Screen._overrideWidth = width
            Screen._overrideHeight = height
        }
        return true
    }

    onWidthChanged: if (Screen && Screen._overrideWidth !== undefined) Screen._overrideWidth = width
    onHeightChanged: if (Screen && Screen._overrideHeight !== undefined) Screen._overrideHeight = height
    Component.onCompleted: {
        if (Screen && Screen._overrideWidth !== undefined) {
            Screen._overrideWidth = width
            Screen._overrideHeight = height
        }
        // A QQuickView sets the parent only after creating the root object.
        Qt.callLater(_showInOwnWindow)
    }

    // Qt 6 completes it after the app's root and before setSource() returns
    QtObject {
        Component.onCompleted: applicationWindow._pushInitialPage()
    }

    Component {
        id: hostWindowComponent

        NemoWindow {
            visible: true
        }
    }

    Rectangle {
        id: background
        anchors.fill: parent
        z: -1
        color: Theme.backgroundColor
    }

    Item {
        id: pageStackItem
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: parent.height - Math.max(applicationWindow.bottomMargin, applicationWindow._keyboardHeight)

        property alias depth: stackView.depth
        property Item currentPage: stackView.currentItem
        property alias busy: stackView.busy

        function _makeAnimator(resultItem) {
            var obj = Qt.createQmlObject('import QtQuick 2.0; QtObject { signal pageCompleted(var page); property var page: null }', pageStackItem, "PageStackAnimator")
            obj.page = resultItem
            Qt.callLater(function() {
                try { obj.pageCompleted(resultItem ? resultItem : stackView.currentItem) } catch(e) {}
                try { obj.destroy(5000) } catch(e) {}
            })
            return obj
        }

        // As in Silica, a page can be given by its type name, e.g. "Sailfish.Silica.DatePickerDialog"
        function _page(page) {
            var name = typeof page === "string" ? page.match(/^(Sailfish\.(?:Silica|Pickers))\.(\w+)$/) : null
            if (name)
                return Qt.createComponent(name[1], name[2])
            if (typeof page === "string" && !/^([a-zA-Z][a-zA-Z0-9+.-]*:|\/)/.test(page))
                return _relativePage(page)
            return page
        }

        // Silica resolves a relative URL against the caller's file: try that file, the current page, then the app's
        // main file. The page may be declared in another file: harbour-barcode declares its ScanPage in the main
        // file, and ScanPage.qml pushes "SettingsPage.qml" from its own folder.
        function _relativePage(page) {
            var callerUrl = _callerUrl()
            if (callerUrl) {
                var callerComponent = Qt.createComponent(_resolved(page, callerUrl))
                if (callerComponent.status !== Component.Error)
                    return callerComponent
            }
            var url = page
            var bases = [stackView.currentItem, applicationWindow]
            for (var i = 0; i < bases.length; i++) {
                if (!bases[i])
                    continue
                url = Qt.resolvedUrl(page, bases[i])
                var component = Qt.createComponent(url)
                if (component.status !== Component.Error)
                    return component
            }
            return url
        }

        // The first file on the JavaScript stack outside of this module ("push@qrc:/Sailfish/Silica/...:210")
        function _callerUrl() {
            var frames = new Error().stack.split("\n")
            for (var i = 0; i < frames.length; i++) {
                var url = frames[i].replace(/^[^@]*@/, "").replace(/:\d+$/, "")
                if (/^[a-z]+:/.test(url) && url.indexOf("/Sailfish/Silica/") < 0)
                    return url
            }
            return ""
        }

        function _resolved(page, baseUrl) {
            var url = baseUrl.substring(0, baseUrl.lastIndexOf("/") + 1) + page
            while (/\/[^\/.][^\/]*\/\.\.\//.test(url))
                url = url.replace(/\/[^\/.][^\/]*\/\.\.\//, "/")
            return url.replace(/\/\.\//g, "/")
        }

        // A page that fails to load is not pushed: StackView would keep an empty entry and the page below it visible
        function _loadable(page) {
            var component = page
            if (page && page.createObject === undefined && !(page instanceof Item))
                component = Qt.createComponent(page)
            if (component && component.status === Component.Error) {
                console.warn(component.errorString())
                return false
            }
            return true
        }

        // As in Silica, a page may change the stack in onStatusChanged (the harbour-sailhub setup wizard clears it
        // and pushes its first page). StackView refuses a change while it completes one: run it after that one.
        property int _changing: 0
        property var _queued: []
        function _change(operation) {
            if (_changing > 0) {
                _queued.push(operation)
                if (_queued.length === 1)
                    Qt.callLater(_runQueued)
                return null
            }
            _changing++
            try {
                return operation()
            } finally {
                _changing--
            }
        }
        function _runQueued() {
            var operations = _queued
            _queued = []
            for (var i = 0; i < operations.length; i++)
                _change(operations[i])
        }

        function push(page, properties, operation) {
            page = _page(page)
            if (!_loadable(page))
                return null
            return _change(function() {
                var item = stackView.push(page, properties === undefined ? {} : properties, operation)
                pageStackItem.currentPage = stackView.currentItem
                return item
            })
        }
        function pop(page, operation) {
            return _change(function() {
                var item = stackView.pop(page, operation)
                pageStackItem.currentPage = stackView.currentItem
                return item
            })
        }
        function replace(page, properties, operation) {
            page = _page(page)
            if (!_loadable(page))
                return null
            return _change(function() {
                var item = stackView.replace(page, properties === undefined ? {} : properties, operation)
                pageStackItem.currentPage = stackView.currentItem
                return item
            })
        }
        function clear() {
            _change(function() {
                stackView.clear()
                pageStackItem.currentPage = null
            })
        }
        function animatorPush(page, properties, operation) {
            var item = push(page, properties, operation)
            return _makeAnimator(item ? item : stackView.currentItem)
        }
        function animatorPop(page, operation) {
            var item = pop(page, operation)
            return _makeAnimator(stackView.currentItem)
        }
        function animatorReplace(page, properties, operation) {
            var item = replace(page, properties, operation)
            return _makeAnimator(item ? item : stackView.currentItem)
        }

        property var _attachedPage: null
        property var _attachedProperties: ({})
        // As in Silica, the page is attached to the current page, and stays attached when the user goes back to it
        property Item _attachedTo: null
        property var _currentContainer: ({ attachedContainer: null })

        // The page on top of the stack: the current item is still the old page while a page activates after pop()
        // and null while the initial page activates (harbour-fahrplan2 attaches in onStatusChanged)
        function pushAttached(page, properties) {
            _attachedPage = page
            _attachedProperties = properties === undefined ? {} : properties
            _attachedTo = stackView.depth > 0 ? stackView.get(stackView.depth - 1, StackView.DontLoad) : null
            return page
        }
        function popAttached(page, operation) {
            _attachedPage = null
            _attachedProperties = {}
            _attachedTo = null
            return null
        }
        function navigateForward(operation) {
            if (_attachedPage && _attachedTo === stackView.currentItem)
                return push(_attachedPage, _attachedProperties, operation)
            return null
        }
        // As in Silica, the first page from the top for which func returns true
        function find(func) {
            return stackView.find(func)
        }
        function navigateBack(operation) {
            return pop(undefined, operation)
        }
        // As in Silica: the page below and above PAGE, by default the current page
        function previousPage(page) {
            var index = page ? page.StackView.index : stackView.depth - 1
            return index > 0 ? stackView.get(index - 1, StackView.DontLoad) : null
        }
        function nextPage(page) {
            var index = page ? page.StackView.index : stackView.depth - 1
            return index >= 0 && index + 1 < stackView.depth ? stackView.get(index + 1, StackView.DontLoad) : null
        }

        // Back gesture, from the swipe handler of Page: the current page follows the finger and the previous page
        // shows under it, as in Nemo's ApplicationWindow. On release the page goes back or slides back in.
        property Item _backPage: null
        property Item _backPreviousPage: null
        property real _backDistance: 0
        property bool _backPopOnFinish: false

        function _backGestureMove(distance) {
            if (!_backPage) {
                if (stackView.depth < 2 || stackView.busy || backGestureAnimation.running)
                    return
                _backPage = stackView.currentItem
                _backPreviousPage = stackView.get(stackView.depth - 2, StackView.ForceLoad)
                _backPreviousPage.visible = true
            }
            _backDistance = Math.max(0, Math.min(distance, stackView.width))
        }
        function _backGestureEnd(velocity) {
            if (!_backPage)
                return
            var threshold = Theme.itemSizeLarge > 0 ? Theme.itemSizeLarge : 64
            if (_backDistance >= threshold)
                _backPopOnFinish = velocity > -stackView.width
            else
                _backPopOnFinish = velocity > stackView.width
            backGestureAnimation.to = _backPopOnFinish ? stackView.width : 0
            backGestureAnimation.start()
        }
        on_BackDistanceChanged: {
            if (_backPage) {
                _backPage.x = _backDistance
                _backPreviousPage.x = (_backDistance - stackView.width) / 3
            }
        }

        NumberAnimation {
            id: backGestureAnimation
            target: pageStackItem
            property: "_backDistance"
            duration: 200
            easing.type: Easing.OutCubic

            onStopped: {
                var page = pageStackItem._backPage
                var previousPage = pageStackItem._backPreviousPage
                pageStackItem._backPage = null
                pageStackItem._backDistance = 0
                if (pageStackItem._backPopOnFinish)
                    stackView.pop(StackView.Immediate)
                else
                    previousPage.visible = false
                page.x = 0
                previousPage.x = 0
            }
        }

        // The moving page gets the window background, so the previous page doesn't show through it
        Rectangle {
            parent: pageStackItem._backPage
            visible: parent !== null
            z: -1
            anchors.fill: parent
            color: Theme.backgroundColor
        }

        function completeAnimation() { }
        function _emitPageStackBusyChanged() { }

        StackView {
            id: stackView
            anchors.fill: parent
            focus: true

            onCurrentItemChanged: pageStackItem.currentPage = currentItem
            Component.onCompleted: pageStackItem.currentPage = currentItem
        }

        Item {
            id: content
            anchors.fill: stackView
        }
    }

    Item {
        id: coverHost
        anchors.fill: parent
        z: -2
        visible: false

        Loader {
            id: coverLoader
            anchors.fill: parent
            property string _resolvedSource: {
                var c = applicationWindow.cover
                if (typeof c === "string" || c instanceof String) {
                    if (c === "private/DefaultCover.qml" || c.indexOf("/private/DefaultCover.qml") !== -1)
                        return Qt.resolvedUrl("DefaultCover.qml")
                    return c
                }
                return ""
            }
            active: applicationWindow.cover !== null && applicationWindow.cover !== undefined && (typeof applicationWindow.cover === "string" || applicationWindow.cover instanceof String || !!(applicationWindow.cover && applicationWindow.cover.createObject))
            sourceComponent: (applicationWindow.cover && applicationWindow.cover.createObject) ? applicationWindow.cover : null
            source: _resolvedSource
            onLoaded: {
                if (item) {
                    item.visible = true
                }
            }
        }
    }

    onCoverChanged: {
        // if cover is an Item instance, reparent into host
        if (cover && cover !== null && typeof cover === "object" && !cover.createObject && !(typeof cover === "string" || cover instanceof String)) {
            try {
                if (cover.parent !== coverHost) cover.parent = coverHost
                cover.anchors.fill = coverHost
                cover.visible = true
            } catch(e) {}
        }
    }

    // Component.onCompleted handled above to also sync Screen overrides

}
