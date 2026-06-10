import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Widgets

Item {
    id: root
    property var pluginApi: null
    readonly property var mainInstance: pluginApi?.mainInstance

    // Contrat panneau noctalia
    readonly property var geometryPlaceholder: panelContainer
    readonly property bool allowAttach: true
    property real contentPreferredWidth: 440 * Style.uiScaleRatio
    property real contentPreferredHeight: 560 * Style.uiScaleRatio
    anchors.fill: parent

    onVisibleChanged: if (visible && mainInstance) mainInstance.refresh()
    Component.onCompleted: if (mainInstance) mainInstance.refresh()

    NBox {
        id: panelContainer
        anchors.fill: parent

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Style.marginL
            spacing: Style.marginM

            NHeader {
                Layout.fillWidth: true
                label: "Hypr Layout"
                description: "Sauvegarde & restaure tes dispositions de fenetres"
            }

            // --- sauver la disposition actuelle ---
            RowLayout {
                Layout.fillWidth: true
                spacing: Style.marginS

                NTextInput {
                    id: saveInput
                    Layout.fillWidth: true
                    placeholderText: "Nom du layout…"
                }
                NButton {
                    text: "Sauver"
                    icon: "device-floppy"
                    enabled: saveInput.text.trim().length > 0
                    onClicked: {
                        root.mainInstance.saveLayout(saveInput.text)
                        saveInput.text = ""
                    }
                }
            }

            // --- liste des layouts ---
            NListView {
                id: listView
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Style.marginXS
                model: root.mainInstance ? root.mainInstance.layoutsModel : null

                delegate: Rectangle {
                    id: rowDelegate
                    required property string name
                    width: ListView.view ? ListView.view.width : 0
                    implicitHeight: rowLayout.implicitHeight + Style.marginS * 2
                    radius: Style.radiusS
                    color: Color.mSurfaceVariant

                    RowLayout {
                        id: rowLayout
                        anchors.fill: parent
                        anchors.margins: Style.marginS
                        spacing: Style.marginXS

                        NText {
                            Layout.fillWidth: true
                            text: rowDelegate.name
                            pointSize: Style.fontSizeL
                            elide: Text.ElideRight
                        }
                        NButton {
                            text: "Charger"
                            fontSize: Style.fontSizeS
                            onClicked: root.mainInstance.loadLayout(rowDelegate.name, false)
                        }
                        NButton {
                            text: "Remplacer"
                            outlined: true
                            fontSize: Style.fontSizeS
                            onClicked: root.mainInstance.loadLayout(rowDelegate.name, true)
                        }
                        NIconButton {
                            icon: "trash"
                            tooltipText: "Supprimer"
                            colorFgHover: Color.mError
                            onClicked: root.mainInstance.deleteLayout(rowDelegate.name)
                        }
                    }
                }
            }

            NDivider { Layout.fillWidth: true }

            // --- fermer toutes les fenetres ---
            NButton {
                Layout.fillWidth: true
                text: "Tout fermer (clean)"
                icon: "x"
                backgroundColor: Color.mError
                textColor: Color.mOnError
                onClicked: root.mainInstance.cleanAll()
            }
        }
    }
}
