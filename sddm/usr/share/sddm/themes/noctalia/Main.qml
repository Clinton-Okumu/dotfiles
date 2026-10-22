import QtQuick 2.15
import QtQuick.Controls 2.15 as Controls
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15
import Qt5Compat.GraphicalEffects 1.0
import SddmComponents 2.0

Rectangle {
    id: root
    width: Screen.width || 1920
    height: Screen.height || 1080

    // -------------------------------------------------------------------------
    // Responsive Scaling
    // -------------------------------------------------------------------------
    readonly property real scaleFactor: Math.max(0.65, Math.min(width / 1920, height / 1080))

    // -------------------------------------------------------------------------
    // Ergonomics & Handedness
    // -------------------------------------------------------------------------
    property bool leftHanded: config.leftHanded === "true" || config.leftHanded === true

    // -------------------------------------------------------------------------
    // Theme Constants (Rose Pine / Catppuccin Mocha)
    // -------------------------------------------------------------------------
    readonly property color mPrimary: config.mPrimary || "#c7a1d8"
    readonly property color mOnPrimary: config.mOnPrimary || "#1a151f"
    readonly property color mSecondary: config.mSecondary || "#a984c4"
    readonly property color mSurface: config.mSurface || "#1c1822"
    readonly property color mSurfaceVariant: config.mSurfaceVariant || "#262130"
    readonly property color mOnSurface: config.mOnSurface || "#e9e4f0"
    readonly property color mOnSurfaceVariant: config.mOnSurfaceVariant || "#a79ab0"
    readonly property color mError: config.mError || "#e9899d"
    readonly property color mOutline: config.mOutline || "#342c42"

    readonly property real blurRadius: isNaN(Number(config.blurRadius)) ? 20 : Number(config.blurRadius)
    readonly property string backgroundPath: config.background || "Assets/background.png"

    property var currentTime: new Date()
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentTime = new Date()
    }

    // -------------------------------------------------------------------------
    // Background Wallpaper & Blur
    // -------------------------------------------------------------------------
    Image {
        id: wallpaper
        anchors.fill: parent
        source: root.backgroundPath
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        clip: true
        visible: root.blurRadius <= 0
    }

    FastBlur {
        anchors.fill: parent
        source: wallpaper
        radius: root.blurRadius
        transparentBorder: false
        visible: root.blurRadius > 0
        cached: true
    }

    // Atmospheric Frosted Overlay
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.05, 0.04, 0.08, 0.45) }
            GradientStop { position: 0.5; color: Qt.rgba(0.05, 0.04, 0.08, 0.25) }
            GradientStop { position: 1.0; color: Qt.rgba(0.05, 0.04, 0.08, 0.55) }
        }
    }

    // Background Click restores focus to Password Field
    MouseArea {
        anchors.fill: parent
        onClicked: passwordBox.forceActiveFocus()
    }

    // -------------------------------------------------------------------------
    // Centered Unified Composition
    // -------------------------------------------------------------------------
    Column {
        id: mainContainer
        anchors.centerIn: parent
        spacing: 28 * scaleFactor
        width: Math.max(400 * scaleFactor, Math.min(parent.width * 0.9, 450 * scaleFactor))

        // --- 1. Large Clock & Date ---
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6 * scaleFactor

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(root.currentTime, "hh:mm")
                font.family: "Noto Sans"
                font.pixelSize: 64 * scaleFactor
                font.bold: true
                color: root.mOnSurface
                font.letterSpacing: 1.5
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDate(root.currentTime, "dddd, MMMM d")
                font.family: "Noto Sans"
                font.pixelSize: 16 * scaleFactor
                font.weight: Font.Medium
                color: root.mOnSurfaceVariant
            }
        }

        // --- 2. Frosted Glass Login Card ---
        Rectangle {
            id: loginCard
            width: parent.width
            height: cardContent.implicitHeight + 48 * scaleFactor
            radius: 28 * scaleFactor
            color: Qt.rgba(root.mSurface.r, root.mSurface.g, root.mSurface.b, 0.78)
            border.color: Qt.rgba(root.mOutline.r, root.mOutline.g, root.mOutline.b, 0.5)
            border.width: 1

            Column {
                id: cardContent
                anchors.centerIn: parent
                width: parent.width - 56 * scaleFactor
                spacing: 18 * scaleFactor

                // --- User Avatar & Name ---
                Item {
                    id: avatarSection
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width
                    height: avatarRect.height + userNameText.height + 8 * scaleFactor

                    Item {
                        id: avatarRect
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        width: 72 * scaleFactor
                        height: 72 * scaleFactor

                        property int tryIndex: 0
                        property string primaryUser: userModel.lastUser
                        property string currentIcon: ""
                        property string currentHome: ""
                        property string currentRealName: ""
                        property string firstUserName: ""

                        Repeater {
                            model: userModel
                            delegate: Item {
                                visible: false
                                Binding {
                                    target: avatarRect
                                    property: "firstUserName"
                                    value: model.name
                                    when: index === 0
                                }
                                Binding {
                                    target: avatarRect
                                    property: "currentIcon"
                                    value: model.icon
                                    when: model.name === avatarRect.displayUser
                                }
                                Binding {
                                    target: avatarRect
                                    property: "currentHome"
                                    value: model.homeDir
                                    when: model.name === avatarRect.displayUser
                                }
                                Binding {
                                    target: avatarRect
                                    property: "currentRealName"
                                    value: model.realName
                                    when: model.name === avatarRect.displayUser
                                }
                            }
                        }

                        property string displayUser: primaryUser !== "" ? primaryUser : firstUserName
                        property string displayName: currentRealName !== "" ? currentRealName : (displayUser !== "" ? displayUser : "User")

                        onDisplayUserChanged: { tryIndex = 0 }

                        property var iconPaths: {
                            var paths = []
                            var u = displayUser
                            if (u) {
                                if (currentIcon && currentIcon !== "") {
                                    var p = currentIcon
                                    if (p.indexOf("://") === -1 && p.charAt(0) === '/') p = "file://" + p
                                    paths.push(p)
                                }
                                if (currentHome) {
                                    paths.push("file://" + currentHome + "/.face.icon")
                                    paths.push("file://" + currentHome + "/.face")
                                }
                                paths.push("file:///usr/share/sddm/faces/" + u + ".face.icon")
                                paths.push("file:///var/lib/AccountsService/icons/" + u)
                            }
                            paths.push("file:///usr/share/sddm/faces/.face.icon")
                            return paths
                        }

                        Rectangle {
                            id: avatarMask
                            anchors.fill: parent
                            radius: width / 2
                            visible: false
                        }

                        Image {
                            id: userAvatar
                            anchors.fill: parent
                            source: {
                                if (parent.iconPaths.length === 0) return ""
                                var idx = Math.min(parent.tryIndex, parent.iconPaths.length - 1)
                                return parent.iconPaths[idx]
                            }
                            sourceSize: Qt.size(72 * scaleFactor, 72 * scaleFactor)
                            fillMode: Image.PreserveAspectCrop
                            smooth: true
                            visible: status === Image.Ready
                            asynchronous: true
                            layer.enabled: true
                            layer.effect: OpacityMask { maskSource: avatarMask }
                            onStatusChanged: {
                                if (status === Image.Error && parent.tryIndex < parent.iconPaths.length - 1) {
                                    parent.tryIndex++
                                }
                            }
                        }

                        Image {
                            id: fallbackLogo
                            anchors.fill: parent
                            anchors.margins: 10 * scaleFactor
                            source: "Assets/logo.svg"
                            sourceSize: Qt.size(72 * scaleFactor, 72 * scaleFactor)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            visible: userAvatar.status !== Image.Ready && userAvatar.status !== Image.Loading
                            layer.enabled: true
                            layer.effect: OpacityMask { maskSource: avatarMask }
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: "transparent"
                            border.color: root.mPrimary
                            border.width: 2 * scaleFactor
                        }
                    }

                    Text {
                        id: userNameText
                        anchors.top: avatarRect.bottom
                        anchors.topMargin: 8 * scaleFactor
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: avatarRect.displayName
                        font.family: "Noto Sans"
                        font.pixelSize: 18 * scaleFactor
                        font.bold: true
                        color: root.mOnSurface
                    }
                }

                // --- Password Input Pill ---
                Rectangle {
                    id: passwordWrapper
                    width: parent.width
                    height: 52 * scaleFactor
                    radius: height / 2
                    color: Qt.rgba(root.mSurfaceVariant.r, root.mSurfaceVariant.g, root.mSurfaceVariant.b, 0.85)
                    border.color: passwordBox.activeFocus ? root.mPrimary : Qt.rgba(root.mOutline.r, root.mOutline.g, root.mOutline.b, 0.45)
                    border.width: passwordBox.activeFocus ? 1.5 : 1

                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    // Focus background click
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.IBeamCursor
                        onClicked: passwordBox.forceActiveFocus()
                    }

                    // Circular Submit Button
                    Rectangle {
                        id: submitBtn
                        anchors.left: root.leftHanded ? parent.left : undefined
                        anchors.right: root.leftHanded ? undefined : parent.right
                        anchors.leftMargin: root.leftHanded ? 6 * scaleFactor : 0
                        anchors.rightMargin: root.leftHanded ? 0 : 6 * scaleFactor
                        anchors.verticalCenter: parent.verticalCenter
                        width: 40 * scaleFactor
                        height: 40 * scaleFactor
                        radius: width / 2
                        color: submitArea.pressed ? Qt.darker(root.mPrimary, 1.25) : (submitArea.containsMouse ? Qt.lighter(root.mPrimary, 1.1) : root.mPrimary)

                        Behavior on color { ColorAnimation { duration: 150 } }

                        Text {
                            anchors.centerIn: parent
                            text: root.leftHanded ? "↵" : "→"
                            font.pixelSize: 20 * scaleFactor
                            font.bold: true
                            color: root.mOnPrimary
                        }

                        MouseArea {
                            id: submitArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.attemptLogin()
                        }
                    }

                    // Lock Icon
                    Text {
                        id: lockIcon
                        anchors.left: root.leftHanded ? undefined : parent.left
                        anchors.right: root.leftHanded ? parent.right : undefined
                        anchors.leftMargin: root.leftHanded ? 0 : 16 * scaleFactor
                        anchors.rightMargin: root.leftHanded ? 16 * scaleFactor : 0
                        anchors.verticalCenter: parent.verticalCenter
                        text: ""
                        font.family: "Noto Sans"
                        font.pixelSize: 16 * scaleFactor
                        color: root.mOnSurfaceVariant
                    }

                    // Password Visual Layer (Circles)
                    Item {
                        id: dotContainer
                        anchors.left: root.leftHanded ? submitBtn.right : lockIcon.right
                        anchors.right: root.leftHanded ? lockIcon.left : submitBtn.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.leftMargin: (root.leftHanded ? 10 : 12) * scaleFactor
                        anchors.rightMargin: (root.leftHanded ? 12 : 6) * scaleFactor
                        clip: true

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 8 * scaleFactor

                            Repeater {
                                model: passwordBox.text.length

                                delegate: Rectangle {
                                    width: 10 * scaleFactor
                                    height: 10 * scaleFactor
                                    radius: width / 2
                                    color: root.mPrimary
                                    antialiasing: true
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                        }
                    }

                    // Actual Password Input
                    TextInput {
                        id: passwordBox
                        anchors.left: root.leftHanded ? submitBtn.right : lockIcon.right
                        anchors.right: root.leftHanded ? lockIcon.left : submitBtn.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.leftMargin: (root.leftHanded ? 10 : 12) * scaleFactor
                        anchors.rightMargin: (root.leftHanded ? 12 : 6) * scaleFactor
                        verticalAlignment: Text.AlignVCenter
                        text: ""
                        echoMode: TextInput.Password
                        opacity: 0
                        font.pixelSize: 16 * scaleFactor
                        focus: true

                        onAccepted: root.attemptLogin()
                        Keys.onPressed: function(event) {
                            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                root.attemptLogin();
                                event.accepted = true;
                            }
                        }
                    }

                    // Placeholder Text
                    Text {
                        anchors.left: root.leftHanded ? submitBtn.right : lockIcon.right
                        anchors.right: root.leftHanded ? lockIcon.left : submitBtn.left
                        anchors.leftMargin: (root.leftHanded ? 10 : 12) * scaleFactor
                        anchors.rightMargin: (root.leftHanded ? 12 : 6) * scaleFactor
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Password..."
                        font.family: "Noto Sans"
                        font.pixelSize: 15 * scaleFactor
                        color: Qt.rgba(root.mOnSurfaceVariant.r, root.mOnSurfaceVariant.g, root.mOnSurfaceVariant.b, 0.6)
                        visible: passwordBox.text.length === 0
                    }
                }

                // Error Notification Label
                Text {
                    id: errorLabel
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: ""
                    color: root.mError
                    font.family: "Noto Sans"
                    font.pixelSize: 13 * scaleFactor
                    font.bold: true
                    visible: text !== ""
                }

                // Subtle Card Divider
                Rectangle {
                    width: parent.width
                    height: 1
                    color: Qt.rgba(root.mOutline.r, root.mOutline.g, root.mOutline.b, 0.35)
                }

                // --- Controls Row: Session Picker, Left-Handed Toggle & Power Controls ---
                RowLayout {
                    width: parent.width
                    spacing: 8 * scaleFactor
                    layoutDirection: root.leftHanded ? Qt.RightToLeft : Qt.LeftToRight

                    // Session Pill ComboBox
                    Controls.ComboBox {
                        id: sessionList
                        model: sessionModel
                        textRole: "name"
                        currentIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
                        Layout.preferredWidth: 150 * scaleFactor
                        Layout.preferredHeight: 34 * scaleFactor

                        background: Rectangle {
                            color: Qt.rgba(root.mSurfaceVariant.r, root.mSurfaceVariant.g, root.mSurfaceVariant.b, 0.6)
                            radius: 17 * scaleFactor
                            border.color: Qt.rgba(root.mOutline.r, root.mOutline.g, root.mOutline.b, 0.4)
                            border.width: 1
                        }

                        contentItem: Row {
                            spacing: 6 * scaleFactor
                            anchors.centerIn: parent
                            Text {
                                text: ""
                                font.family: "Noto Sans"
                                font.pixelSize: 13 * scaleFactor
                                color: root.mPrimary
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: sessionList.displayText || ""
                                font.family: "Noto Sans"
                                font.pixelSize: 12 * scaleFactor
                                color: root.mOnSurface
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                            }
                        }

                        popup: Controls.Popup {
                            y: sessionList.height + 4
                            width: 180 * scaleFactor
                            implicitHeight: Math.min(sessionModel.count * 38 * scaleFactor, 200 * scaleFactor)
                            padding: 4 * scaleFactor

                            background: Rectangle {
                                color: root.mSurface
                                border.color: root.mOutline
                                border.width: 1
                                radius: 12 * scaleFactor
                            }

                            contentItem: ListView {
                                clip: true
                                model: sessionList.delegateModel
                                currentIndex: sessionList.highlightedIndex
                            }
                        }

                        delegate: Controls.ItemDelegate {
                            width: sessionList.width
                            height: 34 * scaleFactor
                            contentItem: Text {
                                text: model.name || ""
                                color: highlighted ? root.mPrimary : root.mOnSurface
                                font.family: "Noto Sans"
                                font.pixelSize: 12 * scaleFactor
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                color: highlighted ? root.mSurfaceVariant : "transparent"
                                radius: 8 * scaleFactor
                            }
                        }
                    }

                    // Left-Handed Mode Toggle Button
                    Rectangle {
                        id: handToggleBtn
                        Layout.preferredWidth: 34 * scaleFactor
                        Layout.preferredHeight: 34 * scaleFactor
                        radius: width / 2
                        color: root.leftHanded ? root.mPrimary : (handMouse.containsMouse ? root.mSurfaceVariant : Qt.rgba(root.mSurfaceVariant.r, root.mSurfaceVariant.g, root.mSurfaceVariant.b, 0.4))
                        border.color: root.leftHanded ? root.mPrimary : (handMouse.containsMouse ? root.mPrimary : Qt.rgba(root.mOutline.r, root.mOutline.g, root.mOutline.b, 0.3))
                        border.width: 1

                        Behavior on color { ColorAnimation { duration: 150 } }

                        Text {
                            anchors.centerIn: parent
                            text: root.leftHanded ? "☜" : "☞"
                            font.family: "Noto Sans"
                            font.pixelSize: 16 * scaleFactor
                            color: root.leftHanded ? root.mOnPrimary : (handMouse.containsMouse ? root.mPrimary : root.mOnSurfaceVariant)
                        }

                        Controls.ToolTip.visible: handMouse.containsMouse
                        Controls.ToolTip.text: root.leftHanded ? "Left-Handed Mode (Active)" : "Right-Handed Mode"
                        Controls.ToolTip.delay: 300

                        MouseArea {
                            id: handMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.leftHanded = !root.leftHanded;
                                passwordBox.forceActiveFocus();
                            }
                        }
                    }

                    Item { Layout.fillWidth: true } // Spacer

                    // Power Buttons (Minimalist Circular Action Pills)
                    Repeater {
                        model: [
                            { icon: "☾", label: "Suspend", type: "suspend", enabled: sddm.canSuspend },
                            { icon: "⟲", label: "Reboot", type: "reboot", enabled: sddm.canReboot },
                            { icon: "⏻", label: "Shutdown", type: "shutdown", enabled: sddm.canPowerOff }
                        ]

                        delegate: Rectangle {
                            id: powerBtn
                            Layout.preferredWidth: 34 * scaleFactor
                            Layout.preferredHeight: 34 * scaleFactor
                            radius: width / 2
                            color: powerMouse.containsMouse ? root.mSurfaceVariant : Qt.rgba(root.mSurfaceVariant.r, root.mSurfaceVariant.g, root.mSurfaceVariant.b, 0.4)
                            border.color: powerMouse.containsMouse ? root.mPrimary : Qt.rgba(root.mOutline.r, root.mOutline.g, root.mOutline.b, 0.3)
                            border.width: 1
                            opacity: modelData.enabled ? 1.0 : 0.4

                            Behavior on color { ColorAnimation { duration: 150 } }

                            Text {
                                anchors.centerIn: parent
                                text: modelData.icon
                                font.family: "Noto Sans"
                                font.pixelSize: 15 * scaleFactor
                                color: powerMouse.containsMouse ? root.mPrimary : root.mOnSurfaceVariant
                            }

                            MouseArea {
                                id: powerMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (modelData.type === "suspend") sddm.suspend();
                                    else if (modelData.type === "reboot") sddm.reboot();
                                    else if (modelData.type === "shutdown") sddm.powerOff();
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // -------------------------------------------------------------------------
    // SDDM Events & Focus
    // -------------------------------------------------------------------------
    Connections {
        target: sddm
        function onLoginFailed() {
            passwordBox.text = ""
            errorLabel.text = "Incorrect password, please try again"
            errorTimer.restart()
            passwordBox.forceActiveFocus()
        }
    }

    Timer {
        id: errorTimer
        interval: 3500
        repeat: false
        onTriggered: errorLabel.text = ""
    }

    function attemptLogin() {
        if (passwordBox.text.length === 0) return;
        sddm.login(avatarRect.displayUser, passwordBox.text, sessionList.currentIndex);
    }

    Component.onCompleted: {
        passwordBox.forceActiveFocus();
    }
}
