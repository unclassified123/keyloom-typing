import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material

ApplicationWindow {
    id: win
    width: 960
    height: 720
    minimumWidth: 450
    minimumHeight: 470
    visible: true
    title: "Keyloom"
    color: theme.background
    Material.theme: theme.light ? Material.Light : Material.Dark
    Material.accent: theme.accent
    Material.background: theme.background
    Material.foreground: theme.foreground

    property int mode: 0
    property bool guides: true
    readonly property var s: backend.state
    readonly property var course: backend.course
    readonly property var lesson: course[s.lesson]
    readonly property int firstRow: s.rows.length===7 && s.row===0 ? 0 : s.row - (s.row-s.rows.length%3)%3
    readonly property int stage: Math.floor((s.row-s.rows.length%3)/3)+1
    readonly property color ink: theme.foreground
    readonly property color blue: theme.accent
    readonly property color red: theme.colors.red
    readonly property string mono: "JetBrainsMono Nerd Font"
    readonly property bool compact: height < 665 || width < 760
    readonly property var stats: backend.stats
    readonly property bool digits: s.lesson>=66 || (s.drill && /[0-9!@#$%&()*+_=-]/.test(s.rows.join("")))
    readonly property int unit: Math.floor(Math.min(96,(width-52)/(digits?12:11),
        (height-(compact?220:296))/(digits?7.38:6.46)))
    readonly property real cell: Math.min((practice.width-8)/Math.max(21,...s.rows.map(r=>r.length+1)),
        guides ? unit*(digits?.49:.54) : (height-235)/6,62)
    readonly property string shifted: "!?@#$%&()*_+:"
    readonly property string bases: "1/23457908-=;"
    function duration(ms) {
        let seconds=Math.floor(ms/1000)
        return Math.floor(seconds/60)+":"+number(seconds%60)
    }
    readonly property string keyName: shifted.includes(s.next) && s.next ? bases[shifted.indexOf(s.next)] : s.next.toLowerCase()
    readonly property bool shift: keyName!==s.next
    readonly property bool passed: s.accuracy>=95
    readonly property bool last: s.lesson===course.length-1
    function tint(a) { return Qt.rgba(ink.r,ink.g,ink.b,a) }
    function number(n) { return String(n).padStart(2,"0") }
    function finger(k) {
        const sets=["1qaz","2wsx","3edc","45rfvtgb","67yhnujm","8ik,","9ol.","0-=p;'/"]
        const names=[qsTr("Left little finger"),qsTr("Left ring finger"),qsTr("Left middle finger"),qsTr("Left index finger"),
                     qsTr("Right index finger"),qsTr("Right middle finger"),qsTr("Right ring finger"),qsTr("Right little finger")]
        if (k===" ") return qsTr("Thumb")
        for (let i=0;i<8;i++) if (sets[i].includes(k))
            return (shift ? (i<4 ? "R Shift + " : "L Shift + ") : "") + names[i]
        return ""
    }
    function advance() {
        if (s.drill) { backend.select(s.lesson); mode=3 }
        else if (!passed) backend.retry()
        else if (last) mode=1
        else backend.select(s.lesson+1)
    }
    onActiveChanged: backend.pause(!active)
    onModeChanged: {
        backend.pause(mode!==0)
        if(mode===1) {menu.currentIndex=s.lesson; menu.positionViewAtIndex(s.lesson,ListView.Center)}
    }
    Shortcut {sequence: "Ctrl+Q"; onActivated: Qt.quit()}
    Shortcut {sequence: "Ctrl+W"; onActivated: Qt.quit()}
    Shortcut {sequence: "Ctrl+P"; onActivated: mode=mode===3?0:3}
    Shortcut {sequence: "Ctrl+L"; onActivated: mode=mode===1?0:1}
    Shortcut {sequence: "Ctrl+R"; onActivated: {mode=0; backend.retry()}}
    Shortcut {sequence: "Ctrl+K"; onActivated: guides=!guides}
    Shortcut {sequence: "F1"; onActivated: mode=mode===2?0:2}
    Shortcut {sequence: "Ctrl+?"; onActivated: mode=mode===2?0:2}
    Shortcut {sequence: "Escape"; onActivated: mode=0}

    component Copy: Text {
        color: win.ink
        font.pixelSize: 15
        font.family: "Adwaita Sans"
        textFormat: Text.PlainText
    }
    component Link: Rectangle {
        id: action
        property string label
        property bool solid: false
        signal clicked()
        implicitWidth: caption.width+(win.width<580?12:24)
        implicitHeight: 36
        radius: theme.radius
        color: solid ? win.blue : hit.containsMouse ? win.tint(.09) : "transparent"
        Copy {
            id: caption
            anchors.centerIn: parent
            text: action.label
            font.pixelSize: win.width<580?13:16
            font.weight: Font.Medium
            color: action.solid ? theme.accentForeground : hit.containsMouse ? win.ink : win.tint(.78)
        }
        MouseArea {
            id: hit
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: action.clicked()
        }
    }

    Item {
        anchors.fill: parent
        anchors.margins: compact ? 12 : 20
        focus: true
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        Keys.onPressed: event => {
            if(event.isAutoRepeat || event.modifiers & (Qt.ControlModifier|Qt.AltModifier|Qt.MetaModifier)) return
            const enter=event.key===Qt.Key_Return || event.key===Qt.Key_Enter
            if (mode===1) {
                if(event.key===Qt.Key_Up) menu.currentIndex=Math.max(0,menu.currentIndex-1)
                if(event.key===Qt.Key_Down) menu.currentIndex=Math.min(s.unlocked,menu.currentIndex+1)
                if(enter) {backend.select(menu.currentIndex); mode=0}
            } else if(mode===0) {
                if(s.done) { if(enter) advance() }
                else backend.press(event.text)
            }
            event.accepted=true
        }
        Row {
            height: 36
            spacing: 10
            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Repeater {
                    model:[13,22,17,9]
                    Rectangle {required property int modelData; width:4; height:modelData; radius:2; color:blue; anchors.verticalCenter:parent.verticalCenter}
                }
            }
            Copy {text:"keyloom"; font.pixelSize:22; font.weight:Font.DemiBold; font.letterSpacing:-.7; anchors.verticalCenter:parent.verticalCenter}
        }
        Row {
            anchors.right: parent.right
            Link {visible:mode===0 && !s.done; label:guides?qsTr("Hide keys"):qsTr("Show keys"); onClicked:guides=!guides}
            Link {label:mode===3?qsTr("Back"):qsTr("Progress");onClicked:mode=mode===3?0:3}
            Link {label:mode===1?qsTr("Back"):qsTr("Lessons");onClicked:mode=mode===1?0:1}
            Link {label:mode===2?"×":"?";onClicked:mode=mode===2?0:2}
        }
        Column {
            id: practice
            visible:mode===0 && !s.done
            anchors.centerIn: parent
            width:parent.width
            spacing:compact?7:13
            LayoutMirroring.enabled:false
            LayoutMirroring.childrenInherit:true
            Column {
                anchors.horizontalCenter:parent.horizontalCenter
                spacing:compact?4:9
                Copy {
                    anchors.horizontalCenter:parent.horizontalCenter
                    text:(s.drill?qsTr("KEY DRILL"):qsTr("LESSON %1 / %2").arg(number(s.lesson+1)).arg(course.length))+"    ·    "+[qsTr("WARM-UP"),qsTr("PRACTICE"),qsTr("REVIEW")][stage]
                    color:blue; font.family:mono; font.pixelSize:compact?12:15; font.letterSpacing:1.4
                }
                Copy {anchors.horizontalCenter:parent.horizontalCenter; text:s.drill?qsTr("Targeted practice"):lesson.name; font.pixelSize:compact?24:36; font.weight:Font.DemiBold}
                Copy {
                    width:Math.min(970,practice.width-8); horizontalAlignment:Text.AlignHCenter; wrapMode:Text.WordWrap
                    text:s.drill?qsTr("Practice your chosen key in words from unlocked lessons."):stage===0?qsTr("Warm up with the key you missed most."):stage===2?qsTr("Keep your eyes on the text. Press space at each line break."):lesson.hint; font.pixelSize:compact?14:18; color:tint(.8)
                }
            }
            Column {
                width:parent.width
                spacing:compact?2:6
                topPadding:compact?1:5
                bottomPadding:topPadding
                Repeater {
                    model:backend.lines.slice(firstRow,stage===0?1:firstRow+3)
                    Row {
                        id: line
                        required property int index
                        required property string modelData
                        property int absolute:win.firstRow+index
                        property bool current:absolute===s.row
                        anchors.horizontalCenter:parent.horizontalCenter
                        Repeater {
                            model:(line.modelData+(line.absolute<s.rows.length-1?" ":"")).split("")
                            delegate: Item {
                                required property int index
                                required property string modelData
                                property bool here:line.current && index===s.pos
                                property bool typed:line.absolute<s.row || (line.current && index<s.pos)
                                width:win.cell
                                height:width*1.65
                                Copy {
                                    anchors.centerIn:parent
                                    text:modelData===" " && here ? "␣" : modelData
                                    font.family:mono; font.pixelSize:parent.width*1.53
                                    color:here?(s.wrong?red:blue):typed?ink:tint(line.current?.65:.44)
                                }
                                Rectangle {visible:here; width:parent.width*.9; height:2; anchors.bottom:parent.bottom; color:s.wrong?red:blue}
                            }
                        }
                    }
                }
            }
            Column {
                visible:guides
                anchors.horizontalCenter:parent.horizontalCenter
                spacing:3
                Repeater {
                    model:(digits?["1234567890-="]:[]).concat(["qwertyuiop","asdfghjkl;'","zxcvbnm,./"," "])
                    Row {
                        id: strip
                        required property string modelData
                        required property int index
                        anchors.horizontalCenter:parent.horizontalCenter
                        anchors.horizontalCenterOffset:(digits?[0,-.75,0,0,0]:[-.75,0,0,0])[index]*unit
                        spacing:3
                        Repeater {
                            model:strip.modelData.split("")
                            Rectangle {
                                required property string modelData
                                property bool lit:keyName===modelData
                                property bool fresh:!s.drill && lesson.keys.includes(modelData)
                                width:modelData===" "?unit*5:unit-3
                                height:modelData===" "?unit*.55:unit*.84
                                radius:Math.min(5,theme.radius)
                                color:lit?(s.wrong?red:blue):fresh?Qt.alpha(blue,.19):tint(.067)
                                Copy {
                                    anchors.centerIn:parent
                                    text:modelData===" "?qsTr("space"):lit && shift?s.next:modelData
                                    font.family:mono; font.pixelSize:Math.max(11,unit*(modelData===" "?.3:.41))
                                    color:lit?theme.accentForeground:fresh?blue:tint(.68)
                                }
                                Rectangle {
                                    visible:modelData==="f" || modelData==="j"
                                    anchors.horizontalCenter:parent.horizontalCenter; anchors.bottom:parent.bottom; anchors.bottomMargin:2
                                    width:9; height:2; color:lit?theme.accentForeground:blue
                                }
                            }
                        }
                    }
                }
            }
            Copy {
                anchors.horizontalCenter:parent.horizontalCenter
                color:s.wrong?red:blue
                font.pixelSize:compact?15:19
                text:(s.wrong?qsTr("Try again")+"   ·   ":"")+(s.next===" "?qsTr("Space"):s.next)+"   ·   "+finger(keyName)
            }
        }
        Column {
            visible:mode===0 && !s.done
            anchors.bottom:parent.bottom; width:parent.width
            spacing:compact?6:11
            Rectangle {
                height:4; width:parent.width; color:tint(.12)
                Rectangle {height:4; width:parent.width*s.good/s.total; color:blue}
            }
            Row {
                width:parent.width
                Repeater {
                    model:[s.good+" / "+s.total, (s.ms>1500?s.wpm:"–")+" wpm",
                           s.accuracy+"% "+qsTr("accuracy"),s.errors+" "+qsTr("misses"),s.drill?qsTr("Key drill"):qsTr("95% to pass")]
                    Copy {
                        required property int index
                        required property string modelData
                        visible:win.width>=590 || index<4
                        width:parent.width/(win.width>=590?5:4)
                        text:modelData; font.pixelSize:win.width<590?13:compact?15:18
                        color:index===2?(s.accuracy<95?red:blue):tint(.85)
                        horizontalAlignment:Text.AlignHCenter
                    }
                }
            }
        }
        Column {
            anchors.centerIn:parent
            visible:mode===0 && s.done
            spacing:compact?13:26
            property var previous: s.done && !s.drill ? stats.recent.slice(1).find(item=>item.lesson===s.lesson) : null
            id:results
            Copy {anchors.horizontalCenter:parent.horizontalCenter; text:s.drill?qsTr("Targeted practice"):lesson.name; color:blue; font.pixelSize:17}
            Copy {
                anchors.horizontalCenter:parent.horizontalCenter
                text:s.drill?qsTr("Drill complete"):passed?(last?qsTr("Course complete"):qsTr("Lesson complete")):qsTr("One more round")
                font.pixelSize:compact?29:43; font.weight:Font.DemiBold
            }
            Row {
                anchors.horizontalCenter:parent.horizontalCenter
                spacing:compact?17:46
                Repeater {
                    model:[s.accuracy+"%",s.wpm,s.errors,duration(s.ms)]
                    Column {
                        required property int index
                        required property var modelData
                        Copy {text:modelData; color:blue; font.family:mono; font.pixelSize:compact?25:47; anchors.horizontalCenter:parent.horizontalCenter}
                        Copy {text:[qsTr("accuracy"),"wpm",qsTr("misses"),qsTr("Time")][index]; color:tint(.7); anchors.horizontalCenter:parent.horizontalCenter}
                    }
                }
            }
            Copy {
                visible:!!results.previous
                anchors.horizontalCenter:parent.horizontalCenter
                text:results.previous?qsTr("Previous attempt   ·   %1% accuracy   ·   %2 wpm").arg(results.previous.accuracy).arg(results.previous.wpm):""
                color:tint(.8)
            }
            Copy {
                visible:s.errors>0
                anchors.horizontalCenter:parent.horizontalCenter
                text:qsTr("Most missed   ·   %1   ×   %2").arg(s.weak===" "?qsTr("Space"):s.weak).arg(s.peak)
                font.pixelSize:compact?15:19
            }
            Copy {
                anchors.horizontalCenter:parent.horizontalCenter
                width:Math.min(420,win.width-70); horizontalAlignment:Text.AlignHCenter; wrapMode:Text.WordWrap
                text:s.drill?qsTr("Review your key accuracy in Progress."):passed?(last?qsTr("You can now revisit any lesson."):qsTr("Up next   ·   %1").arg(course[s.lesson+1].name)):
                     qsTr("Aim for 95%. Start with extra practice on %1.").arg(s.weak===" "?qsTr("Space"):s.weak)
            }
            Row {
                anchors.horizontalCenter:parent.horizontalCenter
                spacing:16
                Link {visible:passed || s.drill; label:qsTr("Repeat"); onClicked:backend.retry()}
                Link {solid:true; label:(s.drill?qsTr("Progress"):passed?(last?qsTr("Lessons"):qsTr("Next lesson")):qsTr("Try again"))+"    ↵"; onClicked:advance()}
            }
        }
        Column {
            visible:mode===1
            anchors.centerIn:parent; width:Math.min(parent.width,900); height:parent.height-95; spacing:14
            Copy {text:qsTr("Lessons"); font.pixelSize:26; font.bold:true}
            Copy {text:qsTr("Reach 95% accuracy to unlock the next lesson."); color:tint(.72)}
            ListView {
                id:menu
                width:parent.width; height:parent.height-85; clip:true; model:course
                onVisibleChanged:if(visible) currentIndex=s.lesson
                ScrollBar.vertical:ScrollBar {}
                delegate:Rectangle {
                    id:entry
                    required property int index
                    required property var modelData
                    property bool locked:index>s.unlocked
                    width:menu.width; height:47
                    color:ListView.isCurrentItem?Qt.alpha(blue,.14):hover.containsMouse?tint(.06):"transparent"
                    opacity:locked?.55:1
                    Copy {x:12; anchors.verticalCenter:parent.verticalCenter; text:number(entry.index+1); color:blue; font.family:mono}
                    Copy {x:55; anchors.verticalCenter:parent.verticalCenter; text:entry.modelData.name; font.pixelSize:compact?14:18}
                    Copy {visible:menu.width>610; x:parent.width*.47; anchors.verticalCenter:parent.verticalCenter; color:tint(.7)
                        text:entry.index<12?qsTr("Home row"):entry.index<24?qsTr("Upper row"):entry.index<36?qsTr("Lower row"):entry.index<44?qsTr("Sentences"):entry.index<66?qsTr("Word patterns"):entry.index<78?qsTr("Numbers & symbols"):qsTr("Passages")}
                    Copy {x:parent.width-148; anchors.verticalCenter:parent.verticalCenter; text:entry.modelData.keys; font.family:mono; color:tint(.69)}
                    Copy {anchors.right:parent.right; anchors.rightMargin:20; anchors.verticalCenter:parent.verticalCenter
                        text:entry.locked?qsTr("Locked"):s.best[entry.index]?s.best[entry.index]+"%":qsTr("Start"); color:entry.locked?ink:blue}
                    MouseArea {id:hover; enabled:!entry.locked; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                        onClicked:{backend.select(entry.index);mode=0}}
                }
            }
        }
        Column {
            visible:mode===2; anchors.centerIn:parent; spacing:14
            Copy {text:qsTr("Shortcuts"); font.pixelSize:26; font.bold:true}
            Repeater {
                model:[qsTr("View progress"),qsTr("Choose a lesson"),qsTr("Restart lesson"),qsTr("Toggle keyboard"),qsTr("Continue after a lesson"),qsTr("Shortcuts"),qsTr("Back"),qsTr("Quit")]
                Row {
                    required property string modelData
                    required property int index
                    Copy {width:110; color:blue; font.family:mono; text:["Ctrl P","Ctrl L","Ctrl R","Ctrl K","Enter","F1","Esc","Ctrl Q"][index]}
                    Copy {text:modelData}
                }
            }
            Copy {text:qsTr("Press space between lines. Retry a missed key directly.");font.pixelSize:14;color:tint(.75)}
        }
        Flickable {
            id: dashboard
            visible:mode===3
            anchors.fill:parent; anchors.topMargin:52
            contentHeight:report.height+20; clip:true; boundsBehavior:Flickable.StopAtBounds
            ScrollBar.vertical:ScrollBar {}
            Column {
                id:report
                width:Math.min(dashboard.width-24,1060); anchors.horizontalCenter:parent.horizontalCenter
                spacing:15
                property bool speed:true
                property bool history:false
                property var attempts:stats.recent.slice(0,width<600?8:width<830?12:16).reverse()
                property int highest:Math.max(1,...attempts.map(item=>item.wpm))
                Row {
                    width:parent.width
                    Copy {text:qsTr("Progress"); font.pixelSize:compact?24:32; font.bold:true; width:parent.width-counter.width}
                    Copy {id:counter; anchors.verticalCenter:parent.verticalCenter; text:qsTr("%1 / %2 lessons passed").arg(stats.passed).arg(course.length);color:blue}
                }
                Rectangle {width:parent.width; height:5; color:tint(.12)
                    Rectangle {height:5; width:parent.width*stats.passed/course.length; color:blue}}
                Copy {visible:!stats.recent.length; text:qsTr("Finish a lesson to see your speed, accuracy and key breakdown.");width:parent.width;wrapMode:Text.Wrap}
                Row {
                    width:parent.width; visible:stats.recent.length>0
                    Repeater {
                        model:[stats.avg,stats.accuracy+"%",duration(stats.time),stats.peak,stats.miss]
                        Column {
                            required property int index
                            required property var modelData
                            width:report.width/5
                            Copy {text:modelData; font.pixelSize:report.width<600?19:32; font.family:mono; color:blue}
                            Copy {text:[qsTr("Avg wpm"),qsTr("Accuracy"),qsTr("Time"),qsTr("Best wpm"),qsTr("Misses")][index];font.pixelSize:report.width<600?13:16;color:tint(.73)}
                        }
                    }
                }
                Copy {visible:stats.recent.length>0; text:qsTr("Completed attempts: %1   ·   Red bars mark accuracy below 95%").arg(stats.recent.length);width:parent.width;wrapMode:Text.Wrap; color:tint(.62);font.pixelSize:14}
                Row {
                    visible:stats.recent.length>0
                    Copy {text:qsTr("Recent attempts");width:report.width-buttons.width;anchors.verticalCenter:parent.verticalCenter;font.pixelSize:compact?17:21;font.bold:true}
                    Row {
                        id:buttons
                        Link {label:"WPM";solid:report.speed;onClicked:report.speed=true}
                        Link {label:qsTr("Accuracy");solid:!report.speed;onClicked:report.speed=false}
                    }
                }
                Row {
                    visible:stats.recent.length>0
                    height:compact?105:145
                    Repeater {
                        model:report.attempts
                        Item {
                            required property var modelData
                            required property int index
                            width:Math.min(84,report.width/report.attempts.length)
                            height:parent.height
                            Rectangle {
                                id:bar
                                anchors.bottom:parent.bottom; anchors.horizontalCenter:parent.horizontalCenter
                                width:parent.width*.72
                                height:Math.max(2,(parent.height-24)*(report.speed?modelData.wpm/report.highest:modelData.accuracy/100))
                                color:modelData.accuracy<95?red:blue
                                opacity:index===report.attempts.length-1?1:.63
                            }
                            Copy {anchors.bottom:bar.top; anchors.bottomMargin:3; anchors.horizontalCenter:bar.horizontalCenter
                                text:report.speed?modelData.wpm:modelData.accuracy+"%";font.family:mono;font.pixelSize:13}
                        }
                    }
                }
                Row {
                    visible:stats.recent.length>0
                    Link {label:qsTr("Key breakdown"); solid:!report.history; onClicked:report.history=false}
                    Link {label:qsTr("Attempt history");solid:report.history; onClicked:report.history=true}
                }
                Column {
                    visible:!report.history && stats.recent.length>0; width:parent.width
                    Copy {text:qsTr("Most missed first. Select a key to start a separate drill.");color:tint(.75);height:34;font.pixelSize:14}
                    Repeater {
                        model:stats.ranked
                        Rectangle {
                            required property var modelData
                            width:report.width; height:46; color:tap.containsMouse?tint(.1):"transparent"
                            Rectangle {width:parent.width;height:1;color:tint(.10)}
                            Copy {anchors.verticalCenter:parent.verticalCenter; text:modelData.key===" "?qsTr("Space"):modelData.key; font.family:mono;color:blue}
                            Rectangle {
                                x:64; width:parent.width*.31-50; height:7; color:tint(.12); anchors.verticalCenter:parent.verticalCenter
                                Rectangle {height:7;width:parent.width*modelData.accuracy/100;color:modelData.accuracy<95?red:blue}
                            }
                            Copy {x:parent.width*.36; anchors.verticalCenter:parent.verticalCenter;text:modelData.accuracy+"%";font.family:mono}
                            Copy {x:parent.width*.51; anchors.verticalCenter:parent.verticalCenter;text:qsTr("%1 misses / %2").arg(modelData.miss).arg(modelData.n);font.pixelSize:compact?13:16}
                            Copy {anchors.right:parent.right; anchors.verticalCenter:parent.verticalCenter;text:qsTr("Drill →");color:blue}
                            MouseArea {id:tap; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                                onClicked:{backend.train(modelData.key);mode=0}}
                        }
                    }
                }
                Column {
                    visible:report.history; width:parent.width
                    Repeater {
                        model:stats.recent
                        Item {
                            required property var modelData
                            width:report.width; height:compact?60:47
                            Rectangle {width:parent.width;height:1;color:tint(.1)}
                            Copy {y:compact?5:13;text:modelData.date;color:tint(.7); font.pixelSize:14}
                            Copy {x:compact?0:parent.width*.22;y:compact?29:12;text:modelData.lesson<0?qsTr("Key drill"):course[modelData.lesson].name}
                            Copy {anchors.right:parent.right; anchors.verticalCenter:parent.verticalCenter; font.family:mono; font.pixelSize:compact?13:15
                                text:modelData.wpm+" wpm    "+modelData.accuracy+"%    "+duration(modelData.ms)}
                        }
                    }
                }
            }
        }

        Copy {visible:s.saveError; anchors.bottom:parent.bottom; text:qsTr("Could not save progress."); color:red}
    }
}
