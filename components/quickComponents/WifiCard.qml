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
    required property var network
    property int fontSize
    color: Colors.color3

    property bool prompting: false
    property bool submitted: false

    readonly property bool busy: network?.stateChanging ?? false
    readonly property bool isPsk: [WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae].includes(network?.security)

    implicitHeight: topRow.height + (prompting ? promptRow.height + 10 : 0)
    Behavior on implicitHeight {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    readonly property Types.Network indicators: Types.Network {}
    function signalIcon(s) {
        const i = card.indicators;
        if (s >= 0.8)
            return i.wifiStrength4;
        if (s >= 0.6)
            return i.wifiStrength3;
        if (s >= 0.4)
            return i.wifiStrength2;
        if (s >= 0.2)
            return i.wifiStrength1;
        return i.wifiAlert;
    }

    function submit() {
        if (psk.text.length === 0)
            return;
        submitted = true;
        network.connectWithPsk(psk.text);
        psk.text = "";
        prompting = false;
    }

    Connections {
        target: card.network
        function onConnectionFailed(reason) {
            if (reason === ConnectionFailReason.NoSecrets) {
                card.prompting = true;
                psk.forceActiveFocus();
            }
        }
    }

    Item {
        id: topRow
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }
        height: card.fontSize * 3

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (card.busy)
                    return;
                card.submitted = false;
                card.prompting = false;
                card.network.connect();
            }
        }

        Text {
            id: sig
            anchors {
                left: parent.left
                leftMargin: 10
                verticalCenter: parent.verticalCenter
            }
            text: card.signalIcon(card.network?.signalStrength ?? 0)
            color: Colors.foreground
            font.pixelSize: card.fontSize * 1.5
        }

        ColumnLayout {
            anchors {
                left: sig.right
                leftMargin: 10
                right: forget.visible ? forget.left : parent.right
                rightMargin: 10
                verticalCenter: parent.verticalCenter
            }
            spacing: 0
            Text {
                Layout.fillWidth: true
                text: String(card.network?.name).trim()
                elide: Text.ElideRight
                color: Colors.foreground
                font.pixelSize: card.fontSize
            }
            Text {
                Layout.fillWidth: true
                elide: Text.ElideRight
                color: Colors.foreground
                font.pixelSize: card.fontSize * 0.85
                text: {
                    if (card.busy)
                        return "Connecting...";
                    if (card.network?.known)
                        return "Saved";
                    return card.isPsk ? "Secured" : "";
                }
            }
        }

        Rectangle {
            id: forget
            visible: card.network?.known ?? false
            anchors {
                right: parent.right
                rightMargin: 10
                verticalCenter: parent.verticalCenter
            }
            implicitHeight: card.fontSize * 2.5
            implicitWidth: height
            radius: height / 3
            color: forgetArea.containsMouse ? "#11000000" : "transparent"
            Text {
                anchors.centerIn: parent
                text: ""
                color: forgetArea.containsMouse ? Colors.color15 : Colors.foreground
                font.pixelSize: card.fontSize * 1.2
            }
            MouseArea {
                id: forgetArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: card.network.forget()
            }
        }
    }

    RowLayout {
        id: promptRow
        visible: card.prompting
        anchors {
            top: topRow.bottom
            left: parent.left
            right: parent.right
            margins: 10
        }
        height: card.fontSize * 2.4
        spacing: 10

        TextField {
            id: psk
            Layout.fillWidth: true
            Layout.fillHeight: true
            echoMode: TextInput.Password
            placeholderText: card.submitted ? "Wrong password, try again" : "Password"
            color: Colors.foreground
            font.pixelSize: card.fontSize
            onAccepted: card.submit()
            Keys.onEscapePressed: card.prompting = false
            background: Rectangle {
                radius: 8
                color: "#AA000000"
                border {
                    width: 2
                    color: card.submitted ? "#976363" : Colors.color13
                }
            }
        }
    }
}
