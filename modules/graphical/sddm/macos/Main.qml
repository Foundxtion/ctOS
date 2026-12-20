import QtQuick
import QtQuick.Effects
import QtQml
import "components"

// The ctOS login window, after macOS 26's: the time large at the top, the
// account low on the screen, the battery and Wi-Fi at the top right.
Rectangle {
    id: root

    width: 1440
    height: 900
    color: "black"

    // Sizes are written for a 1440 × 900 screen and scaled from there.
    readonly property real u: Math.max(0.75, Math.min(2.0, Math.min(width / 1440, height / 900)))
    readonly property bool primary: typeof primaryScreen === "undefined" || primaryScreen
    readonly property real blurAmount: Math.max(0, Math.min(1, Number(config.blur || 0)))

    // ── Accounts ────────────────────────────────────────────────────
    // SDDM lists local accounts. Network accounts (NetAuth) are not listed,
    // so "Other…" always offers a name and a password.
    property var users: []
    Instantiator {
        id: accounts
        model: userModel
        delegate: QtObject {
            required property string name
            required property string realName
            required property string icon
        }
        onObjectAdded: root.collectUsers()
        onObjectRemoved: root.collectUsers()
    }
    function collectUsers(): void {
        const out = [];
        for (let i = 0; i < accounts.count; i++) {
            const user = accounts.objectAt(i);
            if (user)
                out.push({ name: user.name, title: user.realName || user.name, picture: user.icon });
        }
        users = out;
    }

    property var sessions: []
    Instantiator {
        id: sessionList
        model: sessionModel
        delegate: QtObject {
            required property string name
        }
        onObjectAdded: root.collectSessions()
        onObjectRemoved: root.collectSessions()
    }
    function collectSessions(): void {
        const out = [];
        for (let i = 0; i < sessionList.count; i++)
            out.push(sessionList.objectAt(i)?.name ?? "");
        sessions = out;
    }
    property int session: Math.max(0, sessionModel.lastIndex)

    // "list": every account; "user": one account and its password;
    // "other": a name and a password.
    property string mode: "other"
    property int selected: -1
    readonly property var account: selected >= 0 && selected < users.length ? users[selected] : null
    property string message: ""
    property bool busy: false

    function settle(): void {
        if (users.length === 0) {
            mode = "other";
        } else if (users.length === 1 || userModel.lastIndex >= 0) {
            choose(Math.max(0, Math.min(users.length - 1, userModel.lastIndex)));
            return;
        } else {
            mode = "list";
        }
        focusField();
    }
    onUsersChanged: {
        if (selected < 0 || selected >= users.length)
            settle();
    }
    Component.onCompleted: settle()

    function choose(index: int): void {
        selected = index;
        mode = "user";
        message = "";
        focusField();
    }
    function chooseOther(): void {
        selected = -1;
        mode = "other";
        message = "";
        focusField();
    }
    function back(): void {
        message = "";
        if (users.length > 0) {
            selected = -1;
            mode = "list";
        }
    }
    function focusField(): void {
        Qt.callLater(() => {
            if (mode === "user")
                password.forceActiveFocus();
            else if (mode === "other")
                (otherName.text === "" ? otherName : otherPassword).forceActiveFocus();
        });
    }
    function login(): void {
        if (busy)
            return;
        const name = mode === "user" ? account.name : otherName.text.trim();
        const secret = mode === "user" ? password.text : otherPassword.text;
        if (name === "") {
            otherName.shake();
            return;
        }
        busy = true;
        message = "";
        sddm.login(name, secret, session);
    }

    Connections {
        target: sddm
        function onLoginFailed(): void {
            root.busy = false;
            const field = root.mode === "user" ? password : otherPassword;
            field.clear();
            field.shake();
            field.forceActiveFocus();
        }
        function onLoginSucceeded(): void {
            root.busy = false;
        }
        function onInformationMessage(text: string): void {
            root.message = text;
        }
    }

    Status {
        id: status
    }

    // ── Wallpaper ───────────────────────────────────────────────────
    Image {
        id: wallpaper
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(root.width, root.height)
        asynchronous: false
        visible: root.blurAmount === 0
    }
    MultiEffect {
        anchors.fill: parent
        visible: root.blurAmount > 0
        source: wallpaper
        blurEnabled: true
        blur: root.blurAmount
        blurMax: 64
        autoPaddingEnabled: false
    }
    // A light veil top and bottom keeps white text readable on any picture.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.22) }
            GradientStop { position: 0.32; color: Qt.rgba(0, 0, 0, 0) }
            GradientStop { position: 0.62; color: Qt.rgba(0, 0, 0, 0) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.30) }
        }
    }

    // ── Everything else, on the main screen only ────────────────────
    FocusScope {
        id: stage
        anchors.fill: parent
        visible: root.primary
        focus: true
        Keys.onEscapePressed: {
            if (sessionPicker.open || layoutPicker.open) {
                sessionPicker.close();
                layoutPicker.close();
            } else {
                root.back();
            }
        }

        // A click anywhere else closes an open menu.
        MouseArea {
            anchors.fill: parent
            onPressed: {
                sessionPicker.close();
                layoutPicker.close();
            }
        }

        Clock {
            objectName: "clock"
            u: root.u
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.075
        }

        Item {
            id: loginGroup
            objectName: "loginGroup"
            anchors.horizontalCenter: parent.horizontalCenter
            // The picture's top at three quarters of the screen, as on
            // macOS 26; a taller "Other…" form still keeps off the edge.
            y: Math.min(parent.height * 0.735, parent.height - height - 20 * root.u)
            width: Math.max(accountRow.width, single.width)
            height: root.mode === "list" ? accountRow.height : single.height

            // The accounts, and "Other…".
            Row {
                id: accountRow
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.mode === "list"
                spacing: 18 * root.u
                Repeater {
                    model: root.users
                    UserTile {
                        required property int index
                        required property var modelData
                        u: root.u
                        name: modelData.title
                        picture: modelData.picture
                        onChosen: root.choose(index)
                    }
                }
                UserTile {
                    u: root.u
                    name: "Other…"
                    other: true
                    onChosen: root.chooseOther()
                }
            }

            // One account, or "Other…", with its fields.
            Column {
                id: single
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.mode !== "list"
                spacing: 8 * root.u

                Avatar {
                    anchors.horizontalCenter: parent.horizontalCenter
                    size: 48 * root.u
                    source: root.account ? root.account.picture : ""
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.account ? root.account.title : "Other…"
                    color: "white"
                    font.family: "Inter"
                    font.pixelSize: Math.round(14 * root.u)
                    font.weight: Font.DemiBold
                    style: Text.Raised
                    styleColor: Qt.rgba(0, 0, 0, 0.3)
                }
                Item { width: 1; height: 4 * root.u }

                Field {
                    id: otherName
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.mode === "other"
                    u: root.u
                    placeholder: "Name"
                    showArrow: false
                    KeyNavigation.tab: otherPassword
                    onAccepted: otherPassword.forceActiveFocus()
                }
                Field {
                    id: otherPassword
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.mode === "other"
                    u: root.u
                    placeholder: "Password"
                    secret: true
                    KeyNavigation.backtab: otherName
                    onAccepted: root.login()
                }
                Field {
                    id: password
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.mode === "user"
                    u: root.u
                    placeholder: "Enter Password"
                    secret: true
                    onAccepted: root.login()
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 300 * root.u
                    visible: root.message !== ""
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: root.message
                    color: "white"
                    font.family: "Inter"
                    font.pixelSize: Math.round(12 * root.u)
                }

                RoundButton {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.users.length > 0
                    topPadding: 10 * root.u
                    u: root.u
                    diameter: 24 * root.u
                    icon: "xmark"
                    label: "Cancel"
                    onClicked: root.back()
                }
            }
        }

        // ── Session, bottom left ──────────────────────────────────
        Picker {
            id: sessionPicker
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.margins: 24 * root.u
            visible: root.sessions.length > 1
            u: root.u
            label: root.sessions[root.session] ?? ""
            options: root.sessions
            current: root.session
            onPicked: index => root.session = index
        }

        // ── The menu bar's right end: input source, Wi-Fi, battery ──
        Row {
            id: menuBar
            objectName: "menuBar"
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.rightMargin: 10 * root.u
            height: Math.round(37 * root.u)
            spacing: 2 * root.u

            Picker {
                id: layoutPicker
                readonly property var layouts: typeof keyboard !== "undefined" ? keyboard.layouts : []
                anchors.verticalCenter: parent.verticalCenter
                visible: layouts.length > 1
                flat: true
                upward: false
                u: root.u
                height: 24 * root.u
                label: layouts.length > keyboard.currentLayout ? layouts[keyboard.currentLayout].shortName.toUpperCase() : ""
                options: Array.from(layouts, l => l.longName)
                current: typeof keyboard !== "undefined" ? keyboard.currentLayout : 0
                onPicked: index => keyboard.currentLayout = index
            }
            Item {
                objectName: "wifi"
                anchors.verticalCenter: parent.verticalCenter
                visible: status.hasWifi
                width: 34 * root.u
                height: 24 * root.u
                Glyph {
                    anchors.centerIn: parent
                    name: status.wifiIcon
                    size: 18 * root.u
                }
            }
            Item {
                objectName: "battery"
                anchors.verticalCenter: parent.verticalCenter
                visible: status.hasBattery
                width: battery.width + 14 * root.u
                height: 24 * root.u
                BatteryGlyph {
                    id: battery
                    anchors.centerIn: parent
                    level: status.level
                    charging: status.charging
                    size: 12 * root.u
                }
            }
        }
    }
}
