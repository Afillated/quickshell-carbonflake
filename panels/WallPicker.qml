pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

import qs.theme
import qs.services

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
                duration: 170
                easing.type: Easing.OutQuad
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
        opacity: wallpicker.isOpen ? 1 : 0.8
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
        Rectangle {
            id: head
            color: "transparent"
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
            }
            implicitHeight: wallRec.height / 12
            Text {
                text: "Wallpaper"
                anchors {
                    verticalCenter: parent.verticalCenter
                    left: parent.left
                    leftMargin: wallpicker.fontSize * 2
                }
                font.pixelSize: wallpicker.fontSize * 1.6
                font.family: "Comfortaa"
                color: Colors.color15
            }
        }
        Rectangle {
            id: foot
            color: "transparent"
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            implicitHeight: wallRec.height / 12
            Text {
                anchors.centerIn: parent
                text: wallList.count > 0 && wallList.currentIndex >= 0 ? Wallpaper.model.get(wallList.currentIndex, "fileBaseName") : ""
                font.pixelSize: wallpicker.fontSize * 1.2
                font.family: "Comfortaa"
                color: Colors.color15
            }
        }
        ListView {
            id: wallList
            anchors {
                top: head.bottom
                bottom: foot.top
                left: parent.left
                right: parent.right
            }
            orientation: ListView.Horizontal
            model: Wallpaper.model
            property real delWidth: Math.max(0, height * 1.6)
            spacing: wallpicker.fontSize
            cacheBuffer: Math.max(0, delWidth * 3)

            preferredHighlightBegin: (width - delWidth) / 2
            preferredHighlightEnd: (width + delWidth) / 2
            highlightRangeMode: ListView.StrictlyEnforceRange
            snapMode: ListView.SnapOneItem
            highlightMoveDuration: 200

            focus: wallpicker.isOpen
            Keys.onLeftPressed: decrementCurrentIndex()
            Keys.onRightPressed: incrementCurrentIndex()
            Keys.onEscapePressed: closeAnim.start()
            Keys.onReturnPressed: {
                if (count > 0) {
                    Wallpaper.setWallpaper(Wallpaper.model.get(currentIndex, "filePath"));
                    closeAnim.start();
                }
            }

            // for current wallpaper selection
            function currentWall() {
                if (count === 0 || !Wallpaper.current)
                    return;
                let idx = Wallpaper.model.indexOf("file://" + Wallpaper.current);

                if (idx >= 0) {
                    highlightMoveDuration = 0;
                    currentIndex = idx;
                    positionViewAtIndex(idx, ListView.Center);
                    highlightMoveDuration = 200;
                } else {
                    positionViewAtIndex(currentIndex, ListView.Center);
                }
            }
            Component.onCompleted: {
                Qt.callLater(currentWall);
            }

            delegate: ClippingRectangle {
                id: del
                width: wallList.delWidth
                height: wallList.height
                radius: wallpicker.recRadius
                color: "transparent"
                border {
                    width: 2
                    color: ListView.isCurrentItem ? Colors.color4 : "transparent"
                    Behavior on color {
                        ColorAnimation {
                            duration: 200
                        }
                    }
                }

                required property int index
                required property url fileUrl
                required property string filePath
                Image {
                    anchors.fill: parent
                    source: del.fileUrl
                    fillMode: Image.PreserveAspectCrop

                    asynchronous: true
                    cache: true
                    sourceSize.width: del.width
                    sourceSize.height: del.height
                }
            }
        }
    }
}
