import QtQuick

import "root:/config"
import "root:/widgets"

// The battery outline with its level (ICO-3, BAR-27). 27 × 13 drawing units.
Item {
    id: root

    property real level: 1.0            // 0–1
    property bool charging: false
    property bool low: false
    property color color: Appearance.textPrimary
    property real size: 12              // height

    readonly property real unit: size / 13
    implicitWidth: outline.implicitWidth
    implicitHeight: size

    Icon {
        id: outline
        name: "battery"
        size: root.size
        color: root.color
    }
    Rectangle {
        x: 2.3 * root.unit
        y: 2.3 * root.unit
        height: 8.4 * root.unit
        width: Math.max(2 * root.unit, 19.4 * root.unit * Math.max(0, Math.min(1, root.level)))
        radius: 1.9 * root.unit
        color: root.charging ? Appearance.green : (root.low ? Appearance.red : root.color)
    }
    // The bolt is drawn twice: a larger one in the bar's tone as an outline,
    // so it also reads over the empty part, then the mark itself.
    Icon {
        visible: root.charging
        x: 12 * root.unit - width / 2
        anchors.verticalCenter: parent.verticalCenter
        name: "bolt"
        size: root.size * 1.25
        color: Qt.rgba(0, 0, 0, 0.55)
    }
    Icon {
        visible: root.charging
        x: 12 * root.unit - width / 2
        anchors.verticalCenter: parent.verticalCenter
        name: "bolt"
        size: root.size * 0.95
        color: "white"
    }
}
