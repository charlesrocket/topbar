#pragma once

#include <optional>
#include <qcontainerfwd.h>
#include <qobject.h>
#include <qqmlintegration.h>
#include <qstring.h>
#include <qstringlist.h>
#include <qtimer.h>
#include <qtmetamacros.h>
#include <qtypes.h>
#include <qvariant.h>
#include <qvector.h>

namespace topbar::system {

class System : public QObject {
    Q_OBJECT;
    QML_ELEMENT;
    QML_SINGLETON;

    // clang-format off
    Q_PROPERTY(int installedMemory READ installedMemory CONSTANT);
    Q_PROPERTY(int cpuCores READ cpuCores CONSTANT);
    Q_PROPERTY(float cpuUsage READ cpuUsage NOTIFY cpuUsageChanged);
    Q_PROPERTY(float memoryUsage READ memoryUsage NOTIFY memoryUsageChanged);
    Q_PROPERTY(float diskUsage READ diskUsage NOTIFY diskUsageChanged);
    Q_PROPERTY(QString diskMountPoint READ diskMountPoint WRITE setDiskMountPoint NOTIFY diskMountPointChanged);
    Q_PROPERTY(int interval READ interval WRITE setPollInterval NOTIFY intervalChanged);
    Q_PROPERTY(bool pollingEnabled READ pollingEnabled WRITE setPollingEnabled NOTIFY pollingEnabledChanged);
    Q_PROPERTY(QVariant cpuTemp READ cpuTemp NOTIFY cpuTempChanged);
    Q_PROPERTY(QVariant pchTemp READ pchTemp NOTIFY pchTempChanged);
    Q_PROPERTY(QString cpu READ cpu CONSTANT);
    Q_PROPERTY(QString gpu READ gpu CONSTANT);
    Q_PROPERTY(QStringList jails READ jails NOTIFY jailsChanged);
    Q_PROPERTY(QString userObject READ userObject NOTIFY userObjectChanged);
    // clang-format on

  public:
    explicit System(QObject *parent = nullptr);

    [[nodiscard]] QVariant cpuTemp() const;
    [[nodiscard]] QVariant pchTemp() const;
    [[nodiscard]] int installedMemory() const;
    [[nodiscard]] int cpuCores() const;
    [[nodiscard]] QString cpu() const;
    [[nodiscard]] QString gpu() const;
    [[nodiscard]] float cpuUsage() const;
    [[nodiscard]] float memoryUsage() const;
    [[nodiscard]] float diskUsage() const;
    [[nodiscard]] QString diskMountPoint() const;
    [[nodiscard]] int interval() const;
    [[nodiscard]] bool pollingEnabled() const;
    [[nodiscard]] QStringList jails() const;
    [[nodiscard]] QString userObject() const;

    Q_INVOKABLE void setThemeWithDark(bool dark);
    Q_INVOKABLE void setPollInterval(int ms);
    Q_INVOKABLE void setPollingEnabled(bool enabled);
    Q_INVOKABLE void setDiskMountPoint(const QString &path);
    Q_INVOKABLE void setUserIcon(const QString &path);
    Q_INVOKABLE void currentUserObjectPath();
    Q_INVOKABLE [[nodiscard]] QString uptime() const;

  signals:
    void cpuTempChanged();
    void pchTempChanged();
    void cpuUsageChanged();
    void memoryUsageChanged();
    void diskUsageChanged();
    void diskMountPointChanged();
    void intervalChanged();
    void pollingEnabledChanged();
    void jailsChanged();
    void userObjectChanged();

  private slots:
    void poll();

  private:
    void detectMemory();
    void detectCores();
    void detectCpu();
    void detectGpu();
    void updateCpu();
    void updateMemory();
    void updateDisk();
    void updateTemperatures();
    void updateJails();

    int mCpuCores = 1;
    int mInstalledMemory = 0;
    qint64 mBootTimeSec = 0;
    QVector<qint64> mPrevTicks; // mCpuCores * kCpuStates
    bool mHasPrevTicks = false;

    std::optional<float> mCpuTemp;
    std::optional<float> mPchTemp;
    float mCpuUsage = 0.0f;
    float mMemoryUsage = 0.0f;
    float mDiskUsage = 0.0f;
    QString mCpu = QStringLiteral("Unknown");
    QString mGpu = QStringLiteral("Unknown");
    QString mDiskMountPoint = QStringLiteral("/");
    QStringList mJails;
    QString mUserObject;

    bool mPollingEnabled = true;
    QTimer *mPollTimer = nullptr;
};

} // namespace topbar::system
