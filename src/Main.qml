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
    readonly property bool compact: height < 665 || width < 620
    readonly property int unit: Math.min(42,(width-56)/11,(height-304)/5)
    readonly property string keyName: s.next==="?" ? "/" : s.next.toLowerCase()
    readonly property bool shift: s.next==="?" || keyName!==s.next
    readonly property bool passed: s.accuracy>=95
    readonly property bool last: s.lesson===course.length-1
    function tint(a) { return Qt.rgba(ink.r,ink.g,ink.b,a) }
    function number(n) { return String(n).padStart(2,"0") }
    function finger(k) {
        const sets=["qaz","wsx","edc","rfvtgb","yhnujm","ik,","ol.","p;'/"]
        const names=[qsTr("Left little finger"),qsTr("Left ring finger"),qsTr("Left middle finger"),qsTr("Left index finger"),
                     qsTr("Right index finger"),qsTr("Right middle finger"),qsTr("Right ring finger"),qsTr("Right little finger")]
        if (k===" ") return qsTr("Thumb")
        for (let i=0;i<8;i++) if (sets[i].includes(k))
            return (shift ? (i<4 ? "R Shift + " : "L Shift + ") : "") + names[i]
        return ""
    }
    function advance() {
        if (!passed) backend.retry()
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
        implicitWidth: caption.width+24
        implicitHeight: 36
        radius: theme.radius
        color: solid ? win.blue : hit.containsMouse ? win.tint(.09) : "transparent"
        Copy {
            id: caption
            anchors.centerIn: parent
            text: action.label
            font.pixelSize: 14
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
        anchors.margins: compact ? 14 : 32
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
            Link {label:mode===1?qsTr("Back"):qsTr("Lessons");onClicked:mode=mode===1?0:1}
            Link {label:mode===2?"×":"?";onClicked:mode=mode===2?0:2}
        }
        Column {
            id: practice
            visible:mode===0 && !s.done
            anchors.centerIn: parent
            width:parent.width
            spacing:compact?10:21
            LayoutMirroring.enabled:false
            LayoutMirroring.childrenInherit:true
            Column {
                anchors.horizontalCenter:parent.horizontalCenter
                spacing:compact?4:9
                Copy {
                    anchors.horizontalCenter:parent.horizontalCenter
                    text:qsTr("LESSON %1 / %2").arg(number(s.lesson+1)).arg(course.length)+"    ·    "+[qsTr("WARM-UP"),qsTr("PRACTICE"),qsTr("REVIEW")][stage]
                    color:blue; font.family:mono; font.pixelSize:12; font.letterSpacing:1.6
                }
                Copy {anchors.horizontalCenter:parent.horizontalCenter; text:lesson.name; font.pixelSize:compact?22:30; font.weight:Font.DemiBold}
                Copy {
                    width:Math.min(600,practice.width-8); horizontalAlignment:Text.AlignHCenter; wrapMode:Text.WordWrap
                    text:stage===0?qsTr("Warm up with the key you missed most."):stage===2?qsTr("Keep your eyes on the text. Press space at each line break."):lesson.hint; font.pixelSize:compact?14:16; color:tint(.8)
                }
            }
            Column {
                width:parent.width
                spacing:compact?4:10
                topPadding:compact?1:12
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
                                width:Math.min(22,(practice.width-10)/29,(win.height-328)/7.4)
                                height:width*1.65
                                Copy {
                                    anchors.centerIn:parent
                                    text:modelData===" " && here ? "␣" : modelData
                                    font.family:mono; font.pixelSize:parent.width*1.45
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
                    model:["qwertyuiop","asdfghjkl;'","zxcvbnm,./"," "]
                    Row {
                        id: strip
                        required property string modelData
                        required property int index
                        anchors.horizontalCenter:parent.horizontalCenter
                        anchors.horizontalCenterOffset:[-.75,0,0,0][index]*unit
                        spacing:3
                        Repeater {
                            model:strip.modelData.split("")
                            Rectangle {
                                required property string modelData
                                property bool lit:keyName===modelData
                                property bool fresh:lesson.keys.includes(modelData)
                                width:modelData===" "?unit*5:unit-3
                                height:strip.index===3?unit*.55:unit*.84
                                radius:Math.min(5,theme.radius)
                                color:lit?(s.wrong?red:blue):fresh?Qt.alpha(blue,.19):tint(.067)
                                Copy {
                                    anchors.centerIn:parent
                                    text:modelData===" "?qsTr("space"):modelData
                                    font.family:mono; font.pixelSize:Math.max(11,unit*(strip.index===3?.3:.41))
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
                font.pixelSize:14
                text:(s.wrong?qsTr("Try again")+"   ·   ":"")+(s.next===" "?qsTr("Space"):s.next)+"   ·   "+finger(keyName)
            }
        }
        Row {
            visible:mode===0 && !s.done
            anchors.bottom:parent.bottom; anchors.horizontalCenter:parent.horizontalCenter
            spacing:24
            Copy {text:qsTr("Ctrl R   restart"); color:tint(.6); font.pixelSize:13}
            Copy {text:qsTr("95% to pass"); color:tint(.6); font.pixelSize:13}
            Copy {text:s.accuracy+"% "+qsTr("accuracy"); color:s.accuracy<95?red:blue; font.pixelSize:13}
        }
        Column {
            anchors.centerIn:parent
            visible:mode===0 && s.done
            spacing:24
            Copy {anchors.horizontalCenter:parent.horizontalCenter; text:lesson.name; color:blue; font.pixelSize:17}
            Copy {
                anchors.horizontalCenter:parent.horizontalCenter
                text:passed?(last?qsTr("Course complete"):qsTr("Lesson complete")):qsTr("One more round")
                font.pixelSize:32; font.weight:Font.DemiBold
            }
            Row {
                anchors.horizontalCenter:parent.horizontalCenter
                spacing:36
                Repeater {
                    model:[s.accuracy+"%",s.wpm,s.errors]
                    Column {
                        required property int index
                        required property var modelData
                        Copy {text:modelData; color:blue; font.family:mono; font.pixelSize:32; anchors.horizontalCenter:parent.horizontalCenter}
                        Copy {text:[qsTr("accuracy"),"wpm",qsTr("misses")][index]; color:tint(.7); anchors.horizontalCenter:parent.horizontalCenter}
                    }
                }
            }
            Copy {
                anchors.horizontalCenter:parent.horizontalCenter
                width:Math.min(420,win.width-70); horizontalAlignment:Text.AlignHCenter; wrapMode:Text.WordWrap
                text:passed?(last?qsTr("You can now revisit any lesson."):qsTr("Up next   ·   %1").arg(course[s.lesson+1].name)):
                     qsTr("Aim for 95%. Start with extra practice on %1.").arg(s.weak===" "?qsTr("Space"):s.weak)
            }
            Row {
                anchors.horizontalCenter:parent.horizontalCenter
                spacing:16
                Link {visible:passed; label:qsTr("Repeat"); onClicked:backend.retry()}
                Link {solid:true; label:(passed?(last?qsTr("Lessons"):qsTr("Next lesson")):qsTr("Try again"))+"    ↵"; onClicked:advance()}
            }
        }
        Column {
            visible:mode===1
            anchors.centerIn:parent; width:Math.min(parent.width,580); height:parent.height-95; spacing:14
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
                    Copy {x:55; anchors.verticalCenter:parent.verticalCenter; text:entry.modelData.name}
                    Copy {x:parent.width-175; anchors.verticalCenter:parent.verticalCenter; text:entry.modelData.keys; font.family:mono; color:tint(.69)}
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
                model:[qsTr("Choose a lesson"),qsTr("Restart lesson"),qsTr("Toggle keyboard"),qsTr("Continue after a lesson"),qsTr("Shortcuts"),qsTr("Back"),qsTr("Quit")]
                Row {
                    required property string modelData
                    required property int index
                    Copy {width:110; color:blue; font.family:mono; text:["Ctrl L","Ctrl R","Ctrl K","Enter","F1","Esc","Ctrl Q"][index]}
                    Copy {text:modelData}
                }
            }
            Copy {text:qsTr("Press space between lines. Retry a missed key directly.");font.pixelSize:14;color:tint(.75)}
        }
        Copy {visible:s.saveError; anchors.bottom:parent.bottom; text:qsTr("Could not save progress."); color:red}
    }
}
