import QtQuick
import QtQuick.Layouts
import qs.config

Rectangle {
    id: root

    property var notification: null
    property bool transientToast: false
    property bool toastStyle: false
    property bool hovered: false
    property real swipeLimit: width

    // Horizontal offset used for swipe / exit animation. A Translate transform is
    // used instead of `x`, so parent layouts (Column, ColumnLayout, ListView) can
    // never override it or fight with it when several toasts are stacked.
    property real offset: 0
    property bool closing: false

    // Internal state for the pending close
    property string closeReason: ""
    property bool closeDismissesNotification: false

    // True once a notification has been attached to this row. Used to tell
    // "notification vanished externally" apart from "not assigned yet".
    property bool hadNotification: false

    // Last known content. The UI reads from these instead of from `notification`,
    // so the text stays visible while the row slides out after the notification
    // object has already been destroyed.
    property string shownAppName: ""
    property string shownSummary: ""
    property string shownBody: ""
    property var shownActionTexts: []

    // Both signals are emitted AFTER the exit animation has finished, so the
    // parent should remove the item only when it receives them.
    signal dismissed
    signal toastExpired

    function dismiss(animated = true) {
        root.startClose("dismiss", true, animated);
    }

    function expire(animated = true) {
        root.startClose("expire", false, animated);
    }

    function startClose(reason, dismissNotification, animated) {
        // Guard against double close (timer + click + swipe at the same time)
        if (root.closing)
            return;
        root.closing = true;
        root.closeReason = reason;
        root.closeDismissesNotification = dismissNotification;
        resetPosition.stop();
        expiryTimer.stop();

        if (animated)
            exitAnimation.start();
        else
            root.finishClose();
    }

    function finishClose() {
        if (root.closeReason === "expire") {
            root.toastExpired();
            return;
        }
        if (root.closeDismissesNotification && root.notification)
            root.notification.dismiss();
        root.dismissed();
    }

    // Copy the current notification content. Does nothing once the row is
    // closing or the notification is gone, which freezes the last known content.
    function snapshot() {
        if (root.closing || !root.notification)
            return;

        root.shownAppName = root.notification.appName || "Notification";
        root.shownSummary = root.notification.summary || "";
        root.shownBody = root.notification.body || "";

        const texts = [];
        const actions = root.notification.actions;
        for (let i = 0; i < actions.length; ++i)
            texts.push(actions[i].text);
        root.shownActionTexts = texts;
    }

    Component.onCompleted: {
        root.hadNotification = root.notification !== null;
        root.snapshot();
    }

    onNotificationChanged: {
        if (root.notification) {
            root.snapshot();
            root.hadNotification = true;
            // A replaced notification should get a fresh timeout
            if (expiryTimer.running)
                expiryTimer.restart();
        } else if (root.hadNotification && !root.closing) {
            // The notification vanished underneath us (app closed it, Discord was
            // focused, an action was invoked, DBus CloseNotification...).
            // Close the whole row instead of leaving an empty shell behind.
            root.startClose("dismiss", false, true);
        }
    }

    Connections {
        target: root.notification

        // Fired when the notification is closed externally. false = do not call
        // notification.dismiss() again, it is already closed.
        function onClosed(reason) {
            root.startClose("dismiss", false, true);
        }

        // Keep the snapshot up to date while the notification is alive
        function onAppNameChanged() {
            root.snapshot();
        }

        function onSummaryChanged() {
            root.snapshot();
        }

        function onBodyChanged() {
            root.snapshot();
        }

        function onActionsChanged() {
            root.snapshot();
        }
    }

    implicitHeight: content.implicitHeight + 18
    radius: root.toastStyle ? 14 : 10
    color: {
        if (root.toastStyle) {
            const c = root.hovered ? Colors.surface0 : Colors.base;
            return Qt.rgba(c.r, c.g, c.b, Appearance.popup);
        }
        return root.hovered ? Qt.rgba(Colors.surface1.r, Colors.surface1.g, Colors.surface1.b, 0.92) : Qt.rgba(Colors.surface0.r, Colors.surface0.g, Colors.surface0.b, 0.75);
    }
    border.width: root.toastStyle ? Appearance.borderLine : 0
    border.color: root.toastStyle && root.hovered ? Colors.mauve : Colors.surface1

    transform: Translate {
        x: root.offset
    }

    Behavior on color {
        ColorAnimation {
            duration: Appearance.fast
        }
    }

    Behavior on border.color {
        ColorAnimation {
            duration: Appearance.fast
        }
    }

    HoverHandler {
        onHoveredChanged: root.hovered = hovered
    }

    DragHandler {
        id: swipe

        target: null
        enabled: !root.closing
        xAxis.enabled: true
        yAxis.enabled: false

        onTranslationChanged: {
            if (active)
                root.offset = Math.min(root.swipeLimit, Math.max(0, translation.x));
        }

        onActiveChanged: {
            if (active) {
                // Stop the reset animation so it does not fight with a new drag
                resetPosition.stop();
                return;
            }
            if (root.closing)
                return;
            if (root.offset > root.swipeLimit * 0.35)
                root.dismiss();
            else
                resetPosition.restart();
        }
    }

    NumberAnimation {
        id: resetPosition

        target: root
        property: "offset"
        to: 0
        duration: Appearance.normal
        easing.type: Easing.OutCubic
    }

    // Exit animation lives inside the row, so each toast closes independently
    ParallelAnimation {
        id: exitAnimation

        onFinished: root.finishClose()

        NumberAnimation {
            target: root
            property: "offset"
            to: Math.max(root.width, 1)
            duration: Appearance.normal
            easing.type: Easing.InCubic
        }

        NumberAnimation {
            target: root
            property: "opacity"
            to: 0
            duration: Appearance.normal
            easing.type: Easing.InCubic
        }
    }

    Timer {
        id: expiryTimer

        interval: 5000
        running: root.transientToast && !root.hovered && !swipe.active && !root.closing
        onTriggered: root.expire()
    }

    ColumnLayout {
        id: content

        anchors {
            fill: parent
            margins: 9
        }
        spacing: 5

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                Layout.fillWidth: true
                text: root.shownAppName
                color: Colors.subtext0
                elide: Text.ElideRight
                font.family: Appearance.fontFamily
                font.pixelSize: Appearance.fontSmall
            }

            Rectangle {
                implicitWidth: 24
                implicitHeight: 24
                radius: 6
                color: closeHover.hovered ? Qt.rgba(Colors.red.r, Colors.red.g, Colors.red.b, 0.2) : "transparent"

                Behavior on color {
                    ColorAnimation {
                        duration: Appearance.fast
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "\uf00d"
                    color: closeHover.hovered ? Colors.red : Colors.subtext0
                    font.family: Appearance.fontFamily
                    font.pixelSize: Appearance.fontSmall

                    Behavior on color {
                        ColorAnimation {
                            duration: Appearance.fast
                        }
                    }
                }

                HoverHandler {
                    id: closeHover
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.dismiss()
                }
            }
        }

        Text {
            Layout.fillWidth: true
            visible: root.shownSummary !== ""
            text: root.shownSummary
            color: Colors.text
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
            maximumLineCount: 2
            elide: Text.ElideRight
            textFormat: Text.PlainText
            font.family: Appearance.fontFamily
            font.pixelSize: Appearance.fontNormal
            font.bold: true
        }

        Text {
            Layout.fillWidth: true
            visible: root.shownBody !== ""
            text: root.shownBody
            color: Colors.subtext1
            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
            maximumLineCount: root.toastStyle ? 3 : 4
            elide: Text.ElideRight
            textFormat: Text.PlainText
            font.family: Appearance.fontFamily
            font.pixelSize: Appearance.fontSmall
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            visible: root.shownActionTexts.length > 0

            Repeater {
                model: root.shownActionTexts

                delegate: Rectangle {
                    id: actionButton

                    required property int index
                    required property string modelData

                    implicitWidth: actionLabel.implicitWidth + 16
                    implicitHeight: actionLabel.implicitHeight + 8
                    radius: 6
                    color: actionHover.hovered ? Qt.rgba(Colors.mauve.r, Colors.mauve.g, Colors.mauve.b, 0.2) : "transparent"

                    Behavior on color {
                        ColorAnimation {
                            duration: Appearance.fast
                        }
                    }

                    Text {
                        id: actionLabel

                        anchors.centerIn: parent
                        text: actionButton.modelData
                        color: Colors.mauve
                        font.family: Appearance.fontFamily
                        font.pixelSize: Appearance.fontSmall
                    }

                    HoverHandler {
                        id: actionHover
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        enabled: !root.closing
                        onClicked: {
                            // Invoke the live action; the snapshot only holds labels
                            const live = root.notification ? root.notification.actions[actionButton.index] : null;
                            if (live)
                                live.invoke();
                            // invoke() already closes the notification server-side,
                            // so only play the exit animation and notify the parent.
                            root.startClose("dismiss", false, true);
                        }
                    }
                }
            }
        }
    }
}
