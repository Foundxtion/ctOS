import QtQuick

// A small text button that opens a list: the session, below the accounts,
// and the keyboard layout, flat in the menu bar.
Item {
    id: root

    property real u: 1
    property string icon: ""
    property string label: ""
    property var options: []         // strings
    property int current: 0
    property bool upward: true
    property bool flat: false        // a menu bar item: no capsule until hovered
    signal picked(int index)

    readonly property bool open: list.visible
    function close(): void { list.visible = false; }

    width: row.width + 20 * u
    height: 26 * u

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Qt.rgba(1, 1, 1, area.containsMouse || list.visible ? 0.22 : root.flat ? 0 : 0.12)
    }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6 * root.u
        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon !== ""
            name: root.icon
            size: 14 * root.u
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: "white"
            font.family: "Inter"
            font.pixelSize: Math.round(12 * root.u)
            font.weight: Font.Medium
        }
        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.options.length > 1 && !root.flat
            name: "chevron-down"
            size: 10 * root.u
            opacity: 0.8
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.options.length > 1
        onClicked: list.visible = !list.visible
    }

    Rectangle {
        id: list
        visible: false
        // A menu at the right edge opens leftwards.
        x: root.flat ? root.width - width : 0
        y: root.upward ? -height - 6 * root.u : root.height + 6 * root.u
        width: Math.max(root.width, column.width + 10 * root.u)
        height: column.height + 10 * root.u
        radius: 12 * root.u
        color: Qt.rgba(0.12, 0.12, 0.13, 0.82)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)

        Column {
            id: column
            x: 5 * root.u
            y: 5 * root.u
            Repeater {
                model: root.options
                Rectangle {
                    required property int index
                    required property string modelData
                    width: Math.max(160 * root.u, entry.implicitWidth + 36 * root.u)
                    height: 24 * root.u
                    radius: 7 * root.u
                    color: hover.containsMouse ? "#0A84FF" : "transparent"
                    Text {
                        x: 22 * root.u
                        anchors.verticalCenter: parent.verticalCenter
                        id: entry
                        text: parent.modelData
                        color: "white"
                        font.family: "Inter"
                        font.pixelSize: Math.round(13 * root.u)
                    }
                    Text {
                        x: 7 * root.u
                        anchors.verticalCenter: parent.verticalCenter
                        visible: parent.index === root.current
                        text: "✓"
                        color: "white"
                        font.pixelSize: Math.round(12 * root.u)
                    }
                    MouseArea {
                        id: hover
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            list.visible = false;
                            root.picked(parent.index);
                        }
                    }
                }
            }
        }
    }
}
