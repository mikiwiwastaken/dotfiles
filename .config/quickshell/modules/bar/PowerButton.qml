import Quickshell
import QtQuick
import qs.theme

Text {
    text: String.fromCodePoint(0xF0425)
    color: Theme.accent
    font.family: Theme.fontFamily
    font.pixelSize: 14

    MouseArea {
        anchors.fill: parent
        onClicked: Quickshell.execDetached(["qs", "ipc", "call", "power", "toggle"])
    }
}
