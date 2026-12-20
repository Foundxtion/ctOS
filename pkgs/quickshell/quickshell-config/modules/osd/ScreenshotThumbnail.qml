import QtQuick
import Quickshell
import Quickshell.Wayland

import "root:/config"
import "root:/services"
import "root:/widgets"

// The floating thumbnail after a capture (SHOT-2).
PanelWindow {
    id: window

    property bool shown: false
    readonly property int margin: Appearance.shadowMargin
    readonly property int thumbWidth: 176

    WlrLayershell.namespace: "ctos-shell:screenshot"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors {
        bottom: true
        right: true
    }
    margins {
        bottom: 24 - margin
        right: 24 - margin
    }
    implicitWidth: thumbWidth + margin * 2
    implicitHeight: Math.round(thumbWidth * Math.min(1.2, picture.aspect)) + margin * 2
    color: "transparent"
    visible: shown || frame.x < window.width

    Connections {
        target: Screenshot
        function onSerialChanged(): void {
            picture.source = "";
            picture.source = "file://" + Screenshot.lastFile;
            window.shown = true;
            linger.restart();
        }
    }
    Timer {
        id: linger
        interval: 5000
        onTriggered: window.shown = false
    }

    Item {
        id: frame
        y: window.margin
        width: window.thumbWidth
        height: parent.height - window.margin * 2
        // Slides in from, and out to, the right edge.
        x: window.shown ? window.margin + drag.offset : window.width
        Behavior on x {
            enabled: !area.pressed
            NumberAnimation { duration: 260; easing.type: Easing.OutCubic }
        }

        SoftShadow {
            anchors.fill: parent
            cornerRadius: 10
        }
        Rectangle {
            anchors.fill: parent
            radius: 10
            color: "white"
        }
        Image {
            id: picture
            readonly property real aspect: status === Image.Ready && implicitWidth > 0 ? implicitHeight / implicitWidth : 0.625
            anchors.fill: parent
            anchors.margins: 2
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: window.thumbWidth * 2
            asynchronous: true
            cache: false
        }

        QtObject {
            id: drag
            property real offset: 0
        }
        MouseArea {
            id: area
            property real startX: 0
            anchors.fill: parent
            onPressed: event => startX = mapToItem(null, event.x, 0).x
            onPositionChanged: event => drag.offset = Math.max(0, mapToItem(null, event.x, 0).x - startX)
            onReleased: {
                if (drag.offset > 40) {
                    window.shown = false;
                } else if (drag.offset < 4) {
                    window.shown = false;
                    Screenshot.openLast();
                }
                drag.offset = 0;
            }
        }
    }
}
