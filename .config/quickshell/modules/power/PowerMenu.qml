import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import qs.theme

PanelWindow {
    id: menu
    WlrLayershell.namespace: "quickshell-power"

    property int current: 0         // selected button
    property int armed: -1          // button waiting for a second press

    readonly property var actions: [
        { name: "Lock",     icon: 0xF033E, confirm: false, command: ["sh", "-c", "pidof hyprlock || hyprlock"] },
        { name: "Suspend",  icon: 0xF04B2, confirm: false,
          command: ["sh", "-c", "(pidof hyprlock || hyprlock) & sleep 1; systemctl suspend"] },
        // hyprshutdown closes apps cleanly; fall back to the plain exit dispatcher
        { name: "Logout",   icon: 0xF0343, confirm: true,
          command: ["sh", "-c", "if command -v hyprshutdown; then hyprshutdown; else hyprctl dispatch \"$1\"; fi",
                    "sh", Hyprland.usingLua ? "hl.dsp.exit()" : "exit"] },
        { name: "Reboot",   icon: 0xF0709, confirm: true,  command: ["systemctl", "reboot"] },
        { name: "Shutdown", icon: 0xF0425, confirm: true,  command: ["systemctl", "poweroff"] }
    ]

    visible: false
    onVisibleChanged: {
        const name = visible ? "powermenu" : "reset"
        Hyprland.dispatch(Hyprland.usingLua
            ? `hl.dsp.submap("${name}")`
            : `submap ${name}`)
    }
    color: "#99000000"              // dim the screen
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    function toggle() {
        if (visible) { visible = false; return }
        screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
            ?? Quickshell.screens[0]
        current = 0
        armed = -1
        visible = true
        keys.forceActiveFocus()
    }

    function select(index) {
        current = (index + actions.length) % actions.length
        armed = -1
    }

    function activate(index) {
        const action = actions[index]
        current = index
        if (action.confirm && armed !== index) { armed = index; return }
        visible = false
        Quickshell.execDetached(action.command)
    }

    // qs ipc call power toggle
    IpcHandler {
        target: "power"
        function toggle(): void { menu.toggle() }
    }

    Item {
        id: keys
        focus: true
        Keys.onEscapePressed: menu.visible = false
        Keys.onLeftPressed: menu.select(menu.current - 1)
        Keys.onRightPressed: menu.select(menu.current + 1)
        Keys.onReturnPressed: menu.activate(menu.current)
        Keys.onEnterPressed: menu.activate(menu.current)
    }

    MouseArea { anchors.fill: parent; onClicked: menu.visible = false }

    Row {
        anchors.centerIn: parent
        spacing: 12

        Repeater {
            model: menu.actions

            Rectangle {
                id: button
                required property var modelData
                required property int index
                readonly property bool selected: menu.current === index
                readonly property bool confirming: menu.armed === index

                width: 100
                height: 100
                radius: Theme.radius
                color: selected ? Theme.muted : Theme.background
                border.color: confirming ? Theme.warning : selected ? Theme.accent : Theme.muted

                Column {
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: String.fromCodePoint(button.modelData.icon)
                        color: button.confirming ? Theme.warning : Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: 32
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: button.confirming ? "Confirm?" : button.modelData.name
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onPositionChanged: if (menu.current !== button.index) menu.select(button.index)
                    onClicked: menu.activate(button.index)
                }
            }
        }
    }
}
