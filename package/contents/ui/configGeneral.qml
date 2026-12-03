import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page
    property string cfg_tempUnit
    property alias cfg_intervalSeconds: intervalSpin.value
    property alias cfg_warnCelsius: warnSpin.value
    property alias cfg_critCelsius: critSpin.value

    Kirigami.FormLayout {
        QQC2.ComboBox {
            Kirigami.FormData.label: "Temperature:"
            model: [
                { text: "Automatic (from your locale)", value: "auto" },
                { text: "Celsius (°C)", value: "celsius" },
                { text: "Fahrenheit (°F)", value: "fahrenheit" }
            ]
            textRole: "text"
            valueRole: "value"
            Component.onCompleted: currentIndex = Math.max(0, indexOfValue(page.cfg_tempUnit))
            onActivated: page.cfg_tempUnit = currentValue
        }
        QQC2.SpinBox {
            id: intervalSpin
            Kirigami.FormData.label: "Update every (seconds):"
            from: 1
            to: 60
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Colours" }
        QQC2.SpinBox {
            id: warnSpin
            Kirigami.FormData.label: "Warning colour above (°C):"
            from: 0
            to: 150
        }
        QQC2.SpinBox {
            id: critSpin
            Kirigami.FormData.label: "Critical colour above (°C):"
            from: 0
            to: 150
        }
        QQC2.Label {
            text: "Uses your colour scheme's warning and error colours (yellow and red in Breeze). Thresholds are in °C even when the widget shows °F."
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }
    }
}
