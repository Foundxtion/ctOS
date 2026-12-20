import QtQuick

import "root:/config"
import "root:/services"
import "root:/widgets"

// The notifications of one application in Notification Center (NOT-32): a
// single card, a stack, or the stack expanded under a header.
Column {
    id: root

    required property var group
    property bool expanded: false

    readonly property var entries: group.entries
    readonly property bool stacked: entries.length > 1 && !expanded

    width: Appearance.bannerWidth
    spacing: Appearance.bannerGap

    Item {
        visible: root.entries.length > 1 && root.expanded
        width: parent.width
        height: 24

        Label {
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            text: root.group.app
            font.pixelSize: 15
            font.weight: Font.Bold
            color: Wallpaper.barForeground
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Pill {
                text: "Show less"
                onClicked: root.expanded = false
            }
            Pill {
                icon: "xmark"
                onClicked: Notifications.clearApp(root.group.app)
            }
        }
    }

    Item {
        visible: root.stacked
        width: parent.width
        height: front.height + 16

        // The two receding edges of a stack.
        Repeater {
            model: Math.min(2, root.entries.length - 1)
            GlassSurface {
                required property int index
                readonly property real inset: (index + 1) * 0.04 * parent.width
                x: inset
                y: front.height - height + (index + 1) * 8
                z: -index - 1
                width: parent.width - inset * 2
                height: 40
                radius: Appearance.bannerRadius
                opacity: 0.75 - index * 0.25
                shadow: false
            }
        }
        NotificationCard {
            id: front
            entry: root.entries[0]
            showActions: false
            onActivated: root.expanded = true
            onClosed: Notifications.clearApp(root.group.app)
        }
    }

    Repeater {
        model: root.stacked ? [] : root.entries
        NotificationCard {
            required property var modelData
            entry: modelData
            onActivated: {
                Panels.close();
                entry.activate();
            }
            onClosed: entry.dismiss()
        }
    }

    component Pill: Rectangle {
        id: pill
        property string text: ""
        property string icon: ""
        signal clicked
        width: icon !== "" ? 24 : label.implicitWidth + 20
        height: 24
        radius: 12
        color: area.pressed ? Qt.rgba(0.35, 0.35, 0.37, 0.75) : Qt.rgba(0.22, 0.22, 0.24, 0.62)
        border.width: 1
        border.color: Appearance.glassEdge
        Label {
            id: label
            anchors.centerIn: parent
            visible: pill.text !== ""
            text: pill.text
            font.pixelSize: Appearance.fontSizeSmall
            font.weight: Font.Medium
            color: Qt.rgba(1, 1, 1, 0.92)
        }
        Icon {
            anchors.centerIn: parent
            visible: pill.icon !== ""
            name: pill.icon
            size: 10
            color: Qt.rgba(1, 1, 1, 0.92)
        }
        MouseArea {
            id: area
            anchors.fill: parent
            onClicked: pill.clicked()
        }
    }
}
