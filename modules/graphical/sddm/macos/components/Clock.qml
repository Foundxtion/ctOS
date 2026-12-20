import QtQuick

// The date and the large time at the top of the login window.
Column {
    id: root

    property real u: 1
    property date now: new Date()
    // macOS shows the time without AM/PM even where the locale uses them.
    readonly property bool twelveHour: /[aA]P|ap/.test(Qt.locale().timeFormat(Locale.ShortFormat))

    spacing: -4 * u

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        // Only the first letter: month names stay lower case where the
        // language writes them so.
        text: {
            const date = Qt.locale().toString(root.now, "dddd d MMMM");
            return date.charAt(0).toUpperCase() + date.slice(1);
        }
        color: Qt.rgba(1, 1, 1, 0.92)
        font.family: "Inter"
        font.pixelSize: Math.round(22 * root.u)
        font.weight: Font.DemiBold
        style: Text.Raised
        styleColor: Qt.rgba(0, 0, 0, 0.18)
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatTime(root.now, root.twelveHour ? "h:mm" : "HH:mm")
        color: Qt.rgba(1, 1, 1, 0.92)
        font.family: "Inter"
        font.pixelSize: Math.round(104 * root.u)
        font.weight: Font.Bold
        font.letterSpacing: -2 * root.u
        font.features: { "tnum": 1 }
        style: Text.Raised
        styleColor: Qt.rgba(0, 0, 0, 0.18)
    }
}
