// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica
import "data/silicatheme.js" as SilicaTheme

TestCase {
    name: "Singletons"

    // harbour-counter and harbour-wordle read Theme from a JavaScript library
    function test_themeInJavaScriptLibrary() {
        verify(Theme.paddingSmall > 0)
        compare(SilicaTheme.paddingSmall(), Theme.paddingSmall)
    }

    // harbour-plotter saves the plot into StandardPaths.documents
    function test_standardPaths() {
        verify(StandardPaths.home.length > 0)
        verify(StandardPaths.documents.indexOf(StandardPaths.home) === 0)
        verify(StandardPaths.cache.length > 0)
        verify(StandardPaths.data.length > 0)
    }
}
