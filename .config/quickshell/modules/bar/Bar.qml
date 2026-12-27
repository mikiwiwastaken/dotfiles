import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.theme

PanelWindow {
    WlrLayershell.namespace: "quickshell-bar"
    required property var modelData   // screen passed in by Variants
    screen: modelData

    // No margins: the bar touches the top and both sides
    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight
    color: Theme.background           // paint the bar window directly

    Workspaces {
        anchors { left: parent.left; leftMargin: Theme.spacing; verticalCenter: parent.verticalCenter }
    }

    Clock {
        anchors.centerIn: parent
    }

    // Right side: a single row
    Row {
        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
        spacing: 12

        Tray    { anchors.verticalCenter: parent.verticalCenter }
        Network { anchors.verticalCenter: parent.verticalCenter }
        Volume  { anchors.verticalCenter: parent.verticalCenter }
        Battery { anchors.verticalCenter: parent.verticalCenter }
        NotifButton { anchors.verticalCenter: parent.verticalCenter }
        PowerButton { anchors.verticalCenter: parent.verticalCenter }
    }
}
