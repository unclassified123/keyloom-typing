#pragma once
#include <QObject>
#include <QSettings>
#include <QElapsedTimer>
#include <QVariantList>

class Backend : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList course MEMBER course CONSTANT)
    Q_PROPERTY(QStringList lines READ lines NOTIFY restarted)
    Q_PROPERTY(QVariantMap state READ state NOTIFY changed)
    Q_PROPERTY(QVariantMap stats READ stats NOTIFY recorded)
public:
    explicit Backend(QString path = {});
    QVariantMap state() const;
    QVariantMap stats() const;
    Q_INVOKABLE void train(QString key);
    QStringList lines() const { return rows; }
    Q_INVOKABLE void select(int lesson);
    Q_INVOKABLE void press(QString key);
    Q_INVOKABLE void retry();
    Q_INVOKABLE void pause(bool paused);
signals:
    void changed();
    void restarted();
    void recorded();
private:
    QSettings store;
    QVariantList course, best;
    QVariantList history;
    QMap<QChar,int> hits;
    bool drill = false;
    void finish();
    QStringList rows;
    QMap<QChar,int> misses;
    QElapsedTimer clock;
    qint64 elapsed = 0;
    int lesson = 0, unlocked = 0, row = 0, pos = 0, good = 0, errors = 0;
    bool mistake = false, done = false;
    int accuracy() const;
    QString target() const;
    void start(QString warmup = {});
};
