import QtQuick 2.0
import Sailfish.Silica 1.0

// As in Silica, color tints the icon and highlightColor tints it while highlighted. Silica's default color is
// palette.primaryColor; here an icon without a color is shown as the file is, also while highlighted.
HighlightImage {
    id: root
    highlightColor: root.color.a > 0 ? Theme.highlightColor : "transparent"
    fillMode: Image.PreserveAspectFit
    asynchronous: true
    // Silica theme icons have the size their name says (icon-m-* is iconSizeMedium); Nemo's theme has other
    // sizes and a large placeholder for missing icons
    sourceSize: _themeIconSize > 0 ? Qt.size(_themeIconSize, _themeIconSize) : undefined

    property real _themeIconSize: {
        var match = String(source).match(/^image:\/\/theme\/icon-(xs|s|splus|m|l|xl|launcher)-/)
        if (!match)
            return 0
        switch (match[1]) {
        case "xs":
            return Theme.iconSizeExtraSmall
        case "s":
            return Theme.iconSizeSmall
        case "splus":
            return Theme.iconSizeSmallPlus
        case "l":
            return Theme.iconSizeLarge
        case "xl":
            return Theme.iconSizeExtraLarge
        case "launcher":
            return Theme.iconSizeLauncher
        default:
            return Theme.iconSizeMedium
        }
    }
}
