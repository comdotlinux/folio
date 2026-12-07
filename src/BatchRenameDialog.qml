import QtQuick
import QtQuick.Layouts

// Renaming several selected items (F2) in one folder: text to replace in
// each of their names, and what with, as it is or as a pattern. How many
// names change, and one of them, is said as it's typed, or why they can't;
// Enter renames them all as one change to undo, Escape leaves them alone.
FolioDialog {
    id: dialog

    property var paths: []
    // Why renaming refused, which only the drive can say (a name that's
    // taken); it stands until what's asked changes.
    property string applyProblem: ""
    readonly property var preview: fileOps.renamePreview(paths, findField.text, replaceField.text, regexBox.checked)
    readonly property string problem: applyProblem || preview.problem
    // Not held back by applyProblem: the drive may say otherwise next time.
    readonly property bool ready: preview.count > 0 && preview.problem.length === 0

    title: qsTr("Rename")
    visible: paths.length > 0
    onScrimClicked: close()

    function open(targets) {
        findField.text = ""
        replaceField.text = ""
        regexBox.checked = false
        applyProblem = ""
        paths = targets
        findField.forceActiveFocus()
    }
    function close() {
        paths = []
        applyProblem = ""
    }
    function submit() {
        if (!ready)
            return
        applyProblem = fileOps.renameAll(paths, findField.text, replaceField.text, regexBox.checked)
        if (applyProblem.length === 0)
            close()
    }

    Keys.onEscapePressed: dialog.close()

    // Each field has its label above it: a hint inside one goes once it's
    // typed in, and both are typed in.
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 6
        FolioText {
            id: findLabel
            text: qsTr("Replace")
            color: theme.foreground
        }
        PlainField {
            id: findField
            Layout.fillWidth: true
            Accessible.name: findLabel.text
            onTextChanged: dialog.applyProblem = ""
            onAccepted: dialog.submit()
        }
    }
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 6
        FolioText {
            id: replaceLabel
            text: qsTr("Replace with")
            color: theme.foreground
        }
        PlainField {
            id: replaceField
            Layout.fillWidth: true
            Accessible.name: replaceLabel.text
            onTextChanged: dialog.applyProblem = ""
            onAccepted: dialog.submit()
        }
    }
    FolioCheckBox {
        id: regexBox
        Layout.fillWidth: true
        text: qsTr("Regex")
        onCheckedChanged: dialog.applyProblem = ""
    }
    // The examples are patterns, the same in every language.
    FolioText {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignLeft
        visible: regexBox.checked
        text: qsTr("Perl-style pattern (PCRE2). \\1 is the first group.")
              + "\n^ → 2026-  ·  \\.jpeg$ → .jpg  ·  (\\w+)-(\\w+) → \\2-\\1"
        color: theme.secondaryForeground
        wrapMode: Text.Wrap
    }
    // Aligned explicitly, so that it's mirrored: it can start with a file
    // name. Asking for what to replace isn't a problem, so it's not in red.
    FolioText {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignLeft
        text: dialog.problem
              || (dialog.preview.count > 0 ? qsTr("%Ln names change, like %1", "", dialog.preview.count).arg(dialog.preview.example)
                                           : qsTr("No names change."))
        color: dialog.problem.length > 0 && dialog.problem !== qsTr("Type what to replace.") ? theme.red : theme.foreground
        wrapMode: Text.Wrap
    }
    actions: [
        PlainButton {
            width: Math.min(implicitWidth, dialog.actionsWidth)
            text: qsTr("Cancel")
            onClicked: dialog.close()
        },
        PlainButton {
            width: Math.min(implicitWidth, dialog.actionsWidth)
            text: qsTr("Rename")
            primary: true
            enabled: dialog.ready
            opacity: enabled ? 1 : 0.45
            onClicked: dialog.submit()
        }
    ]
}
