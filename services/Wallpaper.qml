pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property string current: ""
    property bool autoRotate: false
    property string configuredPath: Quickshell.env("HOME") + "/Pictures/Wallpapers"

    property int intervalMinutes: 60
    property string transition: "wipe"
    property int transitionAngle: 29
    property int transitionFps: 60

    readonly property alias model: folderModel
    readonly property int count: folderModel.count
    FolderListModel {
        id: folderModel
        folder: "file://" + root.configuredPath
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.gif"]
        showDirs: false
        showDotAndDotDot: false
        sortField: FolderListModel.Name

        onStatusChanged: {
            if (status === FolderListModel.Ready && count > 0) {
                console.log("[Wallpaper] Ready with " + count + " wallpapers.");
                if (root.current === "" && configView.loadedOnce) {
                    root.pickRandom();
                }
            }
        }
    }

    property FileView configFile: FileView {
        id: configView
        property bool loadedOnce: false
        path: Qt.resolvedUrl("../theme/wallSettings.json")

        onLoaded: {
            try {
                const cfg = JSON.parse(text());
                if (cfg.path)
                    root.configuredPath = cfg.path.replace(/^~/, Quickshell.env("HOME"));
                if (cfg.autoRotate !== undefined)
                    root.autoRotate = cfg.autoRotate;
                if (cfg.intervalMinutes)
                    root.intervalMinutes = cfg.intervalMinutes;
                if (cfg.transition)
                    root.transition = cfg.transition;
                if (cfg.transitionFps)
                    root.transitionFps = cfg.transitionFps;
                if (cfg.transitionAngle)
                    root.transitionAngle = cfg.transitionAngle;

                if (cfg.current && cfg.current !== "") {
                    root.current = cfg.current;
                    root.applyToDaemonOnly(root.current);
                }
            } catch (e) {
                console.warn("[Wallpaper] JSON Error: " + e.message);
            }
            loadedOnce = true;
        }

        onLoadFailed: error => {
            console.log("[Wallpaper] No wallSettings.json found, creating default config...");
            loadedOnce = true;
            root.saveConfig();
            if (folderModel.status === FolderListModel.Ready && folderModel.count > 0) {
                root.pickRandom();
            }
        }
    }

    function saveConfig() {
        const data = {
            path: root.configuredPath,
            current: root.current,
            autoRotate: root.autoRotate,
            intervalMinutes: root.intervalMinutes,
            transition: root.transition,
            transitionFps: root.transitionFps,
            transitionAngle: root.transitionAngle
        };
        configView.setText(JSON.stringify(data, null, 2));
    }

    Component.onCompleted: {
        ensureDaemon.running = true;
    }

    Process {
        id: ensureDaemon
        command: ["sh", "-c", "pgrep -x awww-daemon >/dev/null || awww-daemon"]
    }
    function pickRandom() {
        if (folderModel.count === 0)
            return;

        let idx = Math.floor(Math.random() * folderModel.count);
        let chosenPath = folderModel.get(idx, "filePath");

        if (folderModel.count > 1 && chosenPath === root.current) {
            idx = (idx + 1) % folderModel.count;
            chosenPath = folderModel.get(idx, "filePath");
        }

        setWallpaper(chosenPath);
    }

    function applyToDaemonOnly(path: string) {
        awwwCmd.command = ["awww", "img", path, "--transition-type", root.transition, "--transition-fps", root.transitionFps.toString(), "--transition-step", root.transitionAngle.toString()];
        awwwCmd.running = true;
    }
    function setWallpaper(path: string) {
        if (!path || path === root.current)
            return;

        console.log("[Wallpaper] Changing to: " + path);
        root.current = path;

        root.saveConfig();
        applyToDaemonOnly(path);

        wallustCmd.command = ["wallust", "run", path];
        wallustCmd.running = true;
    }

    Process {
        id: awwwCmd
    }
    Process {
        id: wallustCmd
    }

    Timer {
        interval: root.intervalMinutes * 60 * 1000
        running: root.autoRotate && folderModel.count > 1
        repeat: true
        onTriggered: root.pickRandom()
    }

    IpcHandler {
        target: "wallpaper"
        function next(): void {
            root.pickRandom();
        }
        function set(path: string): void {
            root.setWallpaper(path);
        }
    }
}
