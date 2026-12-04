import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl_desktop
import "../api"
import "../LineChanges.js" as LineChanges

AppDialog {
    id: root
    property var webClient: null
    width: 820
    height: 620
    title: editable ? "Редактирование файла" : "Просмотр файла"
    property string filePath: ""
    property string original: ""
    property bool editable: false
    property bool loaded: false
    property bool discardChanges: false
    readonly property bool dirty: loaded && editable && LineChanges.normalize(original) !== content.text
    busy: client.busy
    signal saved()
    FileClient { webClient: root.webClient; id: client }

    function start(path, edit) {
        filePath = path;
        editable = edit && ApplicationService.currentServer?.session.role === "Administrator";
        loaded = false;
        original = "";
        content.text = "";
        discardChanges = false;
        open();
        load();
    }
    function load() {
        client.inspect("content", filePath, data => {
            if (typeof data !== "string") { client.error = "Сервер вернул не текстовый файл."; return; }
            root.original = data;
            content.text = LineChanges.normalize(data);
            root.loaded = true;
        });
    }
    onClosing: close => {
        if (root.busy) return;
        if (dirty && !discardChanges) {
            close.accepted = false;
            discard.open();
        }
    }
    onVisibleChanged: if (!visible) client.cancel()
    topAreaContent: AppText {
        elementStyle: Styles.currentTheme.text.muted
        Layout.fillWidth: true
        text: root.filePath
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
    }
    ColumnLayout {
        Layout.fillWidth: true
        AppCard {
            Layout.fillWidth: true
            Layout.preferredHeight: 390
            contentItem: ScrollView {
                clip: true
                TextArea {
                    id: content
                    readOnly: !root.editable || !root.loaded || root.busy
                    textFormat: TextEdit.PlainText
                    selectByMouse: true
                    wrapMode: TextEdit.Wrap
                    font.family: "Consolas"
                    font.pixelSize: Styles.currentTheme.fontSize
                    color: Styles.currentTheme.foregroundColor
                    selectionColor: Styles.currentTheme.selectionColor
                    selectedTextColor: Styles.currentTheme.selectedTextColor
                    background: null
                }
            }
        }
        AppText {
            Layout.fillWidth: true
            text: client.error || (root.busy ? "Загрузка…" : root.dirty ? "Есть несохранённые изменения" : "")
            visible: text.length > 0
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
        }
    }
    bottomAreaContent: RowLayout {
        Layout.fillWidth: true
        AppButton { text: "Закрыть"; enabled: !root.busy; onClicked: root.close() }
        AppButton { text: "Повторить загрузку"; visible: !root.loaded && client.error.length > 0; enabled: !root.busy; onClicked: root.load() }
        Item { Layout.fillWidth: true }
        AppButton {
            text: "Редактировать"
            visible: !root.editable && ApplicationService.currentServer?.session.role === "Administrator"
            enabled: root.loaded && !root.busy
            onClicked: root.editable = true
        }
        AppButton {
            text: root.busy ? "Сохранение…" : "Сохранить"
            visible: root.editable
            enabled: root.dirty && !root.busy
            elementStyle: Styles.currentTheme.button.primary
            onClicked: {
                const change = LineChanges.plan(root.original, content.text, root.filePath);
                if (!change) return;
                const savedText = content.text;
                client.saveText(change.mode, change.body, () => {
                    root.original = savedText;
                    root.saved();
                });
            }
        }
    }
    AppDialog {
        id: discard
        transientParent: root
        title: "Несохранённые изменения"
        AppText { Layout.fillWidth: true; text: "Закрыть файл без сохранения изменений?"; wrapMode: Text.Wrap }
        bottomAreaContent: RowLayout {
            AppButton { text: "Продолжить редактирование"; onClicked: discard.close() }
            AppButton {
                text: "Не сохранять"
                elementStyle: Styles.currentTheme.button.danger
                onClicked: { discard.close(); root.discardChanges = true; root.close(); }
            }
        }
    }
}
