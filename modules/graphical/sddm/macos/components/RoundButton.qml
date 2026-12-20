import QtQuick

// A round glass button with its label underneath: Cancel.
Column {
    id: root

    property real u: 1
    property string icon: ""
    property string label: ""
    property real diameter: 36 * u
    signal clicked

    spacing: 6 * u
    opacity: enabled ? 1 : 0.4

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.diameter
        height: root.diameter
        radius: width / 2
        color: area.pressed ? Qt.rgba(1, 1, 1, 0.40) : Qt.rgba(1, 1, 1, area.containsMouse ? 0.30 : 0.20)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.25)
        Behavior on color {
            ColorAnimation { duration: 90 }
        }
        Glyph {
            anchors.centerIn: parent
            name: root.icon
            size: root.diameter * 0.5
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            enabled: root.enabled
            onClicked: root.clicked()
        }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.label
        color: Qt.rgba(1, 1, 1, 0.88)
        font.family: "Inter"
        font.pixelSize: Math.round(11 * root.u)
        font.weight: Font.Medium
        style: Text.Raised
        styleColor: Qt.rgba(0, 0, 0, 0.25)
    }
}
