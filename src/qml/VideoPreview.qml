// SPDX-FileCopyrightText: 2026 Alex Huber <dev.flu7x@gmail.com>
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

//to use colors
import org.kde.kirigami as Kirigami

Item {
    anchors.fill: parent

    readonly property VideoHandler videoHandler: WindowManager.activeHandler

    property bool videoControlsVisible: false

    // Reset the video playback when closing with space
    Connections {
        target: WindowManager

        function onVisibleChanged() {
            if (!WindowManager.visible) {
                videoPlayer.pause = true;
                videoPlayer.position = 0;
            }
        }
    }

    MpvItem {
        id: videoPlayer

        anchors.fill: parent

        property url currentURL: videoHandler ? videoHandler.videoUrl : ""

        onReady: {
            loadFile(currentURL);
        }

        onEofReachedChanged: {
            if (eofReached) {
                pause = true;
            }
        }

        onVideoReconfig: {
            //TODO: Into a config
            const maxScale = Qt.size(1280, 720);

            const videoSize = Qt.size(videoWidth, videoHeight);

            const rw = maxScale.height * (videoSize.width / videoSize.height);

            const useHeight = rw <= maxScale.width;

            let contentSize = videoSize;

            if (useHeight) {
                contentSize.width = rw;
                contentSize.height = maxScale.height;
            } else {
                contentSize.width = maxScale.width;
                contentSize.height = maxScale.width * (videoSize.height / videoSize.width);
            }

            root.resizeWindow(contentSize);
            pause = false;
        }

        Connections {
            target: root

            function onVisibleChanged() {
                if (root.visible) {
                    videoPlayer.pause = false;
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: (videoControlsVisible || videoControlsHover.hovered || volumeSliderHover.hovered) ? Qt.ArrowCursor : Qt.BlankCursor

            onPositionChanged: {
                videoControlsVisible = true
                videoControlsHideTimer.restart()
            }

            onClicked: function(mouse) {
                //Only Left click is assigned for now, but check regardless
                if (mouse.button === Qt.LeftButton) {
                    if (videoPlayer.eofReached) {
                        videoPlayer.position = 0;
                    }

                    videoPlayer.pause = !videoPlayer.pause;
                }
            }
        }

        Timer {
            id: videoControlsHideTimer

            interval: 1000
            onTriggered: videoControlsVisible = false
        }
    }

    Rectangle {
        id: videoControls

        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right

        anchors.leftMargin: parent.width / 30
        anchors.rightMargin: parent.width / 30
        anchors.bottomMargin: parent.height / 20

        height: videoControlsLayout.implicitHeight + 16 //2 * padding of 8

        radius: 10

        topRightRadius: (muteButton.hovered || volumeSliderHover.hovered) ? 0 : 10

        Behavior on topRightRadius {
            NumberAnimation { duration: 150 }
        }

        color: Qt.rgba(root.color.r, root.color.g, root.color.b, 0.5)
        border.width: 1
        border.color: Kirigami.Theme.alternateBackgroundColor

        opacity: (videoControlsVisible || videoControlsHover.hovered || volumeSliderHover.hovered) ? 1.0 : 0.0

        Behavior on opacity {
            NumberAnimation { duration: 150 }
        }

        HoverHandler {
            id: videoControlsHover
        }

        RowLayout {
            id: videoControlsLayout

            anchors.fill: parent

            anchors.leftMargin: 8
            anchors.rightMargin: 8

            spacing: 8

            Button {
                id: playButton

                display: AbstractButton.IconOnly

                icon.name: videoPlayer.pause ? "media-playback-start" : "media-playback-pause"

                onClicked: {
                    if (videoPlayer.eofReached) {
                        videoPlayer.position = 0;
                    }

                    videoPlayer.pause = !videoPlayer.pause;
                }
            }

            Label {
                text: videoPlayer.currentTimecode
            }

            Slider {
                id: playbackSlider

                Layout.fillWidth: true

                orientation: Qt.Horizontal

                from: 0
                to: videoPlayer.duration
                value: videoPlayer.position

                onMoved: videoPlayer.position = value;

                onPressedChanged: {
                    if (pressed) {
                        videoPlayer.pause = true;
                    } else {
                        videoPlayer.pause = false;
                    }
                }
            }

            Label {
                text: videoPlayer.endTimecode
            }

            Button {
                id: muteButton

                display: AbstractButton.IconOnly

                icon.name: videoPlayer.mute ? "player-volume-muted" : "player-volume"

                onClicked: videoPlayer.mute = !videoPlayer.mute;
            }
        }

        Rectangle {
            id: videoVolumeSliderContainer

            anchors.bottom: videoControls.top
            anchors.right: videoControls.right

            height: videoVolumeSlider.height + 16 //2 margins of 8
            width: muteButton.width + videoControlsLayout.spacing + videoControlsLayout.anchors.rightMargin

            radius: 10
            bottomRightRadius: 0
            bottomLeftRadius: 0
            color: Qt.rgba(root.color.r, root.color.g, root.color.b, 0.5)
            border.width: 1
            border.color: Kirigami.Theme.alternateBackgroundColor

            opacity: muteButton.hovered || volumeSliderHover.hovered 
                     ? 1.0 
                     : 0.0

            Behavior on opacity {
                NumberAnimation{ duration: 150 }
            }
            
            HoverHandler {
                id: volumeSliderHover
                enabled: muteButton.hovered || hovered
                margin: 16
            }

            Slider {
                id: videoVolumeSlider

                anchors.fill: parent
                anchors.topMargin: 8
                anchors.bottomMargin: 8

                width: muteButton.width
                height: 100

                orientation: Qt.Vertical

                from: 0
                to: 100
                value: videoPlayer.volume
                onMoved: videoPlayer.volume = value
            }
        }
    }
}