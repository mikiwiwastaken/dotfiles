pragma Singleton
import Quickshell
import QtQuick

Singleton {
    // Catppuccin Mocha palette
    readonly property color base: "#1e1e2e"
    readonly property color surface0: "#313244"
    readonly property color textColor: "#cdd6f4"
    readonly property color blue: "#89b4fa"

    readonly property color overlay0: "#6c7086"
    readonly property color dim: overlay0

    readonly property color red: "#f38ba8"
    readonly property color warning: red

    // Roles: modules only use these names
    readonly property color background: base
    readonly property color accent: blue
    readonly property color border: "#45475a"    // surface1, like inactive windows
    readonly property color muted: surface0
    readonly property color text: textColor

    // Sizes
    readonly property int gap: 8                  // same as gaps_out
    readonly property int spacing: 4              // gaps_in
    readonly property int radius: 4               // workspace boxes, cards, panels
    readonly property int barHeight: 24
    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 12
}
