import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page
    property string cfg_tempUnit
    property alias cfg_intervalSeconds: intervalSpin.value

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
    }
}
