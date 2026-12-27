pragma Singleton
import Quickshell
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root
    property bool dnd: false    // do not disturb
    property var popups: []     // shown in the screen corner
    property var held: []       // arrived during do not disturb
    // history is simply the notifications still tracked
    readonly property var history: server.trackedNotifications.values

    NotificationServer {
        id: server
        actionsSupported: true
        imageSupported: true

        onNotification: n => {
            n.tracked = true
            n.closed.connect(() => root.forget(n))
            if (root.dnd && n.urgency !== NotificationUrgency.Critical)
                root.held = [...root.held, n]
            else
                root.popups = [...root.popups, n]
            // keep at most 50
            if (root.history.length > 50) root.history[0].dismiss()
        }
    }

    function forget(n) {
        popups = popups.filter(x => x !== n)
        held = held.filter(x => x !== n)
    }

    // hide the popup but keep it in history
    function hide(n) {
        forget(n)
        if (n.transient) n.expire()     // transient ones are not stored
    }

    function toggleDnd() {
        dnd = !dnd
        if (!dnd) {                     // show the held ones
            popups = [...popups, ...held]
            held = []
        }
    }

    function clear() {
        for (const n of [...history]) n.dismiss()
    }
}
