import Quickshell
import QtQuick
import qs.services
import qs.theme
import qs.modules.notifications

Text {
    id: button

    // bell off / bell with badge / plain bell
    text: String.fromCodePoint(Notifs.dnd ? 0xF009B : Notifs.history.length ? 0xF116B : 0xF009A)
    color: Notifs.dnd ? Theme.dim : Theme.text
    font.family: Theme.fontFamily
    font.pixelSize: 14

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) { Notifs.toggleDnd(); return }
            const win = button.QsWindow.window
            panel.anchor.window = win
            panel.anchor.rect.x = win.width - panel.implicitWidth - Theme.gap
            panel.anchor.rect.y = Theme.barHeight + Theme.gap
            panel.visible = !panel.visible
        }
    }

    PopupWindow {
        id: panel
        implicitWidth: 360
        implicitHeight: 40 + Math.max(30, Math.min(400, list.implicitHeight)) + 8
        color: "transparent"
        grabFocus: true

        Rectangle {
            anchors.fill: parent
            color: Theme.background
            border.color: Theme.muted
            radius: Theme.radius

            Text {
                x: 12; y: 12
                text: "Notifications"
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: 13
                font.bold: true
            }

            Text {
                anchors { top: parent.top; right: parent.right; margins: 12 }
                text: "Clear all"
                color: Theme.accent
                font.family: Theme.fontFamily
                font.pixelSize: 12
                MouseArea { anchors.fill: parent; onClicked: Notifs.clear() }
            }

            Text {
                visible: Notifs.history.length === 0
                anchors.horizontalCenter: parent.horizontalCenter
                y: 44
                text: "No notifications"
                color: Theme.dim
                font.family: Theme.fontFamily
                font.pixelSize: 12
            }

            Flickable {
                x: 8; y: 40
                width: parent.width - 16
                height: parent.height - 48
                contentHeight: list.implicitHeight
                clip: true

                Column {
                    id: list
                    width: parent.width
                    spacing: 6

                    Repeater {
                        // newest first
                        model: ScriptModel { values: [...Notifs.history].reverse() }

                        NotificationCard {
                            required property var modelData
                            notif: modelData
                            width: list.width
                        }
                    }
                }
            }
        }
    }
}
