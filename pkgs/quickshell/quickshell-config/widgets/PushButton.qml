import QtQuick

import "root:/config"

// A capsule button; `prominent` is the default action, filled with the accent.
Rectangle {
    id: root

    property string text: ""
    property bool prominent: false
    property bool enabled: true
    signal clicked

    implicitWidth: label.implicitWidth + 28
    implicitHeight: 28
    radius: 8
    opacity: enabled ? 1 : 0.4
    color: prominent ? (area.pressed ? Qt.darker(Appearance.accent, 1.15) : Appearance.accent)
                     : (area.pressed ? Appearance.pressFill : Appearance.toggleIdle)

    Label {
        id: label
        anchors.centerIn: parent
        text: root.text
        font.weight: Font.Medium
        color: root.prominent ? Appearance.textOnAccent : Appearance.textPrimary
    }
    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.enabled
        onClicked: root.clicked()
    }
}
