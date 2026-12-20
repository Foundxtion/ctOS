import QtQuick

import "root:/config"

// A round glyph button that is either on (accent) or off (CC-1).
Rectangle {
    id: root

    property bool on: false
    property string icon: ""
    property real diameter: Appearance.toggleSize
    property color onColor: Appearance.accent
    property bool enabled: true
    signal clicked

    implicitWidth: diameter
    implicitHeight: diameter
    radius: diameter / 2
    opacity: enabled ? 1 : 0.45
    color: on ? onColor : Appearance.toggleIdle
    Behavior on color {
        ColorAnimation { duration: Appearance.animNormal }
    }

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: Math.round(root.diameter * 0.56)
        color: root.on ? Appearance.textOnAccent : Appearance.textPrimary
    }
    MouseArea {
        anchors.fill: parent
        enabled: root.enabled
        onClicked: root.clicked()
    }
}
