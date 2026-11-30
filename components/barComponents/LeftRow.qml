pragma ComponentBehavior: Bound

import Quickshell
import QtQuick
import QtQuick.Layouts

import qs.components
import qs.panels

RowLayout {
    id: leftRow
    Layout.alignment: Qt.AlignVCenter
    spacing: Math.round(fontSize / 2)
    property real fontSize
    property real barRecHeight
    property real barRecWidth
    property real barHeight
    property real barWidth
    property var window
    property bool stayOpen: false
    property real panelRadius: barRecHeight / 3
    ClockWidget {
        id: clock
        onClick: {
            notiLoader.activeAsync = true;
            leftRow.stayOpen = true;
        }
        fontSize: parent.fontSize
        recHeight: leftRow.barRecHeight * 0.6
    }

    Seperator {
        id: sep1
        implicitHeight: nowBar.visible ? parent.barRecHeight * 0.6 : 0
        visible: implicitHeight > 0
        Behavior on implicitHeight {
            NumberAnimation {
                duration: 250
                easing.type: Easing.InQuad
            }
        }
    }

    NowPlaying {
        id: nowBar
        implicitHeight: parent.barRecHeight * 0.6
        fontSize: parent.fontSize
        maxWidth: parent.barWidth / 8
        onClick: {
            playerLoader.activeAsync = true;
            leftRow.stayOpen = true;
        }
    }
    LazyLoader {
        id: playerLoader
        active: false
        PlayerPanel {
            id: player
            implicitHeight: leftRow.barHeight * 4.5
            implicitWidth: leftRow.barWidth / 3.5
            fontSize: leftRow.fontSize
            recRadius: leftRow.panelRadius
            anchor {
                window: leftRow.window
                rect.x: 10
                rect.y: 0
            }
            Component.onCompleted: isOpen = true
            onIsOpenChanged: {
                if (!isOpen) {
                    leftRow.stayOpen = false;
                    playerLoader.active = false;
                }
            }
        }
    }
    LazyLoader {
        id: notiLoader
        active: false
        NotificationCenter {
            id: notiCenter
            implicitHeight: leftRow.barHeight * 14
            implicitWidth: leftRow.barWidth / 3.5
            fontSize: leftRow.fontSize
            recRadius: leftRow.panelRadius
            anchor {
                window: leftRow.window
                rect.x: 10
                rect.y: 0
            }
            Component.onCompleted: isOpen = true
            onIsOpenChanged: {
                if (!isOpen) {
                    leftRow.stayOpen = false;
                    notiLoader.active = false;
                }
            }
        }
    }
}
