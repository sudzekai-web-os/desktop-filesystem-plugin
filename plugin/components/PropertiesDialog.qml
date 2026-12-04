import QtQuick
import QtQuick.Layouts
import linctrl_desktop
import "../api"

AppDialog {
    id: root
    property var webClient: null
    width: 620
    title: "Свойства"
    property var entry: null
    property var info: null
    property var security: null
    readonly property var client: entry?.directory ? directories : files
    DirectoryClient { webClient: root.webClient; id: directories }
    FileClient { webClient: root.webClient; id: files }
    function start(value) {
        directories.cancel(); files.cancel();
        entry = value;
        info = null;
        security = null;
        title = "Свойства: " + value.name;
        open();
        load();
    }
    function load() {
        client.inspect("info", entry.path, data => {
            root.info = data;
            root.client.inspect("security", root.entry.path, access => root.security = access);
        });
    }
    onVisibleChanged: if (!visible) { directories.cancel(); files.cancel(); }
    EntryProperties {
        Layout.fillWidth: true
        entry: root.entry
        info: root.info
        security: root.security
        busy: root.client.busy
        securityError: root.client.error
    }
    AppText { Layout.fillWidth: true; text: root.client.error; textFormat: Text.PlainText; visible: text.length > 0; wrapMode: Text.Wrap }
    bottomAreaContent: RowLayout {
        AppButton { text: "Обновить"; enabled: !root.client.busy; onClicked: root.load() }
        AppButton { text: "Закрыть"; onClicked: root.close() }
    }
}
