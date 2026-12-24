/****************************************************************************************

  imported from https://github.com/CODeRUS/better-sailfishos-qmltypes/blob/master/Sailfish/Silica/Separator.qml

**
** Copyright (C) 2013 Jolla Ltd.
** Contact: Andrew den Exter <andrew.den.exter@jollamobile.com>
** All rights reserved.
**
** This file is part of Sailfish Silica UI component package.
**
** You may use this file under the terms of BSD license as follows:
**
** Redistribution and use in source and binary forms, with or without
** modification, are permitted provided that the following conditions are met:
**     * Redistributions of source code must retain the above copyright
**       notice, this list of conditions and the following disclaimer.
**     * Redistributions in binary form must reproduce the above copyright
**       notice, this list of conditions and the following disclaimer in the
**       documentation and/or other materials provided with the distribution.
**     * Neither the name of the Jolla Ltd nor the
**       names of its contributors may be used to endorse or promote products
**       derived from this software without specific prior written permission.
**
** THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
** ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
** WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
** DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDERS OR CONTRIBUTORS BE LIABLE FOR
** ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
** (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
** LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
** ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
** (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
** SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
**
****************************************************************************************/

import QtQuick 2.0
import Sailfish.Silica 1.0

// Silica draws this with the private Underline item; here a horizontal gradient: strong at the aligned side,
// fading out to the other side (both sides for Qt.AlignHCenter).
Item {
    id: separator
    // Silica's palette: the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    // A color that is not set here comes from the nearest ancestor with a Silica palette, at the top from Theme.
    override property Palette palette: Palette {}

    property color color: separator.palette.primaryColor
    property int horizontalAlignment: Qt.AlignLeft

    readonly property color _strongColor: Theme.rgba(color, Theme.opacityHigh)
    readonly property color _halfColor: Theme.rgba(color, Theme.opacityHigh / 2)
    readonly property color _fadedColor: Theme.rgba(color, 0.0)

    implicitHeight: 2

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0.0
                color: separator.horizontalAlignment === Qt.AlignLeft ? separator._strongColor : separator._fadedColor
            }
            GradientStop {
                position: 0.5
                color: separator.horizontalAlignment === Qt.AlignHCenter ? separator._strongColor : separator._halfColor
            }
            GradientStop {
                position: 1.0
                color: separator.horizontalAlignment === Qt.AlignRight ? separator._strongColor : separator._fadedColor
            }
        }
    }
}
