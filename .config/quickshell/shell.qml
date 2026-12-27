//@ pragma UseQApplication
//@ pragma IconTheme Papirus-Dark
import Quickshell
import qs.modules.launcher
import qs.modules.notifications
import qs.modules.osd
import qs.modules.power
import qs.modules.bar   // qs = the folder containing shell.qml

ShellRoot {
    Launcher {}
    Notifications {}
    Osd {}
    PowerMenu {}

    // One bar per screen
    Variants {
        model: Quickshell.screens
        Bar {}
    }
}
