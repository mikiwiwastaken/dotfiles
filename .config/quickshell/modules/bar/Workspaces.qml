import Quickshell.Hyprland
import QtQuick
import qs.theme

Row {
    id: root
    spacing: Theme.spacing
    readonly property int fixedCount: 5     // number of workspaces always shown

    // 1..5, plus any existing workspace above that
    readonly property var ids: {
        const list = Array.from({ length: fixedCount }, (_, i) => i + 1)
        for (const ws of Hyprland.workspaces.values)
            if (ws.id > fixedCount) list.push(ws.id)
        return list.sort((a, b) => a - b)
    }

    Repeater {
        model: root.ids

        Rectangle {
            id: button
            required property int modelData          // workspace number
            readonly property var ws: Hyprland.workspaces.values.find(w => w.id === modelData)
            readonly property bool focused: Hyprland.focusedWorkspace?.id === modelData

            // a window here asked for attention while you were elsewhere
            readonly property bool urgent: (ws?.urgent ?? false) && !focused
            property bool blinkOn: false

            Timer {
                interval: 500
                repeat: true
                running: button.urgent
                triggeredOnStart: true
                onTriggered: button.blinkOn = !button.blinkOn
                onRunningChanged: if (!running) button.blinkOn = false
            }

            width: 18
            height: 18
            radius: Theme.radius
            // focused: blue; exists: gray; empty: transparent
            color: urgent && blinkOn ? Theme.warning
                : focused ? Theme.accent : ws ? Theme.muted : "transparent"

            Text {
                anchors.centerIn: parent
                text: button.modelData
                color: button.focused || (button.urgent && button.blinkOn) ? Theme.background : button.ws ? Theme.text : Theme.dim
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }

            MouseArea {
                anchors.fill: parent
                onClicked: Hyprland.dispatch(Hyprland.usingLua
                    ? `hl.dsp.focus({ workspace = ${button.modelData} })`
                    : `workspace ${button.modelData}`)
            }
        }
    }
}
