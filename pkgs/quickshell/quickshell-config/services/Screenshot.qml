pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick

import "root:/config"
import "root:/services"

// Captures (SPEC.md section 13.1): write the file, copy it, play the shutter,
// and hand the thumbnail overlay something to show.
Singleton {
    id: root

    property string lastFile: ""
    // Bumped for every successful capture; the thumbnail overlay reacts to it.
    property int serial: 0
    property string pending: ""

    readonly property string script: `
        mode=$1 file=$2 output=$3
        # slurp reads predefined boxes from standard input when it is not a
        # terminal, and the shell's is a pipe that never closes: without this
        # it waits forever and never shows its selection.
        exec < /dev/null
        mkdir -p "$(dirname "$file")" || exit 1
        case $mode in
        region)
            # The selection runs in the background so that a newer capture
            # can end it (SIGTERM here); left open, it ends after a minute.
            selection=$(mktemp)
            timeout 60 slurp > "$selection" & picker=$!
            trap 'kill "$picker" 2>/dev/null; rm -f "$selection"; exit 2' TERM
            wait "$picker" || { rm -f "$selection"; exit 2; }
            geometry=$(cat "$selection"); rm -f "$selection"
            grim -g "$geometry" "$file" || exit 1 ;;
        window)
            geometry=$(hyprctl activewindow 2>/dev/null | awk '
                $1 == "at:" { split($2, at, ",") }
                $1 == "size:" { split($2, size, ",") }
                END { if (size[1] > 0) printf "%d,%d %dx%d", at[1], at[2], size[1], size[2] }')
            if [ -n "$geometry" ]; then grim -g "$geometry" "$file"; else grim \${output:+-o "$output"} "$file"; fi || exit 1 ;;
        *)
            grim \${output:+-o "$output"} "$file" || exit 1 ;;
        esac
        wl-copy --type image/png < "$file"
    `

    // A capture asked for while a selection is still open replaces it.
    property string queued: ""

    function capture(mode: string): void {
        if (proc.running) {
            queued = mode;
            proc.signal(15);
            return;
        }
        // A panel may be open (the Control Center tile): let it go first.
        Panels.close();
        pending = Settings.screenshotDir + "/Screenshot " + Qt.formatDateTime(new Date(), "yyyy-MM-dd 'at' HH.mm.ss") + ".png";
        delay.mode = mode;
        delay.restart();
    }

    Timer {
        id: delay
        property string mode: "full"
        interval: 180
        onTriggered: {
            proc.command = ["sh", "-c", root.script, "ctos-screenshot", mode, root.pending, Panels.focusedScreen()];
            proc.running = true;
        }
    }

    Process {
        id: proc
        onExited: (code, status) => {
            // 2 is a cancelled selection: no file, no sound, no thumbnail (SHOT-3).
            if (code === 0) {
                root.lastFile = root.pending;
                root.serial += 1;
                Sounds.play("screenshot");
            }
            if (root.queued !== "") {
                const mode = root.queued;
                root.queued = "";
                root.capture(mode);
            }
        }
    }

    function openLast(): void {
        if (lastFile !== "")
            Quickshell.execDetached(["xdg-open", lastFile]);
    }
}
