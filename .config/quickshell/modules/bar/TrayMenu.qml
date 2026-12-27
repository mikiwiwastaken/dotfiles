import Quickshell
import QtQuick
import qs.theme

PopupWindow {
    id: menu
    property var stack: []        // opened menus, used to go back from submenus

    implicitWidth: 220
    implicitHeight: column.implicitHeight + 8
    color: "transparent"
    grabFocus: true               // click outside closes the menu

    function open(handle, item) {
        const pos = item.mapToItem(null, 0, 0)
        anchor.window = item.QsWindow.window
        // keep a gap from the bar and the right screen edge
        anchor.rect.x = Math.min(pos.x, anchor.window.width - implicitWidth - Theme.gap)
        anchor.rect.y = Theme.barHeight + Theme.gap
        stack = [handle]
        visible = true
    }

    QsMenuOpener {
        id: opener
        menu: menu.stack.length ? menu.stack[menu.stack.length - 1] : null
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.background
        border.color: Theme.muted
        radius: Theme.radius

        Column {
            id: column
            x: 4; y: 4
            width: parent.width - 8

            // back button, only inside a submenu
            Rectangle {
                visible: menu.stack.length > 1
                width: column.width
                height: 24
                radius: Theme.radius
                color: back.containsMouse ? Theme.muted : "transparent"

                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: "‹ Back"
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                }
                MouseArea {
                    id: back
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: menu.stack = menu.stack.slice(0, -1)
                }
            }

            Repeater {
                model: opener.children

                Rectangle {
                    id: row
                    required property var modelData
                    width: column.width
                    height: modelData.isSeparator ? 7 : 24
                    radius: Theme.radius
                    color: !modelData.isSeparator && modelData.enabled && mouse.containsMouse
                        ? Theme.muted : "transparent"

                    Rectangle {      // separator
                        visible: row.modelData.isSeparator
                        anchors.centerIn: parent
                        width: parent.width - 8
                        height: 1
                        color: Theme.muted
                    }

                    Text {
                        visible: !row.modelData.isSeparator
                        x: 8
                        width: parent.width - 28
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.text
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: row.modelData.enabled ? Theme.text : Theme.dim
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                    }

                    Text {           // check mark or submenu arrow
                        anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        text: row.modelData.hasChildren ? "›"
                            : row.modelData.checkState === Qt.Checked ? "✓" : ""
                        color: Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                    }

                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: !row.modelData.isSeparator && row.modelData.enabled
                        onClicked: {
                            if (row.modelData.hasChildren) {
                                menu.stack = menu.stack.concat([row.modelData])
                            } else {
                                row.modelData.triggered()
                                menu.visible = false
                            }
                        }
                    }
                }
            }
        }
    }
}
