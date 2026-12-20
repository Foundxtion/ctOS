import QtQuick

import "root:/config"

// The material of menus, panels, banners and the OSD: a tint the compositor
// blurs behind, a lit inner edge, a dark hairline and a shadow.
Item {
    id: root

    property real radius: Appearance.panelRadius
    property color tint: Appearance.glass
    property bool shadow: true
    default property alias content: body.data

    SoftShadow {
        anchors.fill: parent
        visible: root.shadow
        cornerRadius: root.radius
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        radius: root.radius + 1
        color: "transparent"
        border.width: 1
        border.color: Appearance.glassOuterEdge
    }

    Rectangle {
        id: body
        anchors.fill: parent
        radius: root.radius
        color: root.tint
        border.width: 1
        border.color: Appearance.glassEdge
    }
}
