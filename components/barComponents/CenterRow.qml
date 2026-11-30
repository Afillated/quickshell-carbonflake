pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

import qs.components
import qs.panels

RowLayout {
    id: centerRow
    Layout.alignment: Qt.AlignVCenter
    spacing: Math.round(fontSize / 2)
    signal clicked
    property real fontSize
    property real barRecHeight
    property real barRecWidth
    property real barHeight
    property real barWidth
    property real screenHeight: barHeight * 20
    property var window
    property bool barPinned: true

    PinButton {
        id: button
        barPinned: centerRow.barPinned
        iconSize: Math.round(centerRow.barRecHeight * 0.55)
        implicitHeight: centerRow.barRecHeight * 0.6
        onClicks: centerRow.clicked()
    }
    Seperator {
        id: sep1
        implicitHeight: parent.barRecHeight * 0.6
    }
    HyprlandWorkspaces {
        id: hyprWS
        butSize: Math.round(centerRow.barRecHeight * 0.6)
        fontSize: centerRow.fontSize
    }
    IpcHandler {
        target: "launcher"
        function open(): void {
            launcherLoader.activeAsync = true;
        }
    }
    LazyLoader {
        id: launcherLoader
        active: false

        Launcher {
            id: launcher
            implicitHeight: centerRow.barHeight * 8
            initialHeight: centerRow.barHeight
            implicitWidth: centerRow.barWidth / 3
            fontSize: centerRow.fontSize
            anchor {
                window: centerRow.window
                rect.x: centerRow.barWidth / 2 - launcher.implicitWidth / 2
                rect.y: -centerRow.barHeight * 12
            }
            Component.onCompleted: isOpen = true
            onIsOpenChanged: {
                if (!isOpen)
                    launcherLoader.active = false;
            }
        }
    }
    IpcHandler {
        target: "wallpicker"
        function open(): void {
            pickerLoader.activeAsync = true;
        }
    }
    LazyLoader {
        id: pickerLoader
        active: false

        WallPicker {
            id: wallpicker
            implicitHeight: centerRow.barHeight * 12
            implicitWidth: centerRow.barWidth * 0.8
            recRadius: centerRow.barHeight / 3
            fontSize: centerRow.fontSize

            anchor {
                window: centerRow.window
                rect.x: centerRow.barWidth / 2 - wallpicker.implicitWidth / 2
                rect.y: centerRow.barHeight - (centerRow.screenHeight / 2) - (wallpicker.implicitHeight / 2)
            }
            Component.onCompleted: {
                isOpen = true;
                console.log(wallpicker.width / wallpicker.height);
            }
            onIsOpenChanged: {
                if (!isOpen)
                    pickerLoader.active = false;
            }
        }
    }
}
