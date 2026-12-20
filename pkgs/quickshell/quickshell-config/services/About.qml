pragma Singleton
import Quickshell

// Which informational sheet is up: "" | "about" | "shortcuts".
Singleton {
    property string sheet: ""
    function open(): void { sheet = "about"; }
    function openShortcuts(): void { sheet = "shortcuts"; }
    function close(): void { sheet = ""; }
}
