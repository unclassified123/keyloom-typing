#include "backend.h"
#include <QFile>
#include <QStandardPaths>

Backend::Backend(QString path)
    : store(path.isEmpty() ? QStandardPaths::writableLocation(QStandardPaths::AppDataLocation)
                             + "/progress.ini" : path, QSettings::IniFormat) {
    QFile data(":/course.txt");
    if (!data.open(QIODevice::ReadOnly)) qFatal("Missing course");
    while (!data.atEnd()) {
        auto parts = QString::fromUtf8(data.readLine()).trimmed().split('|');
        course.append(QVariantMap{{"name",parts[0]}, {"keys",parts[1]}, {"hint",parts[2]},
                                  {"rows",parts.mid(3)}});
        best.append(store.value(QString::number(best.size()),0).toInt());
    }
    while (unlocked+1 < course.size() && best[unlocked].toInt() >= 95) ++unlocked;
    select(unlocked);
}

QString Backend::target() const {
    return rows[row] + (row+1 < rows.size() ? " " : "");
}
int Backend::accuracy() const {
    return good+errors ? 100*good/(good+errors) : 100;
}
QVariantMap Backend::state() const {
    auto ms = elapsed + (clock.isValid() ? clock.elapsed() : 0);
    QString weak;
    int peak = 0;
    for (auto i = misses.cbegin(); i != misses.cend(); ++i)
        if (i.value() > peak) { peak = i.value(); weak = i.key(); }
    return {{"lesson",lesson},{"unlocked",unlocked},{"best",best},{"rows",rows},{"row",row},
            {"pos",pos},{"good",good},{"errors",errors},{"wrong",mistake},{"done",done},
            {"next",done ? QString() : target().mid(pos,1)},{"accuracy",accuracy()},
            {"weak",weak},{"wpm",ms ? qRound(12000.0*good/ms) : 0},
            {"saveError",store.status()!=QSettings::NoError}};
}
void Backend::select(int index) {
    if (index < 0 || index > unlocked) return;
    lesson = index;
    start();
}
void Backend::start(QString warmup) {
    rows = course[lesson].toMap()["rows"].toStringList();
    if (!warmup.isEmpty()) rows.prepend(warmup);
    elapsed = good = errors = row = pos = 0;
    clock.invalidate();
    misses.clear();
    mistake = done = false;
    emit restarted();
    emit changed();
}
void Backend::retry() {
    QString drill;
    if (done && accuracy()<95) {
        const auto key = state()["weak"].toString();
        QStringList groups;
        for (const auto &line : course[lesson].toMap()["rows"].toStringList())
            for (const auto &word : line.split(' '))
                if (key==" " || word.contains(key)) groups << word;
        if (!groups.isEmpty())
            for (int i=0; drill.size()<15; ++i)
                drill += (i ? " " : "") + groups[i%groups.size()];
    }
    start(drill);
}
void Backend::pause(bool paused) {
    if (paused && clock.isValid()) {
        elapsed += clock.elapsed();
        clock.invalidate();
    }
}
void Backend::press(QString key) {
    if (done || key.size()!=1 || !key[0].isPrint()) return;
    if (!clock.isValid()) clock.start();
    auto line = target();
    mistake = key[0]!=line[pos];
    if (mistake) {
        ++errors;
        ++misses[line[pos]];
    } else {
        ++good;
        if (++pos == line.size()) {
            if (row+1 < rows.size()) { ++row; pos=0; }
            else {
                done = true;
                pause(true);
                if (accuracy()>=95 && lesson==unlocked && unlocked+1<course.size()) ++unlocked;
                best[lesson] = qMax(accuracy(),best[lesson].toInt());
                store.setValue(QString::number(lesson),best[lesson]);
                store.sync();
            }
        }
    }
    emit changed();
}
