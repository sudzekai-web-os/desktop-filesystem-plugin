import QtQuick
import QtQuick.Layouts
import linctrl_desktop

AppPopup {
    id: root
    signal createEntry(bool directory)
    signal importFile()
    width: 240
    focus: true
    borderWidth: 1
    borderColor: Styles.currentTheme.borderColor
    contentItem: ColumnLayout {
        spacing: 4
        AppButton {
            Layout.fillWidth: true
            text: "Создать папку…"
            onClicked: { root.close(); root.createEntry(true); }
        }
        AppButton {
            Layout.fillWidth: true
            text: "Создать файл…"
            onClicked: { root.close(); root.createEntry(false); }
        }
        AppButton {
            Layout.fillWidth: true
            text: "Импортировать файл…"
            onClicked: { root.close(); root.importFile(); }
        }
    }
}
