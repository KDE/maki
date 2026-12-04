// SPDX-FileCopyrightText: 2026 Alex Huber <dev.flu7x@gmail.com>
// SPDX-License-Identifier: GPL-3.0-or-later

#pragma once

#include "MakiLibExport.h"

#include <MpvAbstractItem>

class MAKILIB_EXPORT MpvItem : public MpvAbstractItem
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(int videoWidth READ videoWidth NOTIFY videoWidthChanged)
    Q_PROPERTY(int videoHeight READ videoHeight NOTIFY videoHeightChanged)
    Q_PROPERTY(bool pause READ pause WRITE setPause NOTIFY pauseChanged)
    Q_PROPERTY(bool mute READ mute WRITE setMute NOTIFY muteChanged)
    Q_PROPERTY(int volume READ volume WRITE setVolume NOTIFY volumeChanged)
    Q_PROPERTY(double position READ position WRITE setPosition NOTIFY positionChanged)
    Q_PROPERTY(double duration READ duration NOTIFY durationChanged)
    Q_PROPERTY(QString currentTimecode READ currentTimecode NOTIFY currentTimecodeChanged)
    Q_PROPERTY(QString endTimecode READ endTimecode NOTIFY endTimecodeChanged)
    Q_PROPERTY(bool eofReached READ eofReached NOTIFY eofReachedChanged)

public:
    explicit MpvItem(QQuickItem *parent = nullptr);

    Q_INVOKABLE void loadFile(const QUrl &url);

    Q_SIGNAL void videoReconfig();

    int videoWidth() const;
    Q_SIGNAL void videoWidthChanged();

    int videoHeight() const;
    Q_SIGNAL void videoHeightChanged();

    bool pause() const;
    void setPause(bool pause);
    Q_SIGNAL void pauseChanged();

    bool mute() const;
    void setMute(bool mute);
    Q_SIGNAL void muteChanged();

    int volume() const;
    void setVolume(int volume);
    Q_SIGNAL void volumeChanged();

    double position() const;
    void setPosition(double position);
    Q_SIGNAL void positionChanged();

    double duration() const;
    Q_SIGNAL void durationChanged();

    QString currentTimecode() const;
    Q_SIGNAL void currentTimecodeChanged();

    QString endTimecode() const;
    Q_SIGNAL void endTimecodeChanged();

    bool eofReached() const;
    Q_SIGNAL void eofReachedChanged();

private:
    void onPropertyChanged(const QString &property, const QVariant &value);

    QString secondsToTimecode(double seconds);

private:
    int m_videoWidth{1920};
    int m_videoHeight{1080};

    bool m_pause{true};
    bool m_mute{false};
    bool m_eofReached{false};

    int m_volume{100};

    double m_position{0.0};
    double m_duration{0.0};

    QString m_currentTimecode{QStringLiteral("00:00")};
    QString m_endTimecode{QStringLiteral("00:00")};
};