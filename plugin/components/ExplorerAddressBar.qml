import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl_desktop
import "../ExplorerPaths.js" as Paths

RowLayout {
    id: root
    property string path: Paths.root()
    property bool busy: false

    signal navigate(string path)
    signal goUp()
    signal refresh()

    function reset() {
        address.text = path
    }

    onPathChanged: reset()

    AppIconButton {
        ToolTip.text: "На уровень выше"
        text: "\uF12F"
        ToolTip.visible: hovered
        enabled: !root.busy && root.path !== "" && root.path !== Paths.root(root.path)
        onClicked: root.goUp()
    }
    AppTextInput {
        id: address
        Layout.fillWidth: true
        text: root.path
        placeholderText: "Адрес"
        onAccepted: if (!root.busy) root.navigate(text.trim())
    }
    AppIconButton {
        ToolTip.text: "Перейти по адресу"
        text: "\uF52A"
        ToolTip.visible: hovered
        enabled: !root.busy && address.text.trim() !== ""
        onClicked: root.navigate(address.text.trim())
    }
    AppIconButton {
        ToolTip.text: "Обновить"
        text: "\uF116"
        ToolTip.visible: hovered
        enabled: !root.busy
        onClicked: root.refresh()
    }
}
