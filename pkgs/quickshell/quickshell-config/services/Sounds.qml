pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

import "root:/config"
import "root:/services"

// Sound effects (SPEC.md section 10). Files are looked up by name, without
// regard to their extension, in Settings.soundsDir; a name with no file is
// silently skipped.
Singleton {
    id: root

    // name → absolute path
    property var files: ({})
    property bool listed: false
    // Asked for before the directory was listed.
    property var waiting: []

    function play(name: string): void {
        if (!listed) {
            waiting = waiting.concat([name]);
            return;
        }
        const path = files[name];
        if (path)
            playFile(path);
    }

    function playFile(path: string): void {
        if (!Settings.soundEffects || Audio.muted || path === "")
            return;
        if (Settings.dryRun)
            console.log("dry run: play", path);
        else
            Quickshell.execDetached(["pw-play", "--volume", Settings.effectsVolume.toFixed(2), path]);
    }

    Process {
        running: Settings.soundsDir !== ""
        command: ["ls", "-1", Settings.soundsDir]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = {};
                for (const line of this.text.split("\n")) {
                    const dot = line.lastIndexOf(".");
                    if (dot > 0)
                        found[line.slice(0, dot)] = Settings.soundsDir + "/" + line;
                }
                root.files = found;
                root.listed = true;
                for (const name of root.waiting)
                    root.play(name);
                root.waiting = [];
            }
        }
    }
}
