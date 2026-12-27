import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import qs.theme

Rectangle {
    id: card
    required property var notif

    readonly property string picture: {
        if (notif?.image) return notif.image
        const icon = notif?.appIcon ?? ""
        if (icon === "") return ""
        return icon.startsWith("/") || icon.startsWith("file:") ? icon : Quickshell.iconPath(icon, true)
    }

    implicitHeight: Math.max(content.implicitHeight, image.height > 0 && image.visible ? 40 : 0) + 16
    color: Theme.background
    border.color: notif?.urgency === NotificationUrgency.Critical ? Theme.warning : Theme.border
    radius: Theme.radius

    MouseArea {
        anchors.fill: parent
        onClicked: {
            const main = card.notif.actions.find(a => a.identifier === "default")
            if (main) main.invoke()
            else card.notif.dismiss()
        }
    }

    Image {
        id: image
        x: 8; y: 8
        width: visible ? 40 : 0
        height: 40
        visible: card.picture !== ""
        source: card.picture
        sourceSize: Qt.size(80, 80)
        fillMode: Image.PreserveAspectFit
    }

    Column {
        id: content
        x: image.visible ? 56 : 10
        y: 8
        width: card.width - x - 10
        spacing: 4

        Text {
            width: parent.width - 16
            text: card.notif?.summary ?? ""
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.accent
            font.family: Theme.fontFamily
            font.pixelSize: 13
            font.bold: true
        }

        Text {
            visible: text !== ""
            width: parent.width
            text: card.notif?.body ?? ""
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: 3
            elide: Text.ElideRight
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: 12
        }

        Flow {
            width: parent.width
            spacing: 4

            Repeater {
                model: (card.notif?.actions ?? []).filter(a => a.identifier !== "default")

                Rectangle {
                    required property var modelData
                    width: label.implicitWidth + 16
                    height: 22
                    radius: Theme.radius
                    color: hover.containsMouse ? Theme.accent : Theme.muted

                    Text {
                        id: label
                        anchors.centerIn: parent
                        text: modelData.text
                        textFormat: Text.PlainText
                        color: hover.containsMouse ? Theme.background : Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }
                    MouseArea {
                        id: hover
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: modelData.invoke()
                    }
                }
            }
        }
    }

    Text {
        anchors { top: parent.top; right: parent.right; margins: 8 }
        text: "✕"
        color: Theme.dim
        font.pixelSize: 12
        MouseArea {
            anchors { fill: parent; margins: -4 }
            onClicked: card.notif.dismiss()
        }
    }
}
