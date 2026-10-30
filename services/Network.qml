pragma Singleton
pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Networking
import QtQuick
import "types" as Types

Singleton {
    id: root
    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property bool wifiRFkilled: !Networking.wifiHardwareEnabled
    readonly property var connectivity: Networking.connectivity
    readonly property var wifiDevice: {
        const devModel = Networking.devices.values;
        for (let i = 0; i < devModel.length; i++) {
            if (devModel[i].type === DeviceType.Wifi)
                return devModel[i];
        }
        return null;
    }
    readonly property var ethernetDevice: {
        const devModel = Networking.devices.values;
        for (let i = 0; i < devModel.length; i++) {
            if (devModel[i].type === DeviceType.Wired && devModel[i].connected && devModel[i].network)
                return devModel[i];
        }
        return null;
    }

    readonly property bool hasEthernet: ethernetDevice !== null
    readonly property bool hasWifi: wifiDevice ? wifiDevice.connected : false
    readonly property bool wifiScanning: wifiDevice ? wifiDevice.scannerEnabled : false

    readonly property var ethernetNetwork: ethernetDevice ? ethernetDevice.network : null
    readonly property var wifiNetwork: {
        if (!wifiDevice)
            return null;
        const nets = wifiDevice.networks.values;
        for (let i = 0; i < nets.length; i++) {
            if (nets[i].connected)
                return nets[i];
        }
        return null;
    }

    readonly property var sortedNetworks: {
        if (!wifiDevice)
            return [];

        return [...wifiDevice.networks.values].filter(n => n.name !== "" && !n.connected).sort((a, b) => {
            // This ensures all "known" (Saved) networks are grouped together at the top,
            // and unknown (Available) networks are grouped below them.
            if (a.known !== b.known)
                return a.known ? -1 : 1;

            const s = Math.round(b.signalStrength * 5) - Math.round(a.signalStrength * 5);
            if (s !== 0)
                return s;
            return a.name.localeCompare(b.name);
        });
    }
    readonly property ScriptModel networkModel: ScriptModel {
        values: root.sortedNetworks
    }

    readonly property Types.Network indicators: Types.Network {}
    // conectivity status
    readonly property bool portal: connectivity === NetworkConnectivity.Portal
    readonly property bool limited: connectivity === NetworkConnectivity.Limited
    readonly property bool hasInternet: connectivity === NetworkConnectivity.Full

    readonly property string status: {
        const linked = hasEthernet || hasWifi;

        if (linked && portal)
            return indicators.captivePortal;
        if (linked && limited)
            return indicators.limitedConnection;
        if (hasEthernet)
            return indicators.ethernetEnabled;
        if (!wifiEnabled)
            return indicators.wifiOff;
        if (!hasWifi)
            return indicators.noNetwork;

        const s = wifiNetwork ? wifiNetwork.signalStrength : 0;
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
    function toggleWifi() {
        if (wifiRFkilled) {
            forceEnable();
        } else {
            Networking.wifiEnabled = !Networking.wifiEnabled;
        }
    }

    function forceEnable() {
        Quickshell.execDetached(["pkexec", "rfkill", "unblock", "wifi"]);
    }

    function setScanning(enable) {
        if (wifiDevice) {
            wifiDevice.scannerEnabled = enable;
        }
    }
    function openPortal() {
        Quickshell.execDetached(["xdg-open", "http://neverssl.com"]);
    }

    function recheckConnectivity() {
        if (Networking.canCheckConnectivity)
            Networking.checkConnectivity();
    }
}
