pragma Singleton
import Quickshell

import "root:/config"
import "root:/services"

// Lock, sleep and the three ways out of the session. The destructive ones
// ask first (MEN-6).
Singleton {
    // Everything that leaves or locks the session goes through here, so that
    // a dry run (CTOS_SHELL_DRY_RUN=1, used by the tests) cannot power off the
    // machine it runs on.
    function exec(command: var): void {
        if (Settings.dryRun)
            console.log("dry run:", command.join(" "));
        else
            Quickshell.execDetached(command);
    }

    function openSpotlight(): void { exec(Settings.spotlightCommand); }
    function lock(): void { exec(Settings.lockCommand); }
    function sleep(): void { exec(["systemctl", "suspend"]); }

    function restart(): void {
        Alerts.ask({
            icon: "power",
            title: "Are you sure you want to restart your computer now?",
            message: "If you do nothing, the computer will restart automatically in %1 seconds.",
            confirm: "Restart",
            countdown: 60,
            action: () => exec(["systemctl", "reboot"])
        });
    }
    function shutDown(): void {
        Alerts.ask({
            icon: "power",
            title: "Are you sure you want to shut down your computer now?",
            message: "If you do nothing, the computer will shut down automatically in %1 seconds.",
            confirm: "Shut Down",
            countdown: 60,
            action: () => exec(["systemctl", "poweroff"])
        });
    }
    function logOut(): void {
        Alerts.ask({
            icon: "person",
            title: "Are you sure you want to quit all applications and log out now?",
            message: "If you do nothing, you will be logged out automatically in %1 seconds.",
            confirm: "Log Out",
            countdown: 60,
            action: () => Hypr.exit()
        });
    }
}
