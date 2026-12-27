import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications
import QtQuick
import qs.services
import qs.theme

PanelWindow {
    WlrLayershell.namespace: "quickshell-notifications"
    anchors { top: true; right: true }
    margins { top: 8; right: 8 }
    implicitHeight: 560
    implicitWidth: 340
    color: "transparent"
    // stay mapped: showing or hiding this window would close open menus
    mask: Region { item: column }    // no input area when there are no toasts

    // qs ipc call dnd toggle
    IpcHandler {
        target: "dnd"
        function toggle(): void { Notifs.toggleDnd() }
    }

    Column {
        id: column
        width: parent.width
        spacing: 8

        Repeater {
            // ScriptModel keeps existing cards, so their timers do not restart
            model: ScriptModel { values: Notifs.popups.slice(-4) }

            NotificationCard {
                id: card
                required property var modelData
                notif: modelData
                width: column.width

                Timer {
                    interval: card.modelData.urgency === NotificationUrgency.Critical ? 15000 : 5000
                    running: true
                    onTriggered: Notifs.hide(card.modelData)
                }
            }
        }
    }
}
