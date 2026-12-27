import Quickshell.Io
import QtQuick
import qs.theme

Text {
    id: root
    property string device: ""   // empty = no network

    // Find the interface used to reach the Internet
    Process {
        id: check
        command: ["ip", "route", "show", "default"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root.device = text.match(/dev (\S+)/)?.[1] ?? ""
        }
    }

    Timer {
        interval: 5000; running: true; repeat: true
        onTriggered: check.running = true
    }

    // offline / Wi-Fi (name starts with wl) / wired
    text: String.fromCodePoint(device === "" ? 0xF05AA
        : device.startsWith("wl") ? 0xF05A9 : 0xF0200)
    color: device === "" ? Theme.dim : Theme.text
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
}
