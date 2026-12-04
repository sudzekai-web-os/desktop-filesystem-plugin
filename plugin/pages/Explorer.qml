pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window
import QtQuick.Controls.Basic
import QtQuick.Layouts
import linctrl_desktop
import "../api"
import "../components"
import "../ExplorerPaths.js" as Paths

ColumnLayout {
    id: root
    property var webClient: null

    property string directory: ""
    property var roots: []
    property string addressError: ""
    property var entries: []
    property var selected: null
    readonly property bool busy: rootsRequest.busy || listing.busy || directories.busy || files.busy || transfer.busy

    AppRequest { webClient: root.webClient; id: rootsRequest }

    DirectoryListing {
        webClient: root.webClient
        id: listing
        onLoaded: (path, result) => {
            root.directory = path
            root.entries = result
            root.selectEntry(null)
            addressBar.reset()
        }
    }
    DirectoryClient { webClient: root.webClient; id: directories }
    FileClient { webClient: root.webClient; id: files }
    FileTransfer {
        webClient: root.webClient
        id: transfer; ownerWindow: root.Window.window; onImported: root.navigate(root.directory) }

    function navigate(path) {
        if (busy)
            return

        const target = Paths.normalize(path)
        addressError = target ? "" : "Укажите адрес доступного корня, например files:\\."
        if (!target)
            return

        directories.error = ""
        files.error = ""
        listing.load(target)
    }

    function selectEntry(entry) {
        if (selected === entry)
            return
        selected = entry
    }

    function openEntry(entry) {
        selectEntry(entry)
        if (entry.directory)
            navigate(entry.path)
        else
            readText()
    }

    function readText() {
        if (selected && !selected.directory && !busy)
            textEditor.start(selected.path, false);
    }

    function showProperties() {
        if (selected && !busy)
            propertiesDialog.start(selected);
    }

    function changePath(action, title) {
        if (!selected || busy)
            return

        const entry = selected
        const client = entry.directory ? directories : files
        client.error = ""
        pathDialog.start(action, title, entry.path, entry.directory, directory === Paths.root(directory) ? directory : directory + "\\")
    }

    function editText() {
        if (selected && !selected.directory && !busy)
            textEditor.start(selected.path, true);
    }

    function loadRoots() {
        rootsRequest.send("GET", "/filesystem/roots", {}, data => {
            roots = data || []
            entries = []
            selectEntry(null)
            if (roots.length)
                navigate(roots[0].path)
            else
                directory = ""
        })
    }

    Component.onCompleted: loadRoots()

    Flow {
        Layout.fillWidth: true
        Layout.preferredHeight: childrenRect.height
        spacing: 8
        AppButton { text: "Обновить корни"; elementStyle: Styles.currentTheme.button.secondary; enabled: !root.busy; onClicked: root.loadRoots() }
        AppButton {
            id: createButton
            text: "Создать"
            elementStyle: Styles.currentTheme.button.secondary
            visible: ApplicationService.currentServer?.session.role === "Administrator"
            enabled: !root.busy && root.directory !== ""
            onClicked: { createMenu.directoryPath = root.directory; createMenu.popup(createButton, 0, createButton.height); }
        }
        AppButton { text: "Открыть"; elementStyle: Styles.currentTheme.button.secondary; enabled: !root.busy && !!root.selected; onClicked: root.openEntry(root.selected) }
        AppButton { text: "Свойства"; elementStyle: Styles.currentTheme.button.secondary; enabled: !root.busy && !!root.selected; onClicked: root.showProperties() }
        AppButton {
            id: actionsButton
            text: "Действия"
            elementStyle: Styles.currentTheme.button.secondary
            enabled: !root.busy && !!root.selected
            onClicked: entryMenu.popup(actionsButton, 0, actionsButton.height)
        }
    }

    ExplorerAddressBar {
        id: addressBar
        Layout.fillWidth: true
        path: root.directory
        busy: root.busy
        onNavigate: path => root.navigate(path)
        onGoUp: root.navigate(Paths.parent(root.directory))
        onRefresh: root.navigate(root.directory)
    }

    AppText {
        Layout.fillWidth: true
        visible: text !== ""
        text: rootsRequest.error || (!root.busy && root.roots.length === 0 ? "Нет доступных корней" : "") || root.addressError || transfer.error || directories.error || files.error || listing.error
        color: Styles.currentTheme.primaryColor
        wrapMode: Text.Wrap
    }

    SplitView {
        id: split
        orientation: Qt.Horizontal
        Layout.fillWidth: true
        Layout.fillHeight: true

        AppCard {
            SplitView.preferredWidth: 190
            SplitView.minimumWidth: 140
            SplitView.maximumWidth: 320
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 8
                AppSubHeading { text: "Доступные корни" }
                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 4
                    model: root.roots
                    delegate: AppButton {
                        required property var modelData
                        width: ListView.view.width
                        text: modelData.name
                        down: Paths.root(root.directory) === modelData.path
                        enabled: !root.busy
                        onClicked: root.navigate(modelData.path)
                        ToolTip.text: modelData.path
                        ToolTip.visible: hovered
                    }
                    ScrollBar.vertical: ScrollBar {}
                }
            }
        }

        EntryList {
            id: entryList
            SplitView.fillWidth: true
            entries: root.entries
            busy: root.busy
            selected: root.selected ? root.selected.path : ""
            emptyText: "В каталоге нет файлов и папок"
            onChosen: entry => root.selectEntry(entry)
            onOpened: entry => root.openEntry(entry)
            onBackgroundContextRequested: (x, y) => {
                if (ApplicationService.currentServer?.session.role !== "Administrator")
                    return
                root.selectEntry(null)
                createMenu.directoryPath = root.directory
                createMenu.popup(entryList, x, y)
            }
            onContextRequested: (entry, x, y) => {
                root.selectEntry(entry)
                entryMenu.popup(entryList, x, y)
            }
        }

    }

    CreateEntryMenu {
        id: createMenu
        property string directoryPath: Paths.root()

        onImportFile: transfer.importInto(directoryPath)
        onCreateEntry: isDirectory => {
            directories.error = ""
            files.error = ""
            createDialog.start(directoryPath, isDirectory)
        }
    }

    CreateEntryDialog {
        id: createDialog
        transientParent: root.Window.window
        busy: root.busy
        serverError: directory ? directories.error : files.error
        onSubmitted: path => {
            const completed = () => {
                createDialog.close()
                root.navigate(root.directory)
            }
            if (createDialog.directory)
                directories.change("create", { path }, completed)
            else
                files.saveText("create", { path }, completed)
        }
    }

    EntryContextMenu {
        id: entryMenu
        entry: root.selected
        busy: root.busy
        administrator: ApplicationService.currentServer?.session.role === "Administrator"
        onOpenEntry: root.openEntry(root.selected)
        onShowProperties: root.showProperties()
        onChangePath: (action, title) => root.changePath(action, title)
        onEditText: root.editText()
        onExportFile: transfer.exportFile(root.selected.path, root.selected.name)
    }

    PathActionDialog {
        id: pathDialog
        transientParent: root.Window.window
        busy: root.busy
        serverError: directory ? directories.error : files.error
        onSubmitted: (mode, body) => {
            const completed = () => {
                pathDialog.close()
                root.navigate(root.directory)
            }
            if (directory)
                directories.change(mode, body, completed)
            else
                files.changePath(mode, body, completed)
        }
    }

    TextEditor {
        webClient: root.webClient
        id: textEditor
        transientParent: root.Window.window
        onSaved: root.navigate(root.directory)
    }
    PropertiesDialog {
        webClient: root.webClient
        id: propertiesDialog
        transientParent: root.Window.window
    }
}
