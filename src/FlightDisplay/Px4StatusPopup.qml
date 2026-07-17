import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls
import QGroundControl.Palette
import QGroundControl.ScreenTools

QGCPopupDialog {
    id:      root
    title:   qsTr("PX4 状态测试")
    buttons: Dialog.Close

    property var vehicle: QGroundControl.multiVehicleManager.activeVehicle
    property string controlLevel: vehicle && vehicle.px4Firmware ? _controlLevel(vehicle.flightMode) : "unknown"

    function _controlLevel(mode) {
        var value = mode.toLowerCase()

        // PX4 manual modes: the pilot directly controls attitude/rates.
        if (value.indexOf("manual") >= 0 || value.indexOf("acro") >= 0 ||
                value.indexOf("stabilized") >= 0 || value.indexOf("rattitude") >= 0 ||
                value.indexOf("手动") >= 0 || value.indexOf("特技") >= 0 ||
                value.indexOf("增稳") >= 0) {
            return "manual"
        }

        // PX4 assisted modes: PX4 closes altitude/position loops while the pilot commands motion.
        if (value.indexOf("altitude") >= 0 || value.indexOf("position") >= 0 ||
                value.indexOf("simple") >= 0 || value.indexOf("高度") >= 0 ||
                value.indexOf("位置") >= 0 || value.indexOf("简易") >= 0) {
            return "assisted"
        }

        // Mission/RTL/land/takeoff/hold/offboard and other PX4 modes are autonomous here.
        return vehicle ? "auto" : "unknown"
    }

    function _levelColor(level) {
        if (!vehicle || !vehicle.px4Firmware) {
            return qgcPal.colorGrey
        }
        return controlLevel === level ? qgcPal.colorGreen : qgcPal.windowShade
    }

    QGCPalette { id: qgcPal; colorGroupEnabled: root.enabled }

    ColumnLayout {
        width:   Math.min(mainWindow.width * 0.72, ScreenTools.defaultFontPixelWidth * 58)
        spacing: ScreenTools.defaultFontPixelHeight

        QGCLabel {
            Layout.fillWidth: true
            text: !vehicle ? qsTr("No active vehicle connected") :
                  !vehicle.px4Firmware ? qsTr("The active vehicle is not using PX4 firmware") :
                  qsTr("PX4 vehicle #%1 is online").arg(vehicle.id)
            color: vehicle && vehicle.px4Firmware ? qgcPal.colorGreen : qgcPal.colorOrange
            font.bold: true
        }

        GridLayout {
            columns: 2
            rowSpacing: ScreenTools.defaultFontPixelHeight * 0.5
            columnSpacing: ScreenTools.defaultFontPixelWidth * 2

            QGCLabel { text: qsTr("Flight mode") }
            QGCLabel {
                text: vehicle ? vehicle.flightMode : qsTr("N/A")
                font.bold: true
            }

            QGCLabel { text: qsTr("Armed") }
            QGCLabel { text: vehicle ? (vehicle.armed ? qsTr("Yes") : qsTr("No")) : qsTr("N/A") }

            QGCLabel { text: qsTr("Flying") }
            QGCLabel { text: vehicle ? (vehicle.flying ? qsTr("Yes") : qsTr("No")) : qsTr("N/A") }

            QGCLabel { text: qsTr("MAVLink packets") }
            QGCLabel { text: vehicle ? qsTr("RX %1 / Lost %2").arg(vehicle.messagesReceived).arg(vehicle.messagesLost) : qsTr("N/A") }
        }

        QGCLabel {
            text: qsTr("Control automation level")
            font.bold: true
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: ScreenTools.defaultFontPixelWidth

            Repeater {
                model: [
                    { level: "manual",   label: qsTr("Manual") },
                    { level: "assisted", label: qsTr("Assisted") },
                    { level: "auto",     label: qsTr("Fully automatic") }
                ]

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: ScreenTools.defaultFontPixelHeight * 3
                    radius: ScreenTools.defaultFontPixelWidth * 0.5
                    color: root._levelColor(modelData.level)
                    border.width: root.controlLevel === modelData.level ? 2 : 1
                    border.color: root.controlLevel === modelData.level ? qgcPal.text : qgcPal.colorGrey

                    QGCLabel {
                        anchors.centerIn: parent
                        text: modelData.label
                        font.bold: root.controlLevel === modelData.level
                    }
                }
            }
        }

        QGCLabel {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            color: qgcPal.colorGrey
            text: qsTr("Classification: Manual/Acro/Stabilized are manual; Altitude/Position are assisted; Mission/Return/Takeoff/Land/Hold/Offboard are fully automatic.")
        }
    }
}
