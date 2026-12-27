import Quickshell
import QtQuick
import qs.theme

Text {
    SystemClock {
        id: clock
        precision: SystemClock.Minutes      // update once per minute
    }

    text: String.fromCodePoint(0xF0150) + " " + Qt.formatDateTime(clock.date, "HH:mm")
        + "   " + String.fromCodePoint(0xF00ED) + " " + Qt.formatDateTime(clock.date, "dd/MM")
    color: Theme.text
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
}
