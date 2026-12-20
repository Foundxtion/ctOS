import QtQuick
import Quickshell

import "root:/config"
import "root:/services"
import "root:/widgets"

// Notification Center (SPEC.md section 8.3): a column on the right edge,
// drawn by the popup overlay. No backdrop: cards float over the desktop.
Item {
    id: root

    property bool shown: false
    readonly property int columnWidth: Appearance.bannerWidth + 24

    Flickable {
        id: scroller
        width: root.columnWidth
        height: parent.height
        // NOT-30: slides in from the right edge.
        x: root.shown ? parent.width - width : parent.width + 20
        opacity: root.shown ? 1 : 0
        contentHeight: column.height + 24
        clip: false
        boundsBehavior: Flickable.StopAtBounds
        Behavior on x {
            NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
            NumberAnimation { duration: 180 }
        }

        Column {
            id: column
            x: 12
            y: Appearance.bannerGap
            width: Appearance.bannerWidth
            spacing: Appearance.bannerGap + 4

            // NOT-33.
            Item {
                visible: Notifications.groups.length > 1
                width: parent.width
                height: 24
                Rectangle {
                    anchors.right: parent.right
                    width: clearLabel.implicitWidth + 22
                    height: 24
                    radius: 12
                    color: clearArea.pressed ? Qt.rgba(0.35, 0.35, 0.37, 0.75) : Qt.rgba(0.22, 0.22, 0.24, 0.62)
                    border.width: 1
                    border.color: Appearance.glassEdge
                    Label {
                        id: clearLabel
                        anchors.centerIn: parent
                        text: "Clear All"
                        font.pixelSize: Appearance.fontSizeSmall
                        font.weight: Font.Medium
                        color: Qt.rgba(1, 1, 1, 0.92)
                    }
                    MouseArea {
                        id: clearArea
                        anchors.fill: parent
                        onClicked: Notifications.clearAll()
                    }
                }
            }

            Repeater {
                model: ScriptModel {
                    values: Notifications.groups
                    objectProp: "app"
                }
                NotificationGroup {
                    required property var modelData
                    group: modelData
                }
            }

            // NOT-31.
            Label {
                visible: Notifications.count === 0
                width: parent.width
                height: 44
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "No Notifications"
                font.pixelSize: 15
                font.weight: Font.DemiBold
                color: Wallpaper.barForegroundDim
            }

            // NOT-34: the date, then the calendar.
            Column {
                width: parent.width
                topPadding: 6
                leftPadding: 6
                spacing: -2
                Label {
                    text: Qt.locale().toString(calendar.today, "dddd")
                    font.pixelSize: Appearance.fontSizeDate
                    font.weight: Font.DemiBold
                    font.capitalization: Font.Capitalize
                    color: Wallpaper.barForeground
                }
                Label {
                    text: Qt.locale().toString(calendar.today, "d MMMM")
                    font.pixelSize: Appearance.fontSizeDate
                    font.weight: Font.DemiBold
                    color: Wallpaper.barForegroundDim
                }
            }
            CalendarWidget {
                id: calendar
            }
        }
    }
}
