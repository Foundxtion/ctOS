import QtQuick

// One account in the list of the login window.
Item {
    id: root

    property real u: 1
    property string name: ""
    property string picture: ""
    property bool other: false
    signal chosen

    width: 96 * u
    height: avatar.height + label.height + 8 * u

    Rectangle {
        anchors.centerIn: avatar
        width: avatar.width + 8 * root.u
        height: width
        radius: width / 2
        color: Qt.rgba(1, 1, 1, area.containsMouse ? 0.22 : 0)
        Behavior on color {
            ColorAnimation { duration: 120 }
        }
    }
    Avatar {
        id: avatar
        anchors.horizontalCenter: parent.horizontalCenter
        size: 48 * root.u
        source: root.other ? "" : root.picture
    }
    Text {
        id: label
        anchors.top: avatar.bottom
        anchors.topMargin: 8 * root.u
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        text: root.name
        color: "white"
        font.family: "Inter"
        font.pixelSize: Math.round(13 * root.u)
        font.weight: Font.DemiBold
        style: Text.Raised
        styleColor: Qt.rgba(0, 0, 0, 0.3)
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.chosen()
    }
}
