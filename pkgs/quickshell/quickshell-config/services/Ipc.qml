import QtQuick
import Quickshell
import Quickshell.Io

import "root:/config"
import "root:/services"

// The IPC interface (SPEC.md section 12). Instantiated once by shell.qml.
Scope {
    IpcHandler {
        target: "volume"
        function up(): void { Audio.step(1); Feedback.show("volume"); feedback.restart(); }
        function down(): void { Audio.step(-1); Feedback.show("volume"); feedback.restart(); }
        function mute(): void { Audio.toggleMute(); Feedback.show("volume"); }
        function micMute(): void { Audio.toggleInputMute(); Feedback.show("mic"); }
        function set(percent: int): void { Audio.setVolumePercent(percent); Feedback.show("volume"); }
    }
    // SND-2: after the volume is applied, so it is heard at the new level.
    Timer {
        id: feedback
        interval: 40
        onTriggered: {
            if (Settings.volumeFeedback && Audio.volumePercent > 0)
                Sounds.play("volume");
        }
    }

    IpcHandler {
        target: "brightness"
        function up(): void { Brightness.nudge(Settings.brightnessStep); Feedback.show("brightness"); }
        function down(): void { Brightness.nudge(-Settings.brightnessStep); Feedback.show("brightness"); }
        function set(percent: int): void { Brightness.setPercent(percent); Feedback.show("brightness"); }
    }

    IpcHandler {
        target: "osd"
        function volume(): void { Feedback.show("volume"); }
        function brightness(): void { Feedback.show("brightness"); }
    }

    IpcHandler {
        target: "media"
        function playPause(): void { Media.playPause(); }
        function next(): void { Media.next(); }
        function previous(): void { Media.previous(); }
    }

    IpcHandler {
        target: "screenshot"
        function full(): void { Screenshot.capture("full"); }
        function region(): void { Screenshot.capture("region"); }
        function window(): void { Screenshot.capture("window"); }
    }

    IpcHandler {
        target: "notifications"
        function toggle(): void { Notifications.toggleCenter(); }
        function clear(): void { Notifications.clearAll(); }
        function dnd(): void { Notifications.toggleDnd(); }
        function dndOn(): void { Notifications.setDnd(true); }
        function dndOff(): void { Notifications.setDnd(false); }
        function count(): int { return Notifications.count; }
    }

    IpcHandler {
        target: "controlcenter"
        function toggle(): void { Panels.toggle("controlcenter", ""); }
    }

    IpcHandler {
        target: "panel"
        function open(name: string): void { Panels.show(name, ""); }
        function close(): void { Panels.close(); }
    }

    IpcHandler {
        target: "airdrop"
        function toggle(): void { AirDrop.toggle(); }
        function off(): void { AirDrop.setMode("off"); }
        function contacts(): void { AirDrop.setMode("contacts"); }
        function everyone(): void { AirDrop.setMode("everyone"); }
    }

    IpcHandler {
        target: "sound"
        function play(name: string): void { Sounds.play(name); }
    }

    IpcHandler {
        target: "appearance"
        function dark(): void { Settings.appearance = "dark"; }
        function light(): void { Settings.appearance = "light"; }
        function toggle(): void { Settings.appearance = Settings.appearance === "light" ? "dark" : "light"; }
    }
}
