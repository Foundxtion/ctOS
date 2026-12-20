import QtQuick

// The capsule text field of the login window: the placeholder and text from
// the left, a send arrow once something is typed, Caps Lock shown at the
// right end, and a shake on failure.
FocusScope {
    id: root

    property real u: 1
    property alias text: input.text
    property string placeholder: ""
    property bool secret: false
    property bool showArrow: true
    signal accepted

    function shake(): void { shaking.restart(); }
    function clear(): void { input.text = ""; }

    // macOS 26's field: about as wide as the account name, never wider.
    width: 152 * u
    height: 28 * u

    transform: Translate { id: offset }
    SequentialAnimation {
        id: shaking
        NumberAnimation { target: offset; property: "x"; to: -14 * root.u; duration: 50 }
        NumberAnimation { target: offset; property: "x"; to: 12 * root.u; duration: 70 }
        NumberAnimation { target: offset; property: "x"; to: -8 * root.u; duration: 60 }
        NumberAnimation { target: offset; property: "x"; to: 5 * root.u; duration: 60 }
        NumberAnimation { target: offset; property: "x"; to: 0; duration: 50 }
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Qt.rgba(1, 1, 1, input.activeFocus ? 0.24 : 0.18)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, input.activeFocus ? 0.45 : 0.25)
    }

    TextInput {
        id: input
        anchors.fill: parent
        leftPadding: 12 * root.u
        rightPadding: 12 * root.u + (trailing.visible ? trailing.width + 4 * root.u : 0)
        verticalAlignment: TextInput.AlignVCenter
        horizontalAlignment: TextInput.AlignLeft
        focus: true
        clip: true
        color: "white"
        selectionColor: Qt.rgba(1, 1, 1, 0.35)
        selectedTextColor: "white"
        font.family: "Inter"
        font.pixelSize: Math.round(13 * root.u)
        font.letterSpacing: root.secret && text !== "" ? 2 * root.u : 0
        echoMode: root.secret ? TextInput.Password : TextInput.Normal
        passwordCharacter: "●"
        passwordMaskDelay: 0
        onAccepted: root.accepted()
    }

    Text {
        x: input.leftPadding
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - input.leftPadding - input.rightPadding
        elide: Text.ElideRight
        visible: input.text === "" && input.preeditText === ""
        text: root.placeholder
        color: Qt.rgba(1, 1, 1, 0.62)
        font.family: "Inter"
        font.pixelSize: Math.round(13 * root.u)
    }

    Row {
        id: trailing
        anchors.right: parent.right
        anchors.rightMargin: 3 * root.u
        anchors.verticalCenter: parent.verticalCenter
        visible: capsLock.visible || arrow.visible
        spacing: 4 * root.u

        Glyph {
            id: capsLock
            anchors.verticalCenter: parent.verticalCenter
            visible: root.secret && typeof keyboard !== "undefined" && keyboard.capsLock
            name: "capslock"
            size: 13 * root.u
            opacity: 0.8
        }
        Rectangle {
            id: arrow
            anchors.verticalCenter: parent.verticalCenter
            visible: root.showArrow && input.text !== ""
            width: root.height - 6 * root.u
            height: width
            radius: width / 2
            color: send.pressed ? Qt.rgba(1, 1, 1, 0.45) : Qt.rgba(1, 1, 1, 0.30)
            Glyph {
                anchors.centerIn: parent
                name: "arrow-right"
                size: parent.height * 0.62
            }
            MouseArea {
                id: send
                anchors.fill: parent
                onClicked: root.accepted()
            }
        }
        // Caps Lock alone keeps clear of the capsule's curve.
        Item {
            visible: !arrow.visible
            width: 5 * root.u
            height: 1
        }
    }
}
