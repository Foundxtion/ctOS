import QtQuick

import "root:/config"
import "root:/services"
import "root:/widgets"

// Workspace chips (BAR-24).
Row {
    id: root

    spacing: 3
    visible: Settings.spacesStyle !== "off" && Hypr.activeWorkspace > 0

    Repeater {
        model: Settings.spacesStyle === "current" ? [Hypr.activeWorkspace] : Hypr.workspaceCount

        Item {
            id: chip
            required property var modelData
            readonly property int number: Settings.spacesStyle === "current" ? modelData : modelData + 1
            readonly property bool current: number === Hypr.activeWorkspace
            readonly property bool used: Hypr.occupied.indexOf(number) !== -1

            width: 18
            height: Appearance.barHeight

            Rectangle {
                anchors.centerIn: parent
                width: 18
                height: 16
                radius: 4.5
                color: chip.current ? Wallpaper.barForeground : "transparent"
                border.width: chip.current ? 0 : 1
                border.color: chip.used ? Wallpaper.barForeground : Wallpaper.barForegroundDim
            }
            Label {
                anchors.centerIn: parent
                text: chip.number
                font.pixelSize: 11
                font.weight: Font.DemiBold
                // The active chip is filled, so its number takes the opposite tone.
                color: chip.current ? (Wallpaper.lightForeground ? Qt.rgba(0, 0, 0, 0.8) : Qt.rgba(1, 1, 1, 0.92))
                                    : (chip.used ? Wallpaper.barForeground : Wallpaper.barForegroundDim)
            }
            MouseArea {
                anchors.fill: parent
                onClicked: Hypr.workspace(chip.number)
                onWheel: event => Hypr.workspaceRelative(event.angleDelta.y > 0 ? -1 : 1)
            }
        }
    }
}
