import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import qs.theme

PanelWindow {
    id: launcher
    WlrLayershell.namespace: "quickshell-launcher"

    // Change if you use another terminal (for terminal apps)
    readonly property string terminal: "kitty"

    // Launch counts, saved to a file so they survive restarts
    FileView {
        path: Quickshell.statePath("launcher-usage.json")
        blockLoading: true
        printErrors: false          // the file does not exist on first run
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: usage
            property var counts: ({})
        }
    }

    property var clips: []          // lines from "cliphist list"

    // Prefix picks the mode: "=" calculator, ">" command, ";" clipboard
    readonly property var results: {
        const text = input.text
        const rest = text.slice(1).trim()

        if (text.startsWith("=")) {
            // show the answer only if it belongs to the current input
            return rest !== "" && calcFor === rest && calcResult !== ""
                ? [{ kind: "copy", label: calcResult, icon: "" }] : []
        }
        if (text.startsWith(">"))
            return rest === "" ? [] : [{ kind: "command", label: rest, icon: "" }]
        if (text.startsWith(";")) {
            const q = rest.toLowerCase()
            return clips.filter(line => line.toLowerCase().includes(q)).slice(0, 100)
                .map(line => ({ kind: "clip", label: line.slice(line.indexOf("\t") + 1), icon: "", line: line }))
        }

        // Apps. Order: prefix match, most used, then A-Z
        const q = text.trim().toLowerCase()
        const rank = a => a.name.toLowerCase().startsWith(q) ? 0 : 1
        return [...DesktopEntries.applications.values]
            .filter(a => a.name.toLowerCase().includes(q))
            .sort((a, b) => rank(a) - rank(b)
                || (usage.counts[b.id] ?? 0) - (usage.counts[a.id] ?? 0)
                || a.name.localeCompare(b.name))
            .map(a => ({ kind: "app", label: a.name, app: a,
                icon: Quickshell.iconPath(a.icon, "application-x-executable") }))
    }

    // Calculator powered by qalc: functions, units, percentages
    property string calcResult: ""
    property string calcFor: ""
    property string calcPending: ""

    // wait until typing pauses
    Timer {
        id: calcDelay
        interval: 150
        onTriggered: {
            launcher.calcPending = input.text.slice(1).trim()
            // the leading space stops "-5+3" from being read as an option
            calc.exec(["qalc", "-t", " " + launcher.calcPending])
        }
    }

    Process {
        id: calc
        stdout: StdioCollector {
            onStreamFinished: {
                launcher.calcResult = text.trim()
                launcher.calcFor = launcher.calcPending
            }
        }
    }

    Process {
        id: clipList
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: launcher.clips = text.split("\n").filter(line => line !== "")
        }
    }

    visible: false
    color: "transparent"
    // Cover the whole screen to catch clicks outside the box
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    function toggle() {
        if (visible) visible = false
        else open("")
    }

    // last pointer position in window coordinates, (-1, -1) = not seen yet
    property point lastMouse: Qt.point(-1, -1)

    function open(prefix) {
        lastMouse = Qt.point(-1, -1)
        // open on the focused screen
        screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
            ?? Quickshell.screens[0]
        input.text = prefix
        clipList.running = true
        list.currentIndex = 0
        visible = true
        input.forceActiveFocus()
    }

    function launch(item, inTerminal) {
        if (!item || item.kind === "none") return
        if (item.kind === "app") {
            const app = item.app
            const counts = Object.assign({}, usage.counts)
            counts[app.id] = (counts[app.id] ?? 0) + 1
            usage.counts = counts       // assign a new object so it gets saved
            if (app.runInTerminal)
                Quickshell.execDetached([terminal, ...app.command])
            else
                app.execute()
        } else if (item.kind === "copy") {
            Quickshell.execDetached(["wl-copy", "--", item.label])
        } else if (item.kind === "clip") {
            Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist decode | wl-copy", "sh", item.line])
        } else if (inTerminal) {
            // keep the terminal open after the command ends
            Quickshell.execDetached([terminal, "sh", "-c", item.label + "; exec \"$SHELL\""])
        } else {
            Quickshell.execDetached(["sh", "-c", item.label])
        }
        visible = false
    }

    // external trigger: qs ipc call launcher toggle
    IpcHandler {
        target: "launcher"
        function toggle(): void { launcher.toggle() }
        function clipboard(): void { launcher.open(";") }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: launcher.visible = false
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.25
        width: 480
        height: column.implicitHeight + 16
        color: Theme.background
        border.color: Theme.accent
        radius: Theme.radius

        MouseArea { anchors.fill: parent }   // clicks inside the box do not close it

        Column {
            id: column
            x: 8; y: 8
            width: parent.width - 16
            spacing: 8

            TextInput {
                id: input
                width: parent.width
                height: 28
                leftPadding: 8
                verticalAlignment: TextInput.AlignVCenter
                focus: true
                clip: true
                color: Theme.text
                selectionColor: Theme.accent
                font.family: Theme.fontFamily
                font.pixelSize: 15

                onTextChanged: {
                    list.currentIndex = 0
                    if (text.startsWith("=") && text.slice(1).trim() !== "") calcDelay.restart()
                }
                Keys.onEscapePressed: launcher.visible = false
                Keys.onUpPressed: list.decrementCurrentIndex()
                Keys.onDownPressed: list.incrementCurrentIndex()
                Keys.onReturnPressed: event => launcher.launch(launcher.results[list.currentIndex],
                    event.modifiers & Qt.ControlModifier)
                Keys.onEnterPressed: event => launcher.launch(launcher.results[list.currentIndex],
                    event.modifiers & Qt.ControlModifier)
            }

            Rectangle { width: parent.width; height: 1; color: Theme.muted }

            ListView {
                id: list
                width: parent.width
                height: Math.min(contentHeight, 320)
                clip: true
                model: launcher.results
                highlightMoveDuration: 0       // no animation

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool isImage: modelData.kind === "clip"
                        && /^\[\[ binary data .*(png|jpe?g|bmp|webp|gif)/.test(modelData.label)
                    property string thumbnail: ""
                    width: ListView.view.width
                    height: isImage ? 64 : 32
                    radius: Theme.radius
                    color: ListView.isCurrentItem ? Theme.muted : "transparent"

                    // decode image entries into a private temporary file
                    Process {
                        running: row.isImage
                        command: ["sh", "-c",
                            "umask 077; f=\"$XDG_RUNTIME_DIR/qs-clip-$1\"; printf '%s\\t' \"$1\" | cliphist decode > \"$f\" && echo \"$f\"",
                            "sh", row.isImage ? row.modelData.line.split("\t")[0] : ""]
                        stdout: StdioCollector {
                            onStreamFinished: row.thumbnail = text.trim() ? "file://" + text.trim() : ""
                        }
                    }

                    Image {
                        visible: row.isImage
                        x: 8; y: 4
                        width: parent.width - 16
                        height: parent.height - 8
                        source: row.thumbnail
                        sourceSize.height: 112
                        fillMode: Image.PreserveAspectFit
                        horizontalAlignment: Image.AlignLeft
                        cache: false
                    }

                    IconImage {
                        visible: row.modelData.icon !== ""
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        implicitSize: 20
                        source: row.modelData.icon
                    }

                    Text {
                        visible: !row.isImage
                        x: row.modelData.icon !== "" ? 36 : 8
                        width: parent.width - x - 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.label
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: row.ListView.isCurrentItem ? Theme.accent : Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        // select only when the pointer really moves, so a resting
                        // mouse does not override the arrow keys while the list scrolls
                        onPositionChanged: mouse => {
                            const pos = mapToItem(null, mouse.x, mouse.y)
                            const last = launcher.lastMouse
                            if (last.x >= 0 && (pos.x !== last.x || pos.y !== last.y))
                                list.currentIndex = row.index
                            launcher.lastMouse = pos
                        }
                        onClicked: launcher.launch(launcher.results[row.index], false)
                    }
                }
            }
        }
    }
}
