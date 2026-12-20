import QtQuick

import "root:/config"
import "root:/services"
import "root:/widgets"

// Date and time (BAR-31). Ticks on the minute, or on the second when the
// format asks for seconds.
Label {
    id: root

    property date now: new Date()
    readonly property bool seconds: Settings.clockFormat.indexOf("s") !== -1

    text: Qt.locale().toString(now, Settings.clockFormat)
    color: Wallpaper.barForeground
    font.weight: Font.Medium
    font.features: { "tnum": 1 }
    elide: Text.ElideNone

    Timer {
        running: true
        repeat: true
        triggeredOnStart: true
        interval: root.seconds ? 1000 - (Date.now() % 1000) : 60000 - (Date.now() % 60000) + 50
        onTriggered: {
            root.now = new Date();
            interval = root.seconds ? 1000 : 60000 - (Date.now() % 60000) + 50;
        }
    }
}
