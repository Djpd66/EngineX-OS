import QtQuick

Item {
    id: tile
    width: 256
    height: 104
    property string detail: "Tap to open"
    property bool running: false
    property bool minimized: false

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: tap.pressed ? "#0f5f78" : (tile.running ? "#153243" : "#222933")
        border.width: 2
        border.color: tile.running ? "#00c3e3" : "#4b5563"

        Column {
            anchors.centerIn: parent
            spacing: 6
            width: parent.width - 20
            Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: "YouTube"; font.pixelSize: 20; font.bold: true; color: "#ffffff" }
            Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: tile.detail; font.pixelSize: 15; font.bold: true; color: tile.running ? "#7ef0ff" : "#9ca3af" }
        }

        MouseArea {
            id: tap
            anchors.fill: parent
            onClicked: {
                if (!uiLoader.active) uiLoader.active = true
                else if (uiLoader.item && typeof uiLoader.item.openFromTile === "function") uiLoader.item.openFromTile()
            }
        }
    }

    Loader {
        id: uiLoader
        active: false
        asynchronous: true
        source: "file:///data/enginex/ui/mods-overlay/EngineXMods/youtube-player/BrowserUI.qml"
        onLoaded: if (item && typeof item.openFromTile === "function") item.openFromTile()
    }

    function poll() {
        var xhr = new XMLHttpRequest()
        xhr.open("GET", "http://127.0.0.1:17859/status")
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status !== 200) { tile.running = false; tile.minimized = false; tile.detail = "Helper offline"; return }
            try {
                var v = JSON.parse(xhr.responseText)
                tile.running = !!(v && v.running)
                tile.minimized = !!(v && v.minimized)
                tile.detail = tile.running ? (tile.minimized ? "▣ Minimized · tap to restore" : "Running · YouTube") : "Tap to open"
            } catch (e) { tile.detail = "Status error" }
        }
        xhr.send("")
    }

    Component.onCompleted: poll()
    onVisibleChanged: if (visible) poll()
    Timer { interval: 2500; repeat: true; running: tile.visible; onTriggered: tile.poll() }

    Component.onDestruction: {
        if (uiLoader.active) {
            var xhr = new XMLHttpRequest()
            xhr.open("POST", "http://127.0.0.1:17859/action")
            xhr.setRequestHeader("Content-Type", "application/json")
            xhr.send('{"action":"minimize"}')
        }
    }
}
