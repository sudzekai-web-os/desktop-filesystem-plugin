import QtQuick
import QtQuick.Layouts
import linctrl_desktop

ColumnLayout {
    id: root
    property string label: ""
    property var value

    spacing: 2
    Layout.fillWidth: true

    AppText { text: root.label; color: Styles.currentTheme.mutedColor }
    AppText {
        Layout.fillWidth: true
        textFormat: Text.PlainText
        text: root.value ?? "—"
        wrapMode: Text.Wrap
    }
}
