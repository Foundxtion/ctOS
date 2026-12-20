pragma Singleton
import Quickshell
import QtQuick

import "root:/config"

// Whether the menu bar should be drawn in white or in near-black (BAR-4).
// The luminance itself is measured by the bar, which owns a window to draw
// in; this only holds the result and applies the user's override.
Singleton {
    id: root

    // Mean relative luminance of the wallpaper under the bar, 0–1; negative
    // until measured.
    property real luminance: -1

    readonly property bool lightForeground: {
        if (Settings.barForeground === "light")
            return true;
        if (Settings.barForeground === "dark")
            return false;
        if (Settings.barStyle === "translucent")
            return Appearance.dark;
        return luminance < 0 || luminance < 0.6;
    }
    readonly property color barForeground: lightForeground ? Qt.rgba(1, 1, 1, 0.96) : Qt.rgba(0, 0, 0, 0.86)
    readonly property color barForegroundDim: lightForeground ? Qt.rgba(1, 1, 1, 0.42) : Qt.rgba(0, 0, 0, 0.36)
    readonly property color barHighlight: lightForeground ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.14)
}
