import QtQuick

// Each monitor has its own PluginBarApi. Forward the global lock state from
// any live widget without tying the service to one removable screen.
QtObject {
    required property QtObject bar
    required property QtObject service
    readonly property bool locked: !!bar && bar.sessionLocked
    function sync() {
        if (service && bar) service.sessionLocked = bar.sessionLocked
    }
    onServiceChanged: sync()
    onBarChanged: sync()
    onLockedChanged: sync()
}
