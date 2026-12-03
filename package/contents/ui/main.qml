/*
 * CPU & GPU Temperature: two stacked readings in the panel.
 * The numbers come from contents/tools/temps.sh (kernel hwmon sensors + nvidia-smi);
 * a line is hidden when that sensor isn't present.
 */
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    property string cpu: ""
    property string gpu: ""
    readonly property bool hasCpu: cpu !== ""
    readonly property bool hasGpu: gpu !== ""

    readonly property string unit: Plasmoid.configuration.tempUnit
    readonly property bool fahrenheit: unit === "fahrenheit"
        || (unit !== "celsius" && Qt.locale().measurementSystem === Locale.ImperialUSSystem)
    function show(c) { return (fahrenheit ? Math.round(c * 9 / 5 + 32) : c) + "°"; }

    // Thresholds are in °C regardless of the display unit (the sensors report °C).
    // Above warnCelsius the reading turns the theme's warning colour, above critCelsius its error colour.
    function tempColor(c) {
        if (c === "") return Kirigami.Theme.textColor;
        const t = Number(c);
        if (t > Plasmoid.configuration.critCelsius) return Kirigami.Theme.negativeTextColor;
        if (t > Plasmoid.configuration.warnCelsius) return Kirigami.Theme.neutralTextColor;
        return Kirigami.Theme.textColor;
    }

    readonly property string script: decodeURIComponent(Qt.resolvedUrl("../tools/temps.sh").toString().replace(/^file:\/\//, ""))
    function shellQuote(s) { return "'" + s.replace(/'/g, "'\\''") + "'"; }

    Plasma5Support.DataSource {
        id: exec
        engine: "executable"
        connectedSources: []
        onNewData: function(source, data) {
            exec.disconnectSource(source);
            const out = (data["stdout"] || "");
            const cpu = /cpu=(-?\d+)/.exec(out), gpu = /gpu=(-?\d+)/.exec(out);
            root.cpu = cpu ? cpu[1] : "";
            root.gpu = gpu ? gpu[1] : "";
        }
    }

    Timer {
        interval: Math.max(1, Plasmoid.configuration.intervalSeconds) * 1000
        running: true; repeat: true; triggeredOnStart: true
        onTriggered: exec.connectSource("sh " + root.shellQuote(root.script))
    }

    toolTipMainText: "Temperatures"
    toolTipSubText: (hasCpu ? "CPU " + show(cpu) : "No CPU sensor found") + (hasGpu ? "\nGPU " + show(gpu) : "")

    preferredRepresentation: compactRepresentation
    compactRepresentation: Item {
        implicitWidth: Math.max(cpuLabel.implicitWidth, root.hasGpu ? gpuLabel.implicitWidth : 0) + 34
        Column {
            anchors.centerIn: parent
            PlasmaComponents.Label {
                id: cpuLabel
                anchors.horizontalCenter: parent.horizontalCenter
                text: "CPU " + (root.hasCpu ? root.show(root.cpu) : "--")
                color: root.tempColor(root.cpu)
            }
            PlasmaComponents.Label {
                id: gpuLabel
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.hasGpu
                text: "GPU " + root.show(root.gpu)
                color: root.tempColor(root.gpu)
            }
        }
    }
    fullRepresentation: Row {
        padding: 10
        spacing: 16
        PlasmaComponents.Label {
            text: "CPU " + (root.hasCpu ? root.show(root.cpu) : "--")
            color: root.tempColor(root.cpu)
        }
        PlasmaComponents.Label {
            visible: root.hasGpu
            text: "GPU " + root.show(root.gpu)
            color: root.tempColor(root.gpu)
        }
    }
}
