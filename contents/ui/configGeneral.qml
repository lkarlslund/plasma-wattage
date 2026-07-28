import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as Plasma5Support

Kirigami.FormLayout {
    id: root

    property alias cfg_batterySource: batterySelector.selectedBattery
    property alias cfg_updateInterval: updateInterval.value
    property alias cfg_decimalPlaces: decimalPlaces.value
    property alias cfg_showIcon: showIcon.checked
    property alias cfg_showDirection: showDirection.checked

    readonly property string readerPath: decodeURIComponent(
        Qt.resolvedUrl("../code/read-power").toString().replace("file://", "")
    )

    function syncBatterySelection() {
        for (let i = 0; i < batteryModel.count; ++i) {
            if (batteryModel.get(i).batteryId === batterySelector.selectedBattery) {
                batterySelector.currentIndex = i
                return
            }
        }
        batterySelector.currentIndex = 0
    }

    ListModel {
        id: batteryModel
    }

    Plasma5Support.DataSource {
        engine: "executable"
        connectedSources: [root.readerPath + " --list"]

        onNewData: function(sourceName, data) {
            batteryModel.clear()
            batteryModel.append({
                batteryId: "combined",
                label: i18n("Combined (all batteries)")
            })

            const lines = String(data.stdout || "").trim().split("\n")
            for (const line of lines) {
                const separator = line.indexOf("|")
                if (separator <= 0) {
                    continue
                }
                batteryModel.append({
                    batteryId: line.slice(0, separator),
                    label: line.slice(separator + 1)
                })
            }
            root.syncBatterySelection()
        }
    }

    QQC2.ComboBox {
        id: batterySelector

        property string selectedBattery: "combined"

        Kirigami.FormData.label: i18n("Battery:")
        Layout.fillWidth: true
        model: batteryModel
        textRole: "label"
        valueRole: "batteryId"

        onActivated: selectedBattery = currentValue
        onSelectedBatteryChanged: root.syncBatterySelection()
    }

    QQC2.SpinBox {
        id: updateInterval
        Kirigami.FormData.label: i18n("Update interval:")
        from: 500
        to: 10000
        stepSize: 500
        textFromValue: function(value) {
            return i18nc("Polling interval in seconds", "%1 s", (value / 1000).toLocaleString(Qt.locale(), "f", 1))
        }
        valueFromText: function(text) {
            return Math.round(parseFloat(text) * 1000)
        }
    }

    QQC2.SpinBox {
        id: decimalPlaces
        Kirigami.FormData.label: i18n("Decimal places:")
        from: 0
        to: 2
    }

    QQC2.CheckBox {
        id: showIcon
        Kirigami.FormData.label: i18n("Panel display:")
        text: i18n("Show status icon")
    }

    QQC2.CheckBox {
        id: showDirection
        text: i18n("Show + / − direction")
    }
}
