pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

import "root:/config"

// AirDrop (SPEC.md section 11), driven through the omdrop command line. The
// shell never touches the radio itself: `omdrop on` reaches the root helper
// through polkit, and `status`/`probe` need no privilege.
Singleton {
    id: root

    readonly property bool available: Settings.airdropDir !== ""
    readonly property string omdrop: Settings.airdropDir + "/bin/omdrop"
    readonly property string helper: Settings.airdropDir + "/bin/omdrop-discoverable"

    // From `omdrop status --json`.
    property bool visible: false
    property bool receiving: false
    property int remaining: -1          // seconds left in the window, -1 unknown
    property string visibility: "everyone"
    property string deviceName: ""
    property string downloadDir: ""
    // From `omdrop-discoverable probe --json`: why the radio cannot start.
    property string blockedReason: ""
    property bool hardware: true
    // The last failure `omdrop on` reported, verbatim.
    property string lastError: ""
    property bool starting: false
    property bool stopping: false

    readonly property bool on: visible || receiving
    readonly property bool busy: starting || stopping
    // AIR-3.
    readonly property string state: !available ? "unavailable"
        : starting ? "starting"
        : on ? (visibility === "contacts" ? "contacts" : "everyone")
        : blockedReason !== "" ? "blocked" : "off"
    readonly property bool visibleInBar: on || starting
    readonly property string statusText: {
        switch (state) {
        case "unavailable": return "Not Available";
        case "starting": return "Turning On…";
        case "contacts": return "Contacts Only";
        case "everyone": return "Everyone";
        }
        return "Off";
    }
    readonly property string remainingText: {
        if (!on || remaining < 0)
            return "";
        const minutes = Math.ceil(remaining / 60);
        return minutes <= 1 ? "Less than a minute left" : minutes + " minutes left";
    }

    // The panel asks for faster polling while it is open.
    property int watchers: 0
    function watch(): void {
        watchers += 1;
        refresh();
        if (available)
            probe.running = true;
    }
    function unwatch(): void { watchers = Math.max(0, watchers - 1); }

    function refresh(): void {
        if (available && !status.running)
            status.running = true;
    }
    function toggle(): void {
        if (on || starting)
            setMode("off");
        else
            setMode(visibility);
    }
    // "off" | "contacts" | "everyone". Turning on opens a ten minute window
    // (AIR-6); choosing the other mode while on restarts it in that mode.
    function setMode(mode: string): void {
        if (!available || control.running)
            return;
        if (Settings.dryRun) {
            console.log("dry run: omdrop", mode);
            return;
        }
        lastError = "";
        if (mode === "off") {
            stopping = true;
            control.command = [omdrop, "off"];
        } else {
            starting = true;
            control.command = [omdrop, "on", mode === "contacts" ? "--contacts" : "--everyone", "10m"];
        }
        control.running = true;
    }

    Process {
        id: status
        command: [root.omdrop, "status", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                let data = null;
                try {
                    data = JSON.parse(this.text);
                } catch (error) {
                    return;
                }
                root.visible = data.visible === true;
                root.receiving = data.receiving === true;
                root.remaining = typeof data.remaining === "number" ? data.remaining : -1;
                root.visibility = data.visibility === "contacts" ? "contacts" : "everyone";
                root.deviceName = data.name ?? "";
                root.downloadDir = data.dir ?? "";
            }
        }
    }
    Process {
        id: probe
        command: [root.helper, "probe", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(this.text);
                    root.hardware = data.hardware !== false;
                    root.blockedReason = (data.missing ?? []).map(m => m.say).join(" ");
                } catch (error) {
                    root.blockedReason = "";
                }
            }
        }
    }
    Process {
        id: control
        stderr: StdioCollector {
            id: controlErrors
        }
        onExited: (code, exitStatus) => {
            if (code !== 0) {
                const lines = controlErrors.text.trim().split("\n");
                root.lastError = lines[lines.length - 1] ?? "";
                probe.running = true;
            }
            root.starting = false;
            root.stopping = false;
            root.refresh();
        }
    }

    // AIR: status is polled only while it can change (section 14).
    Timer {
        interval: 2000
        running: root.available && (root.watchers > 0 || root.on || root.busy)
        repeat: true
        onTriggered: root.refresh()
    }
    Component.onCompleted: refresh()
}
