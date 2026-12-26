#include "backend.h"
#include <QFile>
#include <QDateTime>
#include <QJsonDocument>
#include <algorithm>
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
        // Original lessons now occupy even indices. Preserve the old keys for rollback.
        int i = best.size();
        int old = i < 44 && i%2==0 ? store.value(QString::number(i/2),0).toInt() : 0;
        best.append(store.value("scores/"+QString::number(i),old).toInt());
    }
    history = QJsonDocument::fromJson(store.value("attempts").toByteArray()).toVariant().toList();
    for (int i=0;i<22 && store.value(QString::number(i)).toInt()>=95;++i)
        unlocked = 2*i+2;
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
    return {{"drill",drill},{"total",rows.join(' ').size()},{"ms",ms},{"lesson",lesson},{"unlocked",unlocked},{"best",best},{"rows",rows},{"row",row},
            {"pos",pos},{"good",good},{"errors",errors},{"wrong",mistake},{"done",done},
            {"next",done ? QString() : target().mid(pos,1)},{"accuracy",accuracy()},
            {"peak",peak},{"weak",weak},{"wpm",ms ? qRound(12000.0*good/ms) : 0},
            {"saveError",store.status()!=QSettings::NoError}};
}
void Backend::select(int index) {
    if (index < 0 || index > unlocked) return;
    drill = false;
    lesson = index;
    start();
}
void Backend::start(QString warmup) {
    if (!drill) rows = course[lesson].toMap()["rows"].toStringList();
    if (!warmup.isEmpty()) rows.prepend(warmup);
    elapsed = good = errors = row = pos = 0;
    clock.invalidate();
    hits.clear();
    misses.clear();
    mistake = done = false;
    emit restarted();
    emit changed();
}
void Backend::retry() {
    QString warm;
    if (!drill && done && accuracy()<95) {
        const auto key = state()["weak"].toString();
        QStringList groups;
        for (const auto &line : course[lesson].toMap()["rows"].toStringList())
            for (const auto &word : line.split(' '))
                if (key==" " || word.contains(key)) groups << word;
        if (!groups.isEmpty())
            for (int i=0; warm.size()<15; ++i) {
                QString next = groups[i%groups.size()];
                if (warm.size()+next.size()>26) break;
                warm += (i ? " " : "") + next;
            }
    }
    start(warm);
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
        ++hits[line[pos]];
        ++good;
        if (++pos == line.size()) {
            if (row+1 < rows.size()) { ++row; pos=0; }
            else {
                done = true;
                pause(true);
                finish();
            }
        }
    }
    emit changed();
}

void Backend::finish() {
    if (!drill) {
        if (accuracy()>=95 && lesson==unlocked && unlocked+1<course.size()) ++unlocked;
        best[lesson] = qMax(accuracy(),best[lesson].toInt());
        store.setValue("scores/"+QString::number(lesson),best[lesson]);
    }
    QVariantMap keys;
    for (auto i=hits.cbegin(); i!=hits.cend(); ++i)
        keys.insert(QString(i.key()),QVariantList{i.value(),misses.value(i.key())});
    history.append(QVariantMap{{"date",QDateTime::currentDateTime().toString("dd MMM  HH:mm")},
        {"lesson",drill?-1:lesson},{"ms",elapsed},{"good",good},{"miss",errors},
        {"accuracy",accuracy()},{"wpm",elapsed?qRound(12000.0*good/elapsed):0},{"keys",keys}});
    if (history.size()>100) history.removeFirst();
    store.setValue("attempts",QJsonDocument::fromVariant(history).toJson(QJsonDocument::Compact));
    store.sync();
    emit recorded();
}

QVariantMap Backend::stats() const {
    int correct=0, wrong=0, peak=0, passed=0;
    qint64 time=0;
    QMap<QString,int> counts, missesByKey;
    QVariantList recent, ranked;
    for (const auto &score : best) passed += score.toInt()>=95;
    for (const auto &entry : history) {
        auto attempt=entry.toMap();
        time += attempt["ms"].toLongLong();
        correct += attempt["good"].toInt();
        wrong += attempt["miss"].toInt();
        peak = qMax(peak,attempt["wpm"].toInt());
        auto keys=attempt.take("keys").toMap();
        for (auto i=keys.cbegin();i!=keys.cend();++i) {
            auto pair=i.value().toList();
            if (pair.size()!=2) continue;
            counts[i.key()] += pair[0].toInt()+pair[1].toInt();
            missesByKey[i.key()] += pair[1].toInt();
        }
        recent.prepend(attempt);
    }
    for (auto i=counts.cbegin();i!=counts.cend();++i) {
        int n=i.value(), m=missesByKey[i.key()];
        ranked.append(QVariantMap{{"key",i.key()},{"n",n},{"miss",m},
            {"accuracy",n?100*(n-m)/n:0}});
    }
    std::stable_sort(ranked.begin(),ranked.end(),[](const QVariant &a,const QVariant &b){
        auto x=a.toMap(),y=b.toMap();
        if (x["miss"]!=y["miss"]) return x["miss"].toInt()>y["miss"].toInt();
        return x["accuracy"].toInt()<y["accuracy"].toInt();
    });
    return {{"recent",recent},{"ranked",ranked},{"peak",peak},{"time",time},{"passed",passed},
        {"correct",correct},{"miss",wrong},{"avg",time?qRound(correct*12000.0/time):0},
        {"accuracy",correct?100*correct/(correct+wrong):0}};
}

void Backend::train(QString key) {
    if (key.size()!=1) return;
    QStringList words;
    for (int i=unlocked;i>=0 && words.size()<60;--i) {
        for (const auto &line : course[i].toMap()["rows"].toStringList())
            for (const auto &word : line.split(' ',Qt::SkipEmptyParts))
                if ((key==" " || word.contains(key)) && !words.contains(word)) words << word;
    }
    if (words.isEmpty()) return;
    drill=true;
    rows.clear();
    int idx=0;
    for (int line=0;line<6;++line) {
        QString text;
        while (text.size()<18) {
            auto word=words[idx%words.size()];
            if (text.size()+word.size()>26) break;
            text+=(text.isEmpty()?"":" ")+word;
            ++idx;
        }
        rows << text;
    }
    start();
}
