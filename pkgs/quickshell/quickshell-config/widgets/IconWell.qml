import QtQuick

import "root:/config"

// The round well a row's glyph sits in; filled with the accent when the row's
// thing is on or connected.
Rectangle {
    id: root

    property bool highlighted: false
    property real diameter: Appearance.toggleSize
    default property alias content: slot.data

    implicitWidth: diameter
    implicitHeight: diameter
    radius: width / 2
    color: highlighted ? Appearance.accent : Appearance.toggleIdle
    Behavior on color {
        ColorAnimation { duration: Appearance.animNormal }
    }

    Item {
        id: slot
        anchors.fill: parent
    }
}
