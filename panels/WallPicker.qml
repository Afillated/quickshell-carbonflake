pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

import qs.theme

PopupWindow {
    id: wallpicker
    color: "transparent"
    property bool isOpen: false
    property real fontSize
    property real recRadius

    onIsOpenChanged: {
        if (isOpen === true) {
            visible = true;
        } else {
            visible = false;
        }
    }

    HyprlandFocusGrab {
        active: wallpicker.isOpen
        windows: [wallpicker]
        onCleared: {
            closeAnim.start();
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: wallpicker.visible
        onActivated: {
            closeAnim.start();
        }
    }
    SequentialAnimation {
        id: closeAnim
        ParallelAnimation {
            NumberAnimation {
                target: wallRec
                property: "scale"
                to: 0.8
                duration: 169
                easing.type: Easing.OutQuad
            }
            NumberAnimation {
                target: wallRec
                property: "opacity"
                to: 0.5
                duration: 120
                easing.type: Easing.OutCirc
            }
        }
        ScriptAction {
            script: {
                wallpicker.isOpen = false;
            }
        }
    }
    ClippingRectangle {
        id: wallRec
        color: Colors.transground3
        border {
            width: 2
            color: Colors.color3
        }
        anchors {
            fill: parent
        }
        scale: wallpicker.isOpen ? 1 : 0.8
        opacity: wallpicker.isOpen ? 1 : 0.5
        radius: wallpicker.recRadius
        Behavior on scale {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutQuad
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCirc
            }
        }
    }
}
