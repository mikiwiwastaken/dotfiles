import Quickshell.Services.Pipewire
import QtQuick
import qs.theme

Text {
    id: root
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink?.audio ?? null

    // Required: the node must be tracked to read and set volume
    PwObjectTracker { objects: [root.sink] }

    // Nerd Font icons (Material Design set)
    readonly property int icon: !audio || audio.muted ? 0xF0581   // muted
        : audio.volume < 0.34 ? 0xF057F                           // low
        : audio.volume < 0.67 ? 0xF0580                           // medium
        : 0xF057E                                                 // high

    text: String.fromCodePoint(icon) + " "
        + (audio ? Math.round(audio.volume * 100) + "%" : "--")
    color: audio && !audio.muted ? Theme.text : Theme.dim
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize

    MouseArea {
        anchors.fill: parent
        onClicked: if (root.audio) root.audio.muted = !root.audio.muted
        onWheel: wheel => {
            if (!root.audio || wheel.angleDelta.y === 0) return
            const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05
            root.audio.volume = Math.max(0, Math.min(1, root.audio.volume + step))
        }
    }
}
