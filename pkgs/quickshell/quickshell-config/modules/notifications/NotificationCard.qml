import QtQuick
import Quickshell.Widgets

import "root:/config"
import "root:/services"
import "root:/widgets"

// One notification, as a banner and as a card of Notification Center
// (NOT-11, NOT-14).
Item {
    id: root

    required property var entry
    property bool showActions: true
    // Where the card's shadow is drawn, when it should not fall on its
    // neighbours: an item that shares the coordinate space of the card's
    // parent and sits below every card.
    property Item shadowLayer: null
    readonly property bool hovered: hover.hovered
    // NOT-15: the card can be pulled to the right.
    property bool draggable: false
    readonly property bool dragging: press.drag.active
    signal activated
    signal closed
    signal dropped

    readonly property var notification: entry.notification
    readonly property string image: notification.image ?? ""
    // NOT-4: without a mark of its own, the application is shown by the
    // notification's image, which then is not repeated as a thumbnail.
    readonly property string mark: entry.icon !== "" ? entry.icon : image
    readonly property string picture: entry.icon !== "" && image !== entry.icon ? image : ""

    implicitWidth: Appearance.bannerWidth
    implicitHeight: surface.height

    SoftShadow {
        parent: root.shadowLayer
        visible: root.shadowLayer !== null
        x: root.x
        y: root.y
        width: root.width
        height: root.height
        opacity: root.opacity
        cornerRadius: Appearance.bannerRadius
    }

    GlassSurface {
        id: surface
        width: parent.width
        height: Math.max(62, content.height + 24)
        radius: Appearance.bannerRadius
        shadow: root.shadowLayer === null

        MouseArea {
            id: press
            anchors.fill: parent
            drag.target: root.draggable ? root : null
            drag.axis: Drag.XAxis
            drag.minimumX: 0
            drag.threshold: 6
            onClicked: root.activated()
            onReleased: {
                if (drag.active)
                    root.dropped();
            }
        }

        // ── Application mark ──────────────────────────────────────
        ClippingRectangle {
            id: mark
            x: 12
            y: 12
            width: 38
            height: 38
            radius: 9
            color: root.mark !== "" ? "transparent" : Appearance.toggleIdle

            Image {
                anchors.fill: parent
                visible: root.mark !== ""
                source: root.mark
                sourceSize: Qt.size(76, 76)
                fillMode: Image.PreserveAspectFit
                asynchronous: true
            }
            Icon {
                anchors.centerIn: parent
                visible: root.mark === ""
                name: "bell"
                size: 20
            }
        }

        Column {
            id: content
            anchors.left: mark.right
            anchors.leftMargin: 10
            anchors.right: thumbnail.visible ? thumbnail.left : parent.right
            anchors.rightMargin: thumbnail.visible ? 10 : 14
            y: 11
            spacing: 1

            Item {
                width: parent.width
                height: 14
                Label {
                    anchors.left: parent.left
                    anchors.right: when.left
                    anchors.rightMargin: 8
                    text: root.entry.app
                    font.pixelSize: Appearance.fontSizeSmall
                    font.weight: Font.Medium
                    color: Appearance.textSecondary
                }
                Label {
                    id: when
                    anchors.right: parent.right
                    text: Notifications.ago(root.entry.time)
                    font.pixelSize: Appearance.fontSizeSmall
                    font.weight: Font.Medium
                    color: Appearance.textSecondary
                }
            }
            Label {
                width: parent.width
                visible: text !== ""
                text: root.notification.summary
                font.weight: Font.DemiBold
                textFormat: Text.PlainText
            }
            Label {
                width: parent.width
                visible: text !== ""
                text: root.notification.body
                // NOT-1: the markup subset Qt's styled text understands.
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: 4
                lineHeight: 1.08
                linkColor: Appearance.accent
                onLinkActivated: link => Qt.openUrlExternally(link)
            }

            // NOT-14: actions other than the default one.
            Row {
                visible: root.showActions && root.entry.actions.length > 0
                topPadding: 7
                spacing: 6
                Repeater {
                    model: root.entry.actions.slice(0, 3)
                    PushButton {
                        required property var modelData
                        text: modelData.text
                        implicitHeight: 24
                        radius: 7
                        onClicked: modelData.invoke()
                    }
                }
            }
        }

        ClippingRectangle {
            id: thumbnail
            visible: root.picture !== ""
            anchors.right: parent.right
            anchors.rightMargin: 12
            y: 13
            width: 36
            height: 36
            radius: 7
            color: "transparent"
            Image {
                anchors.fill: parent
                source: thumbnail.visible ? root.picture : ""
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(72, 72)
                asynchronous: true
            }
        }
    }

    HoverHandler {
        id: hover
    }

    // The close button sits over the top-left corner and exists only while
    // the pointer is over the card.
    Rectangle {
        x: -6
        y: -6
        width: 20
        height: 20
        radius: 10
        visible: opacity > 0
        opacity: root.hovered ? 1 : 0
        color: Appearance.dark ? Qt.rgba(0.28, 0.28, 0.30, 0.96) : Qt.rgba(0.96, 0.96, 0.97, 0.98)
        border.width: 1
        border.color: Appearance.glassOuterEdge
        Behavior on opacity {
            NumberAnimation { duration: Appearance.animFast }
        }
        Icon {
            anchors.centerIn: parent
            name: "xmark"
            size: 9
            color: Appearance.textSecondary
        }
        MouseArea {
            anchors.fill: parent
            anchors.margins: -3
            onClicked: root.closed()
        }
    }
}
