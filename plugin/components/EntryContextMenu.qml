import QtQuick
import QtQuick.Layouts
import linctrl_desktop

AppPopup {
    id: root
    required property var entry
    property bool administrator: false
    property bool busy: false
    readonly property bool canChange: administrator && entry !== null
    readonly property bool canEditText: canChange && !entry.directory
    signal openEntry()
    signal showProperties()
    signal changePath(string action, string title)
    signal editText()
    signal exportFile()
    width: 240
    focus: true
    borderWidth: 1
    borderColor: Styles.currentTheme.borderColor

    contentItem: ColumnLayout {
        spacing: 4
        AppButton { Layout.fillWidth: true; text: "Открыть"; enabled: !root.busy && !!root.entry; onClicked: { root.close(); root.openEntry(); } }
        AppButton { Layout.fillWidth: true; text: "Свойства"; enabled: !root.busy && !!root.entry; onClicked: { root.close(); root.showProperties(); } }
        AppButton { Layout.fillWidth: true; text: "Экспортировать файл…"; visible: root.entry !== null && !root.entry.directory; enabled: !root.busy; onClicked: { root.close(); root.exportFile(); } }
        AppSeparator { Layout.fillWidth: true; visible: root.administrator }
        AppButton { Layout.fillWidth: true; text: "Копировать…"; visible: root.administrator; enabled: root.canChange && !root.busy; onClicked: { root.close(); root.changePath("copy", "Копирование"); } }
        AppButton { Layout.fillWidth: true; text: "Переместить…"; visible: root.administrator; enabled: root.canChange && !root.busy; onClicked: { root.close(); root.changePath("move", "Перемещение"); } }
        AppButton { Layout.fillWidth: true; text: "Удалить…"; visible: root.administrator; enabled: root.canChange && !root.busy; elementStyle: Styles.currentTheme.button.danger; onClicked: { root.close(); root.changePath("delete", "Удаление"); } }
        AppButton { Layout.fillWidth: true; text: "Изменить текст…"; visible: root.administrator; enabled: root.canEditText && !root.busy; onClicked: { root.close(); root.editText(); } }
    }
}
