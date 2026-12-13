pragma Singleton

import Quickshell
import QtQuick

Singleton {
    signal opened(string name)

    function announce(name) {
        opened(name);
    }
}
