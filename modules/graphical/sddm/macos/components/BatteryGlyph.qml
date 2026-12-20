import QtQuick

// The battery outline with its level and, while charging, the bolt; drawn
// like the desktop's menu bar. 27 × 13 drawing units.
Item {
    id: root

    property real level: 1.0            // 0–1
    property bool charging: false
    property real size: 12              // height

    readonly property real unit: size / 13
    readonly property bool low: level <= 0.1 && !charging
    implicitWidth: outline.width
    implicitHeight: size
    width: implicitWidth
    height: implicitHeight

    Glyph {
        id: outline
        name: "battery"
        size: root.size
    }
    Rectangle {
        x: 2.3 * root.unit
        y: 2.3 * root.unit
        height: 8.4 * root.unit
        width: Math.max(2 * root.unit, 19.4 * root.unit * Math.max(0, Math.min(1, root.level)))
        radius: 1.9 * root.unit
        color: root.charging ? "#34C759" : root.low ? "#FF3B30" : "white"
    }
    Glyph {
        visible: root.charging
        x: 12 * root.unit - width / 2
        anchors.verticalCenter: parent.verticalCenter
        name: "bolt"
        size: root.size * 0.95
    }
}
