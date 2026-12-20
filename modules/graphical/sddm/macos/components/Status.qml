import QtQuick
import Qt.labs.folderlistmodel

// The battery and Wi-Fi state for the login window's menu bar. The greeter
// has no services to ask, so this reads sysfs and procfs, which needs SDDM
// to run the greeter with QML_XHR_ALLOW_FILE_READ=1.
Item {
    id: root

    property bool hasBattery: false
    property real level: 1              // 0–1
    property bool charging: false

    property bool hasWifi: false
    property bool wifiOn: false
    property bool wifiConnected: false
    property int wifiBars: 3            // 1–3, while connected

    readonly property string wifiIcon: !wifiOn ? "wifi-off" : wifiConnected ? "wifi-" + wifiBars : "wifi-0"

    // False once a read is refused: nothing more is tried.
    property bool readable: true

    function read(path: string): string {
        if (!root.readable)
            return "";
        try {
            const request = new XMLHttpRequest();
            request.open("GET", "file://" + path, false);
            request.send();
            return request.responseText.trim();
        } catch (error) {
            root.readable = false;
            return "";
        }
    }

    FolderListModel {
        id: supplies
        folder: "file:///sys/class/power_supply"
        showFiles: false
        showDotAndDotDot: false
        onCountChanged: root.refresh()
    }

    function refresh(): void {
        let batteries = 0;
        let total = 0;
        let charging = false;
        for (let i = 0; i < supplies.count; i++) {
            const dir = "/sys/class/power_supply/" + supplies.get(i, "fileName");
            // Mice and headsets report a battery too, with the scope Device.
            if (read(dir + "/type") !== "Battery" || read(dir + "/scope") === "Device")
                continue;
            const capacity = parseInt(read(dir + "/capacity"));
            if (isNaN(capacity))
                continue;
            batteries++;
            total += capacity;
            charging = charging || read(dir + "/status") === "Charging";
        }
        root.hasBattery = batteries > 0;
        root.level = batteries > 0 ? Math.max(0, Math.min(1, total / batteries / 100)) : 1;
        root.charging = charging;

        // Interfaces from /proc/net/dev; Wi-Fi ones say DEVTYPE=wlan.
        let wifi = false;
        let on = false;
        let connected = false;
        let bars = 3;
        const quality = {};
        for (const line of read("/proc/net/wireless").split("\n").slice(2)) {
            const fields = line.trim().split(/\s+/);
            if (fields.length > 2)
                quality[fields[0].replace(":", "")] = parseFloat(fields[2]);
        }
        for (const line of read("/proc/net/dev").split("\n").slice(2)) {
            const name = line.split(":")[0].trim();
            if (name === "" || read("/sys/class/net/" + name + "/uevent").indexOf("DEVTYPE=wlan") === -1)
                continue;
            wifi = true;
            const up = (parseInt(read("/sys/class/net/" + name + "/flags")) & 1) === 1;
            on = on || up;
            if (up && read("/sys/class/net/" + name + "/operstate") === "up") {
                connected = true;
                // Link quality is out of 70; some drivers leave it out.
                if (quality[name] !== undefined && !isNaN(quality[name]))
                    bars = quality[name] >= 42 ? 3 : quality[name] >= 21 ? 2 : 1;
            }
        }
        root.hasWifi = wifi;
        root.wifiOn = on;
        root.wifiConnected = connected;
        root.wifiBars = bars;

        if (!root.readable)
            poll.stop();
    }

    Timer {
        id: poll
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
