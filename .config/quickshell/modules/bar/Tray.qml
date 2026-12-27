import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick
import qs.theme

Row {
    spacing: Theme.spacing

    TrayMenu { id: trayMenu }

    Repeater {
        model: SystemTray.items

        IconImage {
            id: icon
            required property var modelData
            implicitSize: 16
            source: modelData.icon

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    const item = icon.modelData
                    // right click (or menu-only apps): open the menu
                    if (item.hasMenu && (mouse.button === Qt.RightButton || item.onlyMenu)) {
                        trayMenu.open(item.menu, icon)
                    } else {
                        item.activate()
                    }
                }
            }
        }
    }
}
