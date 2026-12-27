import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import QtQuick
import qs.theme

PanelWindow {
    id: osd
    WlrLayershell.namespace: "quickshell-osd"

    property int icon: 0xF057E
    property real value: 0          // 0..1
    property bool ready: false      // skip the initial values at startup

    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [osd.sink] }

    anchors.bottom: true
    margins.bottom: 80
    implicitWidth: 240
    implicitHeight: 40
    color: "transparent"
    property bool shown: false
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    mask: Region {}                 // clicks pass through

    function show(newIcon, newValue) {
        icon = newIcon
        value = Math.max(0, Math.min(1, newValue))
        shown = true
        hideTimer.restart()
    }

    function showVolume() {
        const audio = sink?.audio
        if (!ready || !audio) return
        show(audio.muted ? 0xF0581 : 0xF057E, audio.volume)
    }

    Timer { id: hideTimer; interval: 1500; onTriggered: osd.shown = false }
    Timer { interval: 1000; running: true; onTriggered: osd.ready = true }

    // any volume change shows the OSD
    Connections {
        target: osd.sink?.audio ?? null
        function onVolumeChanged() { osd.showVolume() }
        function onMutedChanged() { osd.showVolume() }
    }

    // brightnessctl -m prints: device,class,current,percent,max
    Process {
        id: brightness
        stdout: StdioCollector {
            onStreamFinished: {
                const percent = parseInt(text.split(",")[3])
                if (!isNaN(percent)) osd.show(0xF00E0, percent / 100)
            }
        }
    }

    // qs ipc call brightness up / down
    IpcHandler {
        target: "brightness"
        function up(): void { brightness.exec(["brightnessctl", "-m", "-c", "backlight", "set", "5%+"]) }
        function down(): void { brightness.exec(["brightnessctl", "-m", "-c", "backlight", "-n", "set", "5%-"]) }
    }

    // hide the content, not the window, so open menus stay open
    Rectangle {
        visible: osd.shown
        anchors.fill: parent
        color: Theme.background
        border.color: Theme.muted
        radius: Theme.radius

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: String.fromCodePoint(osd.icon)
            color: Theme.accent
            font.family: Theme.fontFamily
            font.pixelSize: 18
        }

        Rectangle {                 // progress track
            x: 42
            anchors.verticalCenter: parent.verticalCenter
            width: 140
            height: 6
            radius: 3
            color: Theme.muted

            Rectangle {
                width: parent.width * osd.value
                height: parent.height
                radius: parent.radius
                color: Theme.accent
            }
        }

        Text {
            anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
            text: Math.round(osd.value * 100) + "%"
            color: Theme.text
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }
    }
}
