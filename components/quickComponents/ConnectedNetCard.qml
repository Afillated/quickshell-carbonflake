import Quickshell
import Quickshell.Networking
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import qs.theme
import qs.services
import qs.services.types as Types

ClippingRectangle {
    id: card
    property int fontSize
    property bool wired: false
    required property var network
    color: Colors.color3
    implicitHeight: fontSize * 3
    readonly property bool needsAction: Boolean(Network.portal)
    readonly property Types.Network indicators: Types.Network {}

    function signalIcon(s) {
        if (s >= 0.8)
            return indicators.wifiStrength4;
        if (s >= 0.6)
            return indicators.wifiStrength3;
        if (s >= 0.4)
            return indicators.wifiStrength2;
        if (s >= 0.2)
            return indicators.wifiStrength1;
        return indicators.wifiAlert;
    }

    Text {
        id: icon
        anchors {
            left: parent.left
            leftMargin: 10
            verticalCenter: parent.verticalCenter
        }
        color: Colors.foreground
        font.pixelSize: card.fontSize * 1.5
        text: card.wired ? card.indicators.ethernetEnabled : card.signalIcon(card.network?.signalStrength ?? 0)
    }

    ColumnLayout {
        anchors {
            left: icon.right
            leftMargin: 10
            right: disconnect.left
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
        spacing: 0
        Text {
            Layout.fillWidth: true
            elide: Text.ElideRight
            text: card.wired ? "Ethernet" : String(card.network?.name).trim()
            color: Colors.foreground
            font.pixelSize: card.fontSize
        }
        Text {
            Layout.fillWidth: true
            elide: Text.ElideRight
            color: card.needsAction ? Colors.color14 : Colors.foreground
            font.pixelSize: card.fontSize * 0.85
            text: {
                if (Network.portal)
                    return "Sign in required";
                if (Network.limited)
                    return "No internet";
                return "Connected";
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: card.needsAction
        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: Network.openPortal()
    }

    Rectangle {
        id: disconnect
        anchors {
            right: parent.right
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }
        implicitHeight: card.fontSize * 2.5
        implicitWidth: height
        radius: height / 3
        color: discArea.containsMouse ? "#11000000" : "transparent"
        Behavior on color {
            ColorAnimation {
                duration: 200
            }
        }
        Text {
            anchors.centerIn: parent
            text: ""
            color: discArea.containsMouse ? Colors.color15 : Colors.foreground
            Behavior on color {
                ColorAnimation {
                    duration: 200
                }
            }
            font.pixelSize: card.fontSize * 1.2
        }
        MouseArea {
            id: discArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: card.network.disconnect()
        }
    }
}
