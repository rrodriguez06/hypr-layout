import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

// Couche logique non-visuelle : modèle des layouts + appels au CLI `hypr-layout` + IPC.
Item {
    id: root
    property var pluginApi: null

    // Script EMBARQUÉ dans le plugin (autonome) — appelé via python3, sans dépendance PATH.
    readonly property string script: Qt.resolvedUrl("scripts/hypr-layout").toString().replace("file://", "")
    function argv(extra) { return ["python3", root.script].concat(extra) }

    // Modèle consommé par la NListView du Panel.
    property ListModel layoutsModel: ListModel {}

    // --- list (capture stdout) ---
    Process {
        id: listProc
        stdout: StdioCollector {
            onStreamFinished: {
                root.layoutsModel.clear()
                const lines = (this.text || "").split("\n")
                for (let i = 0; i < lines.length; i++) {
                    const name = lines[i].trim()
                    if (name.length > 0 && name !== "(aucun)")
                        root.layoutsModel.append({ "name": name })
                }
            }
        }
        onExited: code => { if (code !== 0) Logger.w("HyprLayout", "list exited " + code) }
    }

    function refresh() {
        listProc.command = root.argv(["list"])
        listProc.running = true
    }

    // Re-list peu après une action mutante (les ecritures JSON sont asynchrones).
    Timer { id: refreshTimer; interval: 300; onTriggered: root.refresh() }

    // --- actions ---
    function loadLayout(name, replace) {
        if (!name)
            return
        const extra = ["load", name]
        if (replace)
            extra.push("--replace")
        Quickshell.execDetached(root.argv(extra))
    }

    function saveLayout(name) {
        const n = (name || "").trim()
        if (n.length === 0)
            return
        Quickshell.execDetached(root.argv(["save", n]))
        refreshTimer.restart()
    }

    function deleteLayout(name) {
        if (!name)
            return
        Quickshell.execDetached(root.argv(["delete", name]))
        refreshTimer.restart()
    }

    function cleanAll() {
        Quickshell.execDetached(root.argv(["clean"]))
    }

    Component.onCompleted: root.refresh()

    // --- IPC : qs -c noctalia-shell ipc call plugin:hypr-layout <fn> [arg] ---
    IpcHandler {
        target: "plugin:hypr-layout"
        function togglePanel() {
            if (root.pluginApi)
                root.pluginApi.withCurrentScreen(s => root.pluginApi.togglePanel(s))
        }
        function refresh() { root.refresh() }
        function load(name: string) { root.loadLayout(name, false) }
        function loadReplace(name: string) { root.loadLayout(name, true) }
        function save(name: string) { root.saveLayout(name) }
        function clean() { root.cleanAll() }
    }
}
