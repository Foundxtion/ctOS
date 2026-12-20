pragma Singleton
import Quickshell
import QtQuick

import "root:/config"
import "root:/services"

// The key feedback capsule's state (SPEC.md section 9): what it shows and
// whether it is up. Changes made elsewhere (another program, a hardware
// control) are noticed and shown too; changes made by the shell's own sliders
// call quiet() first (OSD-5).
Singleton {
    id: root

    property string kind: ""        // "volume" | "mic" | "brightness"
    property bool active: false

    readonly property real level: kind === "brightness" ? Brightness.percent / 100 : Audio.volume
    readonly property bool muted: kind === "mic" ? Audio.inputMuted : (kind === "volume" && Audio.muted)
    readonly property string icon: {
        if (kind === "brightness")
            return level < 0.34 ? "sun-min" : "sun";
        if (kind === "mic")
            return muted ? "mic-mute" : "mic";
        if (muted || level <= 0)
            return "speaker-mute";
        return level < 0.34 ? "speaker-1" : (level < 0.67 ? "speaker-2" : "speaker-3");
    }
    readonly property string caption: kind === "mic" ? (muted ? "Microphone Off" : "Microphone On") : ""

    // Nothing is shown while the services are still reporting their first
    // values after start.
    property bool ready: false
    property real quietUntil: 0

    function show(which: string): void {
        if (!ready || Date.now() < quietUntil)
            return;
        kind = which;
        active = true;
        hideTimer.restart();
    }
    function quiet(ms: int): void {
        quietUntil = Date.now() + (ms > 0 ? ms : 700);
        active = false;
    }

    Timer {
        id: hideTimer
        interval: Settings.osdTimeout
        onTriggered: root.active = false
    }
    Timer {
        interval: 1500
        running: true
        onTriggered: root.ready = true
    }

    Connections {
        target: Audio
        function onVolumePercentChanged(): void { root.show("volume"); }
        function onMutedChanged(): void { root.show("volume"); }
        function onInputMutedChanged(): void { root.show("mic"); }
    }
    Connections {
        target: Brightness
        function onPercentChanged(): void {
            if (Brightness.loaded)
                root.show("brightness");
        }
    }
}
