pragma Singleton
import Quickshell
import Quickshell.Services.Mpris

// The player Now Playing shows and the media keys drive: the one that is
// playing, else the first that can be controlled.
Singleton {
    id: root

    readonly property var player: {
        let fallback = null;
        for (const p of Mpris.players.values) {
            if (p.isPlaying)
                return p;
            if (fallback === null && p.canControl)
                fallback = p;
        }
        return fallback;
    }
    readonly property bool available: player !== null
    readonly property bool playing: available && player.isPlaying
    readonly property string title: available ? (player.trackTitle || player.identity || "") : ""
    readonly property string artist: available ? (player.trackArtist || "") : ""
    readonly property string artUrl: available ? (player.trackArtUrl || "") : ""

    function playPause(): void {
        if (available && player.canTogglePlaying)
            player.togglePlaying();
    }
    function next(): void {
        if (available && player.canGoNext)
            player.next();
    }
    function previous(): void {
        if (available && player.canGoPrevious)
            player.previous();
    }
}
