import Quickshell.Services.UPower
import QtQuick
import qs.theme

Text {
    readonly property var battery: UPower.displayDevice
    readonly property int percent: Math.round((battery?.percentage ?? 0) * 100)
    readonly property bool charging: battery?.state === UPowerDeviceState.Charging

    visible: battery?.isLaptopBattery ?? false   // hidden on desktops

    // battery icon in 10% steps
    readonly property int icon: charging ? 0xF0084
        : percent >= 95 ? 0xF0079
        : 0xF007A + Math.max(0, Math.min(8, Math.floor(percent / 10) - 1))

    text: String.fromCodePoint(icon) + " " + percent + "%"
    color: percent <= 20 && !charging ? Theme.warning : Theme.text
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
}
