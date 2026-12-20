import QtQuick

import "root:/config"
import "root:/services"
import "root:/widgets"

// The month calendar widget of Notification Center (NOT-34).
GlassSurface {
    id: root

    property date today: new Date()
    readonly property int first: Settings.firstDayOfWeek
    // Day numbers of the six-week grid; 0 marks a cell outside the month.
    readonly property var cells: {
        const year = today.getFullYear();
        const month = today.getMonth();
        const lead = (new Date(year, month, 1).getDay() - first + 7) % 7;
        const days = new Date(year, month + 1, 0).getDate();
        const out = [];
        for (let i = 0; i < 42; i++) {
            const day = i - lead + 1;
            out.push(day >= 1 && day <= days ? day : 0);
        }
        // Drop a trailing empty week.
        return out.slice(35).some(d => d > 0) ? out : out.slice(0, 35);
    }

    width: Appearance.bannerWidth
    height: grid.y + grid.height + 14
    radius: Appearance.bannerRadius

    // NOT-34: the widget opens the calendar application.
    MouseArea {
        anchors.fill: parent
        onClicked: {
            Panels.close();
            Session.exec(Settings.calendarCommand);
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: {
            const now = new Date();
            if (now.getDate() !== root.today.getDate())
                root.today = now;
        }
    }

    Label {
        id: month
        x: 16
        y: 13
        text: Qt.locale().toString(root.today, "MMMM").toUpperCase()
        font.pixelSize: Appearance.fontSizeSmall
        font.weight: Font.Bold
        color: Appearance.red
    }

    Grid {
        id: grid
        x: 12
        y: month.y + month.height + 8
        columns: 7
        readonly property real cell: (root.width - 24) / 7

        Repeater {
            model: 7
            Label {
                required property int index
                width: grid.cell
                horizontalAlignment: Text.AlignHCenter
                text: Qt.locale().dayName((index + root.first) % 7, Locale.NarrowFormat).toUpperCase()
                font.pixelSize: Appearance.fontSizeSmall
                font.weight: Font.DemiBold
                color: Appearance.textSecondary
            }
        }
        Repeater {
            model: root.cells
            Item {
                required property int modelData
                readonly property bool current: modelData === root.today.getDate()
                width: grid.cell
                height: 28
                Rectangle {
                    anchors.centerIn: parent
                    visible: parent.current
                    width: 24
                    height: 24
                    radius: 12
                    color: Appearance.accent
                }
                Label {
                    anchors.centerIn: parent
                    visible: parent.modelData > 0
                    text: parent.modelData
                    font.weight: parent.current ? Font.Bold : Font.Normal
                    color: parent.current ? Appearance.textOnAccent : Appearance.textPrimary
                    font.features: { "tnum": 1 }
                }
            }
        }
    }
}
