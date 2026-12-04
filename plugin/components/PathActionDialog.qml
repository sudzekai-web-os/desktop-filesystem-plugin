import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl_desktop
import "../ExplorerPaths.js" as Paths

AppDialog {
    id: root
    width: 430
    property string serverError: ""
    property string mode: ""
    property string source: ""
    property bool directory: false
    signal submitted(string mode, var body)

    function start(action, caption, current, isDirectory, destination) {
        mode = action
        title = caption
        source = current
        directory = isDirectory
        path.text = destination || Paths.root()
        path.cursorPosition = path.length
        recursive.currentIndex = 0
        open()
    }

    ColumnLayout {
        Layout.fillWidth: true
        enabled: !root.busy
        spacing: 8
        AppText {
            Layout.fillWidth: true
            visible: root.source !== ""
            text: root.source
            wrapMode: Text.Wrap
        }
        AppTextInput {
            id: path
            Layout.fillWidth: true
            visible: root.mode !== "delete"
            placeholderText: "Путь в доступном корне"
        }
        AppComboBox { id: recursive; visible: root.mode === "delete" && root.directory; model: ["Только пустую папку", "Удалить папку с содержимым"] }
        AppText { Layout.fillWidth: true; visible: text !== ""; text: root.mode !== "delete" && !Paths.normalize(path.text.trim()) ? "Укажите путь в доступном корне" : root.serverError; wrapMode: Text.Wrap }
        RowLayout {
            Layout.alignment: Qt.AlignRight
            AppButton { text: "Отмена"; enabled: !root.busy; onClicked: root.close() }
            AppButton {
                text: root.mode === "delete" ? "Удалить" : "Выполнить"
                elementStyle: Styles.currentTheme.button.primary
                enabled: !root.busy && (root.mode === "delete" || Paths.normalize(path.text.trim()) !== "")
                onClicked: {
                    let body
                    if (root.mode === "delete")
                        body = root.directory ? { path: root.source, recursive: recursive.currentIndex === 1 } : { path: root.source }
                    else
                        body = { source: root.source, destination: Paths.normalize(path.text.trim()) }
                    root.submitted(root.mode, body)
                }
            }
        }
    }
}
