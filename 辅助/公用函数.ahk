#Include *i %A_ScriptDir%\辅助\UIA_Interface.ahk
#Include *i %A_ScriptDir%\UIA_Interface.ahk
#Include *i %A_ScriptDir%\辅助\WPS文件对话框.ahk
#Include *i %A_ScriptDir%\WPS文件对话框.ahk

;跳转完成后，将目标窗口中的文件列表按修改时间排序。
;标准 Windows 文件窗口直接发送隐藏的文件视图命令，非标准窗口再使用 UI Automation 兜底。
获取菜单项位置(MenuHandle, TextPattern) {
    ItemCount := DllCall("GetMenuItemCount", "Ptr", MenuHandle, "Int")
    Loop, %ItemCount% {
        Position := A_Index - 1
        VarSetCapacity(MenuTextBuffer, 1024, 0)
        DllCall("GetMenuStringW", "Ptr", MenuHandle, "UInt", Position, "Ptr", &MenuTextBuffer, "Int", 512, "UInt", 0x400)
        MenuText := StrGet(&MenuTextBuffer, "UTF-16")
        if RegExMatch(MenuText, TextPattern)
            Return Position
    }
    Return -1
}

设置文件视图菜单透明(MenuHwnd) {
    static GWL_EXSTYLE := -20
    static WS_EX_LAYERED := 0x80000
    static LWA_ALPHA := 0x2
    GetWindowLongFunction := A_PtrSize = 8 ? "GetWindowLongPtr" : "GetWindowLong"
    SetWindowLongFunction := A_PtrSize = 8 ? "SetWindowLongPtr" : "SetWindowLong"
    ExStyle := DllCall(GetWindowLongFunction, "Ptr", MenuHwnd, "Int", GWL_EXSTYLE, "Ptr")
    if !(ExStyle & WS_EX_LAYERED)
        DllCall(SetWindowLongFunction, "Ptr", MenuHwnd, "Int", GWL_EXSTYLE, "Ptr", ExStyle | WS_EX_LAYERED, "Ptr")
    DllCall("SetLayeredWindowAttributes", "Ptr", MenuHwnd, "UInt", 0, "UChar", 0, "UInt", LWA_ALPHA)
}

隐藏文件视图菜单事件(Hook, Event, MenuHwnd, ObjectId, ChildId, EventThread, EventTime) {
    if MenuHwnd
        设置文件视图菜单透明(MenuHwnd)
}

安装文件视图菜单隐藏钩子(ShellViewHwnd, ByRef CallbackAddress) {
    WinGet, TargetProcessId, PID, ahk_id %ShellViewHwnd%
    CallbackAddress := RegisterCallback("隐藏文件视图菜单事件", "Fast")
    Return DllCall("SetWinEventHook"
        , "UInt", 0x0006 ; EVENT_SYSTEM_MENUPOPUPSTART
        , "UInt", 0x0006
        , "Ptr", 0
        , "Ptr", CallbackAddress
        , "UInt", TargetProcessId
        , "UInt", 0
        , "UInt", 0 ; WINEVENT_OUTOFCONTEXT
        , "Ptr")
}

卸载文件视图菜单隐藏钩子(MenuHook, CallbackAddress) {
    if MenuHook
        DllCall("UnhookWinEvent", "Ptr", MenuHook)
    if CallbackAddress
        DllCall("GlobalFree", "Ptr", CallbackAddress)
}

读取文件视图排序匹配状态(ShellViewHwnd, SortDirection, ByRef DateMatches, ByRef DirectionMatches) {
    DateMatches := false
    DirectionMatches := false

    ;只打开全透明的根菜单读取勾选位，不打开排序子菜单。
    SendMessage, 0x111, 0x7023, 0,, ahk_id %ShellViewHwnd% ; FCIDM_SHVIEW_DESELECTALL
    PostMessage, 0x7B, %ShellViewHwnd%, -1,, ahk_id %ShellViewHwnd% ; WM_CONTEXTMENU

    RootMenuHwnd := 0
    RootMenu := 0
    SortPosition := -1
    Loop, 30 {
        WinGet, MenuList, List, ahk_class #32768
        Loop, %MenuList% {
            CandidateHwnd := MenuList%A_Index%
            SendMessage, 0x1E1, 0, 0,, ahk_id %CandidateHwnd% ; MN_GETHMENU
            CandidateMenu := ErrorLevel
            CandidateSortPosition := 获取菜单项位置(CandidateMenu, "i)^(排序方式|Sort by)")
            if (CandidateSortPosition >= 0) {
                设置文件视图菜单透明(CandidateHwnd)
                RootMenuHwnd := CandidateHwnd
                RootMenu := CandidateMenu
                SortPosition := CandidateSortPosition
                Break
            }
        }
        if RootMenuHwnd
            Break
        Sleep, 25
    }
    if !RootMenuHwnd
        Return false

    SortMenu := DllCall("GetSubMenu", "Ptr", RootMenu, "Int", SortPosition, "Ptr")
    DatePosition := 获取菜单项位置(SortMenu, "i)^(修改日期|Date modified)$")
    DirectionPattern := (SortDirection = "升序" || SortDirection = "ascending")
        ? "i)^(递增|Ascending)"
        : "i)^(递减|Descending)"
    DirectionPosition := 获取菜单项位置(SortMenu, DirectionPattern)

    StateReadSucceeded := (DatePosition >= 0 && DirectionPosition >= 0)
    if StateReadSucceeded {
        DateState := DllCall("GetMenuState", "Ptr", SortMenu, "UInt", DatePosition, "UInt", 0x400, "UInt") ; MF_BYPOSITION
        DirectionState := DllCall("GetMenuState", "Ptr", SortMenu, "UInt", DirectionPosition, "UInt", 0x400, "UInt")
        DateMatches := (DateState != 0xFFFFFFFF) && (DateState & 0x8) ; MF_CHECKED
        DirectionMatches := (DirectionState != 0xFFFFFFFF) && (DirectionState & 0x8)
    }

    PostMessage, 0x1E6, 0, 0,, ahk_id %RootMenuHwnd% ; MN_CANCELMENUS
    Sleep, 50
    Return StateReadSucceeded
}

发送文件视图排序命令(ShellViewHwnd, ItemPattern) {
    ;菜单窗口在显示前已被设为全透明，只在后台让系统执行对应排序命令。
    SendMessage, 0x111, 0x7023, 0,, ahk_id %ShellViewHwnd% ; FCIDM_SHVIEW_DESELECTALL
    PostMessage, 0x7B, %ShellViewHwnd%, -1,, ahk_id %ShellViewHwnd% ; WM_CONTEXTMENU

    RootMenuHwnd := 0
    RootMenu := 0
    SortPosition := -1
    Loop, 30 {
        WinGet, MenuList, List, ahk_class #32768
        Loop, %MenuList% {
            CandidateHwnd := MenuList%A_Index%
            SendMessage, 0x1E1, 0, 0,, ahk_id %CandidateHwnd% ; MN_GETHMENU
            CandidateMenu := ErrorLevel
            CandidateSortPosition := 获取菜单项位置(CandidateMenu, "i)^(排序方式|Sort by)")
            if (CandidateSortPosition >= 0) {
                设置文件视图菜单透明(CandidateHwnd)
                RootMenuHwnd := CandidateHwnd
                RootMenu := CandidateMenu
                SortPosition := CandidateSortPosition
                Break
            }
        }
        if RootMenuHwnd
            Break
        Sleep, 25
    }
    if !RootMenuHwnd
        Return false

    SortMenu := DllCall("GetSubMenu", "Ptr", RootMenu, "Int", SortPosition, "Ptr")
    ItemPosition := 获取菜单项位置(SortMenu, ItemPattern)
    if (ItemPosition < 0) {
        PostMessage, 0x1E6, 0, 0,, ahk_id %RootMenuHwnd% ; MN_CANCELMENUS
        Return false
    }

    SendMessage, 0x1E5, %SortPosition%, 0,, ahk_id %RootMenuHwnd% ; MN_SELECTITEM
    PostMessage, 0x100, 0x27, 0,, ahk_id %RootMenuHwnd% ; VK_RIGHT

    SubMenuHwnd := 0
    Loop, 30 {
        WinGet, MenuList, List, ahk_class #32768
        Loop, %MenuList% {
            CandidateHwnd := MenuList%A_Index%
            SendMessage, 0x1E1, 0, 0,, ahk_id %CandidateHwnd%
            if (ErrorLevel = SortMenu) {
                设置文件视图菜单透明(CandidateHwnd)
                SubMenuHwnd := CandidateHwnd
                Break
            }
        }
        if SubMenuHwnd
            Break
        Sleep, 25
    }
    if !SubMenuHwnd {
        PostMessage, 0x1E6, 0, 0,, ahk_id %RootMenuHwnd%
        Return false
    }

    SendMessage, 0x1E5, %ItemPosition%, 0,, ahk_id %SubMenuHwnd%
    PostMessage, 0x100, 0x0D, 0,, ahk_id %SubMenuHwnd% ; VK_RETURN
    PostMessage, 0x101, 0x0D, 0,, ahk_id %SubMenuHwnd%
    Sleep, 150
    PostMessage, 0x1E6, 0, 0,, ahk_id %RootMenuHwnd%
    Return true
}

通过隐藏文件视图命令按修改时间排序(ShellViewHwnd, SortDirection) {
    CallbackAddress := 0
    MenuHook := 安装文件视图菜单隐藏钩子(ShellViewHwnd, CallbackAddress)

    StateReadSucceeded := false
    Loop, 2 {
        StateReadSucceeded := 读取文件视图排序匹配状态(ShellViewHwnd, SortDirection, DateMatches, DirectionMatches)
        if StateReadSucceeded
            Break
        Sleep, 100
    }

    ;已经是“修改日期＋目标方向”时，只读取状态，不再发送任何排序命令。
    if (StateReadSucceeded && DateMatches && DirectionMatches) {
        卸载文件视图菜单隐藏钩子(MenuHook, CallbackAddress)
        Return true
    }

    DateSucceeded := StateReadSucceeded && DateMatches
    if !DateSucceeded {
        Loop, 3 {
            if 发送文件视图排序命令(ShellViewHwnd, "i)^(修改日期|Date modified)$") {
                DateSucceeded := true
                Break
            }
            Sleep, 100
        }
    }

    DirectionSucceeded := false
    if DateSucceeded {
        DirectionPattern := (SortDirection = "升序" || SortDirection = "ascending")
            ? "i)^(递增|Ascending)"
            : "i)^(递减|Descending)"
        Loop, 3 {
            if 发送文件视图排序命令(ShellViewHwnd, DirectionPattern) {
                DirectionSucceeded := true
                Break
            }
            Sleep, 100
        }
    }

    卸载文件视图菜单隐藏钩子(MenuHook, CallbackAddress)
    Return DateSucceeded && DirectionSucceeded
}

按修改时间排序窗口(WindowHwnd, SortDirection := "降序") {
    if (!WindowHwnd || !WinExist("ahk_id " WindowHwnd))
        Return false

    ;只对真正的标准文件列表排序。树状选择窗口和自绘窗口没有此控件，必须立即跳过。
    ControlGet, ShellViewHwnd, Hwnd,, SHELLDLL_DefView1, ahk_id %WindowHwnd%
    if !ShellViewHwnd
        Return false

    ;给文件对话框留出完成路径跳转和刷新的时间。
    Sleep, 250
    Return 通过隐藏文件视图命令按修改时间排序(ShellViewHwnd, SortDirection)
}

; 计算字符串表达式（支持加减乘除）
;MsgBox, % Calculate("3+4*5-6/2")  ; 输出 20
;MsgBox, % Calculate("10/2 + 3*4")  ; 输出 17
;MsgBox, % Calculate("7-2*3")       ; 输出 1
;═════════════════════════════════计算数学表达式═════════════════════════════════════════════════
Calculate(expression) {
    ; 1. 去除所有空格
    expression := StrReplace(expression, " ", "")

    ; 如果表达式为空，返回0
    if (expression = "") {
        return 0
    }

    ; 2. 解析表达式为 tokens（数字和运算符）
    tokens := []
    i := 1
    len := StrLen(expression)

    while (i <= len) {
        char := SubStr(expression, i, 1)

        ; 处理数字（包括负数）
        if (char >= "0" && char <= "9") || (char = "-" && (i = 1 || IsOperator(SubStr(expression, i-1, 1)))) {
            j := i
            ; 如果是负号，先跳过
            if (char = "-") {
                j++
            }

            ; 读取数字部分
            while (j <= len && (SubStr(expression, j, 1) >= "0" && SubStr(expression, j, 1) <= "9")) {
                j++
            }

            num_str := SubStr(expression, i, j - i)
            tokens.Push(num_str + 0)  ; 转换为数值
            i := j
        }
        else if (char == "+" || char == "-" || char == "*" || char == "/") {  ; 运算符
            tokens.Push(char)
            i++
        }
        else {  ; 非法字符
            MsgBox, 非法字符: %char%
            return ""
        }
    }

    ; 空表达式处理
    if (tokens.Length() = 0) {
        return 0
    }

    ; 3. 先处理乘除运算
    i := 2  ; 从第一个运算符开始（索引2）
    while (i <= tokens.Length()) {
        op := tokens[i]
        if (op == "*" || op == "/") {
            left := tokens[i - 1]
            right := tokens[i + 1]
            if (op == "*") {
                result := left * right
            } else if (right == 0) {  ; 处理除零错误
                MsgBox, 错误：除零运算
                return ""
            } else {
                result := left / right
            }
            ; 更新数字并删除运算符和右操作数
            tokens[i - 1] := result
            tokens.RemoveAt(i, 2)  ; 删除 i 和 i+1 位置（运算符和右操作数）
        } else {  ; 加减运算符跳过
            i += 2
        }
    }

    ; 4. 再处理加减运算
    i := 2
    while (i <= tokens.Length()) {
        op := tokens[i]
        if (op == "+") {
            tokens[i - 1] := tokens[i - 1] + tokens[i + 1]
            tokens.RemoveAt(i, 2)
        } else if (op == "-") {
            tokens[i - 1] := tokens[i - 1] - tokens[i + 1]
            tokens.RemoveAt(i, 2)
        }
    }

    ; 5. 返回最终结果
    return tokens[1]
}

; 辅助函数：判断字符是否为运算符
IsOperator(char) {
    return char == "+" || char == "-" || char == "*" || char == "/"
}
;================当前鼠标所指的窗口 =====================
MouseIsOver(WinTitle) {
    MouseGetPos,,, Win
    return WinExist(WinTitle . " ahk_id " . Win)
}

;跳转方式1------------------------------------------------------------------------------
FeedDialogGENERAL( _thisID, _thisFOLDER ){
    Global $DialogType
    WinActivate, ahk_id %_thisID%
    sleep 50
    ControlFocus Edit1, ahk_id %_thisID%
    WinGet, ActivecontrolList, ControlList, ahk_id %_thisID%
    Loop, Parse, ActivecontrolList, `n	; which addressbar and "Enter" controls to use
    {
        If InStr(A_LoopField, "ToolbarWindow32")
        {
            ;	ControlGetText _thisToolbarText , %A_LoopField%, ahk_id %_thisID%
            ControlGet, _ctrlHandle, Hwnd,, %A_LoopField%, ahk_id %_thisID%

            ;	Get handle of parent control
            _parentHandle := DllCall("GetParent", "Ptr", _ctrlHandle)

            ;	Get class of parent control
            WinGetClass, _parentClass, ahk_id %_parentHandle%

            If InStr( _parentClass, "Breadcrumb Parent" )
            {
                _UseToolbar := A_LoopField
            }

            If Instr( _parentClass, "msctls_progress32" )
            {
                _EnterToolbar := A_LoopField
            }
        }

        ;	Start next round clean
        _ctrlHandle			:= ""
        _parentHandle		:= ""
        _parentClass		:= ""

    }

    If ( _UseToolbar AND _EnterToolbar )
    {
        Loop, 5
        {
            SendInput ^l
            sleep 100
            SendInput, {Shift up}{Ctrl Up}{Alt up}

            ;	Check and insert folder
            ControlGetFocus, _ctrlFocus,A

            If ( InStr( _ctrlFocus, "Edit" ) AND ( _ctrlFocus != "Edit1" ) )
            {
                Control, EditPaste, %_thisFOLDER%, %_ctrlFocus%, A
                ControlGetText, _editAddress, %_ctrlFocus%, ahk_id %_thisID%
                If (_editAddress = _thisFOLDER )
                {
                    _FolderSet := TRUE
                }
            }
            ;	else: 	Try it in the next round

            ;	Start next round clean
            _ctrlFocus := ""
            _editAddress := ""

        }	Until _FolderSet

        If (_FolderSet)
        {
            ;	Click control to "execute" new folder
            ControlClick, %_EnterToolbar%, ahk_id %_thisID%

            ;	Focus file name
            Sleep, 15
            ControlFocus Edit1, ahk_id %_thisID%
        }
        Else
        {
            ;	What to do if folder is not set?
        }
    }
    Else ; unsupported dialog. At least one of the needed controls is missing
    {
        MsgBox This type of dialog can not be handled (yet).`nPlease report it!
    }

    ;	Clean up; probably not needed

    _UseToolbar := ""
    _EnterToolbar := ""
    _editAddress := ""
    _FolderSet := ""
    _ctrlFocus := ""

    Return
}

FeedDialogSYSLISTVIEW( _thisID, _thisFOLDER ){
    Global $DialogType

    WinActivate, ahk_id %_thisID%
    ;	Sleep, 50

    ;	Read the current text in the "File Name:" box (= $OldText)

    ControlGetText _oldText, Edit1, ahk_id %_thisID%
    Sleep, 20

    ;	Make sure there exactly 1 \ at the end.

    _thisFOLDER := RTrim( _thisFOLDER , "\")
    _thisFOLDER := _thisFOLDER . "\"

    Loop, 20
    {
        Sleep, 10
        ControlSetText, Edit1, %_thisFOLDER%, ahk_id %_thisID%
        ControlGetText, _Edit1, Edit1, ahk_id %_thisID%
        If ( _Edit1 = _thisFOLDER )
            _FolderSet := TRUE

    } Until _FolderSet

    If _FolderSet
    {
        Sleep, 20
        ControlFocus Edit1, ahk_id %_thisID%
        ControlSend Edit1, {Enter}, ahk_id %_thisID%

        ;	Restore  original filename / make empty in case of previous folder

        Sleep, 15

        ControlFocus Edit1, ahk_id %_thisID%
        Sleep, 20

        Loop, 5
        {
            ControlSetText, Edit1, %_oldText%, ahk_id %_thisID%		; set
            Sleep, 15
            ControlGetText, _2thisCONTROLTEXT, Edit1, ahk_id %_thisID%		; check
            If ( _2thisCONTROLTEXT = _oldText )
                Break
        }
    }
    Return
}

;跳转方式2------------------------------------------------------------------------------
跳转方式2(thisID2, thisFOLDER2){
    WinActivate, ahk_id %thisID2%
    Sleep, 50
    ControlGetText $OldText, Edit1, ahk_id %thisID2%
    ControlFocus Edit1, ahk_id %thisID2%
    Loop, 5
    {
        ControlSetText, Edit1, %thisFOLDER2%, ahk_id %thisID2%		; set
        Sleep, 50
        ControlGetText, $CurControlText, Edit1, ahk_id %thisID2%		; check
        if ($CurControlText = thisFOLDER2)
            break
    }
    Sleep, 50
    ControlSend Edit1, {Enter}, ahk_id %thisID2%
    Sleep, 50
    If !$OldText
        return
    Loop, 5
    {
        ControlSetText, Edit1, %$OldText%, ahk_id %thisID2%		; set
        Sleep, 50
        ControlGetText, $CurControlText, Edit1, ahk_id %thisID2%		; check
        if ($CurControlText = $OldText)
            break
    }
}

;跳转方式3------------------------------------------------------------------------------
跳转方式3(thisID3, thisFOLDER3){
    WinActivate, ahk_id %thisID3%
    Sleep, 50
    WinGetTitle, this_title, ahk_id %thisID3%
    WinGetClass,this_class,ahk_id %thisID3%
    if(this_class="#32770") { ;保存/打开对话框
        If(instr(this_title,"存") or instr(this_title,"Save") or instr(this_title,"文件")) {
            ChangePath(thisFOLDER3,thisID3)
        }else if(instr(this_title,"开") or instr(this_title,"Open")) {
            ChangePath(thisFOLDER3,thisID3)
        }
    }
}
ChangePath(_dir,this_id){
    WinActivate,ahk_id %this_id%
    ControlFocus,ReBarWindow321,ahk_id %this_id%
    ControlSend,ReBarWindow321,{f4},ahk_id %this_id%
    Loop{
        ControlFocus,Edit2,ahk_id %this_id%
        ControlGetFocus,f,ahk_id %this_id%
        if A_index>50
            break
    }until (f="Edit2")
    ControlSetText,edit2,%_dir%,ahk_id %this_id%
    ControlSend,edit2,{Enter},ahk_id %this_id%
}

;-------------------------------------------
;只有在下列情况下，才将此对话框视为可能的文件对话框
SmellsLikeAFileDialog(_thisID ){

    if WPS_IsFileDialog(_thisID)
        Return "WPS"

    WinGet, _controlList, ControlList, ahk_id %_thisID%

    Loop, Parse, _controlList, `n
    {
        If ( A_LoopField = "SysListView321" )
            _SysListView321 := 1
        If ( A_LoopField = "ToolbarWindow321")
            _ToolbarWindow321 := 1
        If ( A_LoopField = "DirectUIHWND1" )
            _DirectUIHWND1 := 1
        If ( A_LoopField = "Edit1" )
            _Edit1 := 1
        If ( A_LoopField = "SHELLDLL_DefView1" )
            _SHELLDLL_DefView1 := 1
        If ( A_LoopField = "SysHeader321" )
            _SysHeader321 := 1
    }
    If ( _DirectUIHWND1 and _ToolbarWindow321 and _Edit1 )
        Return "GENERAL"
    Else If ( _SysListView321 and _ToolbarWindow321 and _Edit1 ) or ( _SysListView321 and _SHELLDLL_DefView1 and _SysHeader321 and _Edit1)
        Return "SYSLISTVIEW"
    Else If (InStr(_controlList, "SHBrowseForFolder ShellNameSpace Control"))
        Return "BROWSEFOLDER"
    else
        Return FALSE
}

;获取资源管理器路径------------------------------------------------------------------------------

;--------获取q-dir标签页的路径---------------------------------------
Q_Dir_Path(){
    DetectHiddenWindows, off
    allpath:=""

    SetTitleMatchMode RegEx
    if WinExist("ahk_class i)^ATL: ahk_exe Q-Dir.*\.exe"){
        WinGet, windowList11, List, ahk_class i)^ATL: ahk_exe Q-Dir.*\.exe
        Loop, %windowList11%
        {
            windowID11 := windowList11%A_Index%
            WinGetText, OutputVar,ahk_id %windowID11%

            Loop, Parse, OutputVar , `n, `r
            {
                if FileExist(A_LoopField)
                {
                    allpath.= Rtrim(A_LoopField,"\") "`n"
                }
            }
        }
    }
    SetTitleMatchMode 1

    return RemoveDuplicateLines(移除空白行(Trim(allpath,"`n")))
}

;--------获取Arke当前窗口已打开标签页的路径---------------------------------------
; 走 Arke 官方集成接口（docs/integration.md）：WM_COPYDATA 优先，命令行兜底
Arke_Path(){
    DetectHiddenWindows, off
    if !WinExist("ahk_class ArkeWindow")
        return ""

    回复 := Arke_发送请求("{""v"":1,""cmd"":""state"",""selection"":false}")
    if (回复 = "" || !InStr(回复, """windows"""))
        return ""

    状态 := ""
    try
    {
        状态 := JSON_Parse(回复)
    }
    catch
    {
        return ""
    }
    if !IsObject(状态) || !状态.HasKey("windows")
        return ""

    windows := 状态["windows"]
    if (windows.Length < 1)
        return ""

    ; 取最近使用的 Arke 窗口
    活动窗口 := ""
    Loop, % windows.Length
    {
        w := windows[A_Index]
        if (IsObject(w) && w.HasKey("active") && w["active"]){
            活动窗口 := w
            break
        }
    }
    if !IsObject(活动窗口)
        活动窗口 := windows[1]
    if !活动窗口.HasKey("tabs")
        return ""

    ; 活动标签置前，其余按原顺序
    标签顺序 := []
    tabs := 活动窗口["tabs"]
    Loop, % tabs.Length
    {
        t := tabs[A_Index]
        if (IsObject(t) && t.HasKey("active") && t["active"])
            标签顺序.Insert(1, t)
        else
            标签顺序.Push(t)
    }

    汇总 := ""
    For _, t in 标签顺序
    {
        if !IsObject(t) || !t.HasKey("panes")
            continue
        ; 活动窗格置前，其余按原顺序
        窗格顺序 := []
        panes := t["panes"]
        Loop, % panes.Length
        {
            p := panes[A_Index]
            if (IsObject(p) && p.HasKey("active") && p["active"])
                窗格顺序.Insert(1, p)
            else
                窗格顺序.Push(p)
        }
        For _, p in 窗格顺序
        {
            if !IsObject(p) || !p.HasKey("location")
                continue
            位置 := p["location"]
            if !IsObject(位置) || 位置["kind"] != "folder" || !位置.HasKey("path")
                continue
            路径 := 位置["path"]
            if (路径 = "")
                continue
            ; 保留盘符根目录的尾部反斜杠，其余去掉结尾反斜杠
            if !RegExMatch(路径, "^[A-Za-z]:\\$")
                路径 := RTrim(路径, "\")
            汇总 .= 路径 "`n"
        }
    }

    return RemoveDuplicateLines(移除空白行(Trim(汇总,"`n")))
}

; 向 Arke 发送集成接口请求：WM_COPYDATA 优先，命令行兜底
Arke_发送请求(请求){
    hwnd := WinExist("ahk_class ArkeWindow")
    if hwnd {
        回复 := Arke_窗口请求(hwnd, 请求)
        if InStr(回复, """windows""")
            return 回复
    }
    return Arke_命令行请求(请求)
}

; 通过 WM_COPYDATA 询问 Arke 窗口（同步回发到本脚本隐藏窗口）
Arke_窗口请求(hwnd, 请求){
    global Arke_回复内容
    Arke_回复内容 := ""
    大小 := StrPut(请求, "UTF-8") - 1
    VarSetCapacity(数据, 大小 + 1, 0)
    StrPut(请求, &数据, "UTF-8")
    VarSetCapacity(COPYDATA, A_PtrSize * 3, 0)
    NumPut(0x454B5241, COPYDATA, 0, "UPtr")
    NumPut(大小, COPYDATA, A_PtrSize, "UInt")
    NumPut(&数据, COPYDATA, A_PtrSize * 2, "Ptr")
    OnMessage(0x4A, "Arke_接收回复")
    DllCall("SendMessageTimeoutW", "Ptr", hwnd, "UInt", 0x4A, "Ptr", A_ScriptHwnd, "Ptr", &COPYDATA, "UInt", 0x2, "UInt", 1000, "Ptr*", 结果)
    OnMessage(0x4A, "Arke_接收回复", 0)
    return Arke_回复内容
}

Arke_接收回复(wParam, lParam, msg, hwnd){
    global Arke_回复内容
    if (NumGet(lParam, 0, "UPtr") != 0x454B5241)
        return
    数据指针 := NumGet(lParam, A_PtrSize * 2, "Ptr")
    if !数据指针
        return
    大小 := NumGet(lParam, A_PtrSize, "UInt")
    Arke_回复内容 := StrGet(数据指针, 大小, "UTF-8")
    return 1
}

; 通过 arke.exe --api - 读取（WM_COPYDATA 失败时的兜底）
Arke_命令行请求(请求){
    arke路径 := ""
    WinGet, arke路径, ProcessPath, ahk_exe arke.exe
    if (arke路径 = "" || !FileExist(arke路径)){
        Loop, 2
        {
            候选 := (A_Index = 1) ? A_ProgramFiles "\Arke\arke.exe" : A_LocalAppData "\Programs\Arke\arke.exe"
            if FileExist(候选){
                arke路径 := 候选
                break
            }
        }
    }
    if (arke路径 = "" || !FileExist(arke路径))
        return ""

    请求文件 := A_Temp "\XY_Arke_请求.json"
    回复文件 := A_Temp "\XY_Arke_回复.json"
    FileDelete, %请求文件%
    FileDelete, %回复文件%
    FileEncoding, UTF-8
    FileAppend, %请求%, %请求文件%
    内部 := """" . arke路径 . """ --api - < """ . 请求文件 . """ > """ . 回复文件 . """"
    RunWait, %ComSpec% /c "%内部%", , Hide UseErrorLevel
    FileDelete, %请求文件%
    回复 := ""
    if FileExist(回复文件){
        FileRead, 回复, %回复文件%
        FileDelete, %回复文件%
    }
    return Trim(回复, "`r`n")
}

;--------精简 JSON 解析（供 Arke 接口回复使用）---------------------------------------
; 对象转 AHK 对象；数组转带 Length 键的 AHK 对象（键为 1..n）
JSON_Parse(文本){
    位置 := 1
    return JSON_解析值(文本, 位置)
}

JSON_解析值(文本, ByRef 位置){
    JSON_跳过空白(文本, 位置)
    字符 := SubStr(文本, 位置, 1)
    if (字符 = "{")
        return JSON_解析对象(文本, 位置)
    if (字符 = "[")
        return JSON_解析数组(文本, 位置)
    if (字符 = """")
        return JSON_解析字符串(文本, 位置)
    if (SubStr(文本, 位置, 4) = "true"){
        位置 += 4
        return 1
    }
    if (SubStr(文本, 位置, 5) = "false"){
        位置 += 5
        return 0
    }
    if (SubStr(文本, 位置, 4) = "null"){
        位置 += 4
        return ""
    }
    return JSON_解析数字(文本, 位置)
}

JSON_解析对象(文本, ByRef 位置){
    位置++
    对象 := {}
    JSON_跳过空白(文本, 位置)
    if (SubStr(文本, 位置, 1) = "}"){
        位置++
        return 对象
    }
    Loop
    {
        键 := JSON_解析字符串(文本, 位置)
        JSON_跳过空白(文本, 位置)
        位置++
        对象[键] := JSON_解析值(文本, 位置)
        JSON_跳过空白(文本, 位置)
        分隔 := SubStr(文本, 位置, 1)
        位置++
        if (分隔 = "}")
            break
    }
    return 对象
}

JSON_解析数组(文本, ByRef 位置){
    位置++
    数组 := {}
    数量 := 0
    JSON_跳过空白(文本, 位置)
    if (SubStr(文本, 位置, 1) = "]"){
        位置++
        数组.Length := 0
        return 数组
    }
    Loop
    {
        数量++
        数组[数量] := JSON_解析值(文本, 位置)
        JSON_跳过空白(文本, 位置)
        分隔 := SubStr(文本, 位置, 1)
        位置++
        if (分隔 = "]")
            break
    }
    数组.Length := 数量
    return 数组
}

JSON_解析字符串(文本, ByRef 位置){
    位置++
    结果 := ""
    Loop
    {
        字符 := SubStr(文本, 位置, 1)
        if (字符 = """"){
            位置++
            return 结果
        }
        if (字符 = "\"){
            位置++
            转义 := SubStr(文本, 位置, 1)
            位置++
            if (转义 = "u"){
                码 := "0x" . SubStr(文本, 位置, 4)
                位置 += 4
                if (码 >= 0xD800 && 码 <= 0xDBFF){
                    if (SubStr(文本, 位置, 2) = "\u"){
                        低码 := "0x" . SubStr(文本, 位置 + 2, 4)
                        位置 += 6
                        码 := 0x10000 + ((码 - 0xD800) << 10) + (低码 - 0xDC00)
                    }
                }
                结果 .= Chr(码)
            } else if (转义 = "n"){
                结果 .= "`n"
            } else if (转义 = "r"){
                结果 .= "`r"
            } else if (转义 = "t"){
                结果 .= "`t"
            } else if (转义 = "b"){
                结果 .= Chr(8)
            } else if (转义 = "f"){
                结果 .= Chr(12)
            } else {
                结果 .= 转义
            }
        } else {
            结果 .= 字符
            位置++
        }
    }
}

JSON_解析数字(文本, ByRef 位置){
    剩余 := SubStr(文本, 位置)
    if RegExMatch(剩余, "^[-+]?[0-9]+(\.[0-9]+)?([eE][-+]?[0-9]+)?", 匹配)
        位置 += StrLen(匹配)
    else
        return ""
    return 匹配 + 0
}

JSON_跳过空白(文本, ByRef 位置){
    Loop
    {
        字符 := SubStr(文本, 位置, 1)
        if (字符 = " " || 字符 = "`t" || 字符 = "`r" || 字符 = "`n")
            位置++
        else
            break
    }
}
;--------获取XYplorer标签页的路径---------------------------------------
XYplorer_Path(获取:="0"){  ;获取=1是获取当前路径，获取=2是获取选中路径，获取=0是两者都获取
    DetectHiddenWindows, off
    allpath:=""
    if WinExist("ahk_class ThunderRT6FormDC ahk_exe XYplorer.exe"){
        WinGet, windowList11, List, ahk_class ThunderRT6FormDC ahk_exe XYplorer.exe
        Loop, %windowList11%
        {
            windowID11 := windowList11%A_Index%

            ClipSaved := ClipboardAll
            Clipboard := ""

            if (获取="1" or 获取="0"){
                Send_XYPlorer_Message(windowID11, "::copytext get('path', a);")
                If (ErrorLevel = 0) AND ( InStr(FileExist(clipboard), "D"))
                    allpath.= clipboard "`n"
            }

            if (获取="2" or 获取="0"){
                Send_XYPlorer_Message(windowID11, "::copytext get('path', i);")
                If (ErrorLevel = 0) AND ( InStr(FileExist(clipboard), "D"))
                    allpath.= clipboard "`n"
            }

            Clipboard := ClipSaved
            ClipSaved := ""
        }
    }

    return RemoveDuplicateLines(移除空白行(Trim(allpath,"`n")))

}

Send_XYPlorer_Message(xyHwnd, message){
    size := StrLen(message)
    If !(A_IsUnicode)
    {
        VarSetCapacity(data, size * 2, 0)
        StrPut(message, &data, "UTF-16")
    } Else
    {
        data := message
    }

    VarSetCapacity(COPYDATA, A_PtrSize * 3, 0)
    NumPut(4194305, COPYDATA, 0, "Ptr")
    NumPut(size * 2, COPYDATA, A_PtrSize, "UInt")
    NumPut(&data, COPYDATA, A_PtrSize * 2, "Ptr")
    result := DllCall("User32.dll\SendMessageW", "Ptr", xyHwnd, "UInt", 74, "Ptr", 0, "Ptr", &COPYDATA, "Ptr")
    Return
}
;---------获取DC当前标签页的路径-----------------
DoubleCommander_path(指定热键:="^+{F12}"){
    dc路径:=""
    DetectHiddenWindows, off
    if WinExist("ahk_exe doublecmd.exe"){
        EnvGet, tempPath, TEMP
        tempFile := tempPath . "\dc_tabs_output.txt"
        FileDelete, %tempFile%
        ;MsgBox, %指定热键%

        ; 向后台 Double Commander 窗口发送 指定热键

        if WinActive("ahk_class TTOTAL_CMD ahk_exe doublecmd.exe"){
            Send, %指定热键%
            SendInput, {Shift up}{Ctrl Up}{Alt up}
        }Else
            ControlSend, , %指定热键%, ahk_class TTOTAL_CMD ahk_exe doublecmd.exe

        Loop
        {
            Sleep, 10
            If fileExist(tempFile){
                FileEncoding, UTF-8
                FileRead, dc路径, %tempFile%
                ; 移除行末反斜杠（包括可能存在的空格）
                dc路径 := RegExReplace(dc路径, "\\\R", "`r`n")

                Return Trim(dc路径,"`n")
            }
            If (A_Index > 50)  ; 超过500毫秒还没生成文件就退出
                Break
        }

        ;通过标题名称获取打开的路径
        ; 需要在 DoubleCmd 中配置 杂项-在主窗口标题栏中显示当前目录
        WinGet, windowList, List, ahk_exe doublecmd.exe
        Loop, %windowList%
        {
            windowID := windowList%A_Index%
            WinGetTitle, this_title, ahk_id %windowID%
            ;更换正则，当文件夹名称里带括号时也能获取路径
            if RegExMatch(this_title, "i)\(([A-Z]:\\.*)", match){   ;先匹配开头是(盘符路径
                处理标题:=RegExReplace(match1,"\)[^)]*$","")  ;再去掉结尾的)及其后面部分
                dc路径 .= RTrim(处理标题,"\") "`n"
            }
        }
        Return Trim(dc路径,"`n")
    }
}
;--------获取所有do窗口标签页的路径---------------------------------------
; mode参数: 0=获取所有(活动置顶), 1=仅获取当前活动标签(1行), 2=仅获取双栏活动标签(最多2行)
DirectoryOpusgetinfo(mode := 0){
    do所以标签路径:=""
    DetectHiddenWindows, on
    if WinExist("ahk_exe dopus.exe"){
        FileDelete, %A_Temp%\pathlist.txt
        WinGet, dopath, ProcessPath, ahk_exe dopus.exe
        SplitPath, dopath,, dir

        Process, Exist, dopus.exe
        PID := ErrorLevel
        status := IsProcessElevated(PID)  ; 检查 dopus.exe 是否以管理员权限运行
        ; ================= 极速版降权运行 =================
        if (A_IsAdmin) and !(status == 1) { ; 当前脚本是管理员权限，但 dopus.exe 不是管理员权限
            lnkPath := A_Temp "\dopus_run.lnk"

            ; 优化1: 只有当快捷方式不存在时才创建，避免每次调用都进行磁盘写入
            if not FileExist(lnkPath){
                args := "/info """ A_Temp "\pathlist.txt"",paths"
                FileCreateShortcut, %dir%\dopusrt.exe, %lnkPath%, %dir%, %args%, , , , , 7
            }

            ; 触发执行
            Run, explorer.exe "%lnkPath%"

            ; 极限轮询：放弃会造成15ms强制延迟的 Sleep，改用 CPU 时间戳
            StartTime := A_TickCount
            Loop {
                if FileExist(A_Temp "\pathlist.txt") {
                    FileGetSize, fSize, %A_Temp%\pathlist.txt
                    if (fSize > 0)
                        break ; 文件只要一生成且不为空，瞬间打断循环继续往下走
                }
                if (A_TickCount - StartTime > 600) ; 极限等待 600 毫秒，超时则放弃
                    break
                Sleep, 0 ; 仅让出 CPU 时间片，不强制睡眠，实现真正的“瞬间响应”
            }
        } Else {
            ;RunWait, "%dir%\dopusrt.exe" /info "%A_Temp%\pathlist.txt"`,paths,, Hide
            RunWaitWithTimeout("""" dir "\dopusrt.exe"" /info " A_Temp "\pathlist.txt`,paths","300")
        }
        ; ==================================================

        if FileExist(A_Temp "\pathlist.txt"){   ;如果生成了文件
            FileRead, doinfo信息列表, %A_Temp%\pathlist.txt

            正则:="<path(.*?)>([^<]+)<\/path>"

            active1 := ""
            active2 := ""
            otherTabs := ""

            Loop, parse, doinfo信息列表 , `n, `r
            {
                if (RegExMatch(A_LoopField, 正则, 匹配)){
                    标签属性 := 匹配1
                    do标签路径1 := 匹配2

                    if not FileExist(do标签路径1) {
                        do标签路径1 := StrReplace(do标签路径1, "&amp;", "&")
                        do标签路径1 := StrReplace(do标签路径1, "&apos;", "'") ; 保留了你的单引号修复
                    }
                    do标签路径1 := RTrim(do标签路径1,"\")

                    if InStr(标签属性, "tab_state=""1""") {
                        active1 := do标签路径1 "`n"
                    } else if InStr(标签属性, "tab_state=""2""") {
                        active2 := do标签路径1 "`n"
                    } else {
                        otherTabs .= do标签路径1 "`n"
                    }
                }
            }

            ; 根据 mode 参数决定拼接和返回的内容
            if (mode == 1) {
                do所以标签路径 := active1
            } else if (mode == 2) {
                do所以标签路径 := active1 . active2
            } else {
                do所以标签路径 := active1 . active2 . otherTabs
            }

        }Else{
            ; 备用获取方式 (如果生成XML失败)
            do所以标签路径:= DirectoryOpus_控件()
        }

        ; 去除首尾多余的换行符，防止只有1行时末尾带空行
        do所以标签路径:= Trim(do所以标签路径,"`n")
    }
    DetectHiddenWindows, off
    Return do所以标签路径
}
;--------获取do收藏夹的的所有路径---------------------------------------
DirectoryOpusgetfa(收藏夹文件路径:=""){
    DetectHiddenWindows,Off
    do所有路径:=""
    do收藏夹路径1:=""
    收藏夹文件 := A_AppData "\GPSoftware\Directory Opus\ConfigFiles\favorites.ofv"
    if not FileExist(收藏夹文件){
        if WinExist("ahk_exe dopus.exe")
            收藏夹文件 := 收藏夹文件路径
    }
    if not FileExist(收藏夹文件)
        return ""

    FileRead,收藏夹列表,%收藏夹文件%
    正则:=">([^<]+)<\/pathstring>"
    Loop, parse, 收藏夹列表 , `n
    {
        if (RegExMatch(A_LoopField, 正则, do收藏夹路径)){
            if not FileExist(do收藏夹路径1){
                do收藏夹路径1:=StrReplace(do收藏夹路径1, "`&amp`;", "`&")
                if (SubStr(do收藏夹路径1, 1, 6) = "lib://") or (SubStr(do收藏夹路径1, 1, 1) = "/"){
                    ;if WinExist("ahk_exe dopus.exe"){
                    ;command:="Clipboard COPYNAMES FILE """ do收藏夹路径1 """"
                    ;do收藏夹路径1:= DirectoryOpus_path2(command)
                    ;}Else
                    do收藏夹路径1:= ""
                }
            }
            do收藏夹路径1:=RTrim(do收藏夹路径1,"\")
            do所有收藏夹路径 .= do收藏夹路径1 "`n"
        }
    }
    do所有收藏夹路径:= Trim(do所有收藏夹路径,"`n")

    Return do所有收藏夹路径
}

;--------获取Directory Opus当前路径---------------------------------------
;获取do的各个值
;command:="Clipboard SET {sourcepath}"
DirectoryOpusget2(command){
    do路径:=""
    DetectHiddenWindows, on
    if WinExist("ahk_exe dopus.exe"){
        ClipSaved := ClipboardAll
        clipboard := ""
        WinGet, dopath, ProcessPath,ahk_exe dopus.exe
        SplitPath, dopath,,dir
        RunWait,"%dir%\dopusrt.exe" /acmd %command%
        ;ClipWait, 1
        do路径:= Clipboard
        Clipboard := ClipSaved
        ClipSaved := ""
    }
    DetectHiddenWindows, off
    Return do路径
}
DirectoryOpus_path(command){
    do路径:=""
    do路径2:= DirectoryOpusget2(command)
    do路径2:=Trim(do路径2,"""")
    if FileExist(do路径2)
        do路径:= do路径2
    Return do路径
}

DirectoryOpusget3(command){
    do路径:=""
    DetectHiddenWindows, on
    if WinExist("ahk_exe dopus.exe"){
        ClipSaved := ClipboardAll
        clipboard := ""
        WinGet, dopath, ProcessPath,ahk_exe dopus.exe
        SplitPath, dopath,,dir
        RunWait,"%dir%\dopusrt.exe" /acmd %command%
        ClipWait, 1
        do路径:= Clipboard
        Clipboard := ClipSaved
        ClipSaved := ""
    }
    DetectHiddenWindows, off
    Return do路径
}

DirectoryOpus_path2(command){
    do路径:=""
    do路径2:= DirectoryOpusget3(command)
    do路径2:=Trim(do路径2,"""")
    if FileExist(do路径2)
        do路径:= do路径2
    Return do路径
}

;用控件获取do路径---------------------------------------
DirectoryOpus_控件(){
    allpath:=""
    DetectHiddenWindows, on
    if WinExist("ahk_exe dopus.exe"){

        ; 获取当前活动窗口的控件列表
        WinGet, ControlList, ControlList, ahk_class dopus.lister
        ;MsgBox % ControlList
        Loop, Parse, ControlList, `n
        {
            ControlGetText, ControlText, %A_LoopField%, ahk_class dopus.lister
            if FileExist(ControlText)
                allpath.= Rtrim(ControlText,"\") "`n"
        }
    }
    DetectHiddenWindows, off
    Return RemoveDuplicateLines(移除空白行(Trim(allpath,"`n")))
}

;------------------ 获取File Explorer路径 ------------------
;win11资源管理器中获取路径
Explorer_Path(){
    if WinExist("ahk_exe explorer.exe ahk_class CabinetWClass"){
        WinGet, hwnd, ID, ahk_exe explorer.exe ahk_class CabinetWClass
        ;hwnd := WinActive("ahk_exe explorer.exe ahk_class CabinetWClass")
        ;MsgBox, %hwnd%
        activeTab := 0
        try ControlGet, activeTab, Hwnd,, % "ShellTabWindowClass1", % "ahk_id" hwnd
        for w in ComObjCreate("Shell.Application").Windows {
            try hwnd2 := w.hwnd
            if (hwnd2 != hwnd)
                continue
            if activeTab {
                static IID_IShellBrowser := "{000214E2-0000-0000-C000-000000000046}"
                shellBrowser := ComObjQuery(w, IID_IShellBrowser, IID_IShellBrowser)
                DllCall(NumGet(numGet(shellBrowser+0)+3*A_PtrSize), "Ptr", shellBrowser, "UInt*", thisTab)
                if (thisTab != activeTab)
                    continue
                ObjRelease(shellBrowser)
            }
            return w.Document.Folder.Self.Path
        }
    }
    Return ""
}
Explorer_Path全部(){
    folder汇总:= ""
    if WinExist("ahk_exe explorer.exe ahk_class CabinetWClass"){
        For $Exp in ComObjCreate("Shell.Application").Windows{
            try folder := $Exp.Document.Folder.Self.Path
            if(!folder){
                Continue
            }
            folder汇总.= folder "`n"
        }
        $Exp := ""
    }
    Return Trim(folder汇总, "`n")
}
;--------获取Total Commander路径---------------------------------------
;指定栏: 填1是获取来源栏,填2是目标栏
TotalCommander_path(指定栏:="1"){
    SetTitleMatchMode RegEx
    tc路径:=""
    DetectHiddenWindows,On
    if WinExist("ahk_exe i)totalcmd.*\.exe"){
        cm_CopySrcPathToClip := 2029
        cm_CopyTrgPathToClip := 2030
        ClipSaved := ClipboardAll
        Clipboard := ""
        if (指定栏="1" or 指定栏="0"){
            SendMessage 1075, %cm_CopySrcPathToClip%, 0, , ahk_class TTOTAL_CMD ahk_exe i)totalcmd.*\.exe
            ;folder:=Rtrim(RegExReplace(clipboard,"S)^\\\\(?!file)"),"\")
            folder:=RegExReplace(clipboard,"S)^\\\\(?!file)")
            If (ErrorLevel = 0 && folder)
                tc路径.= folder "`n"
        }
        if (指定栏="2" or 指定栏="0"){
            SendMessage 1075, %cm_CopyTrgPathToClip%, 0, , ahk_class TTOTAL_CMD ahk_exe i)totalcmd.*\.exe
            ;folder:=Rtrim(RegExReplace(clipboard,"S)^\\\\(?!file)"),"\")
            folder:=RegExReplace(clipboard,"S)^\\\\(?!file)")
            If (ErrorLevel = 0 && folder)
                tc路径.= folder
        }
        Clipboard := ClipSaved
        ClipSaved := ""
    }
    SetTitleMatchMode 1
    DetectHiddenWindows, off
    Return trim(tc路径, "`n")
}

; 获取按照Z序（最近激活）排列的第一个有效文件管理器的当前路径
获取最近文件管理器路径(dc热键:="^+{F12}") {
    TargetFolderPath := ""
    WinGet, allWindows, List
    Loop, %allWindows%
    {
        currHwnd := allWindows%A_Index%
        WinGetClass, currClass, ahk_id %currHwnd%
        WinGet, currExe, ProcessName, ahk_id %currHwnd%

        Firstpath := ""
        if (currExe = "explorer.exe" && currClass = "CabinetWClass")
            Firstpath := Explorer_Path()
        else if (currExe = "dopus.exe")
            Firstpath := DirectoryOpusgetinfo(1)
        else if (RegExMatch(currExe, "i)totalcmd.*\.exe") && currClass = "TTOTAL_CMD")
            Firstpath := TotalCommander_path()
        else if (currExe = "XYplorer.exe" && currClass = "ThunderRT6FormDC")
            Firstpath := XYplorer_Path("1")
        else if (currExe = "doublecmd.exe" && currClass = "TTOTAL_CMD")
            Firstpath := DoubleCommander_path(dc热键)
        else if (RegExMatch(currExe, "i)Q-Dir.*\.exe") && RegExMatch(currClass, "i)^ATL:"))
            Firstpath := Q_Dir_Path()
        else if (currExe = "arke.exe" && currClass = "ArkeWindow")
            Firstpath := Arke_Path()
        else
            continue ; 跳过非文件管理器窗口

        ; 解析提取到的路径
        Loop, parse, Firstpath, `n, `r
        {
            if !(RegExMatch(A_LoopField, "^\s*$")){
                TargetFolderPath := RTrim( RegExReplace(A_LoopField, "^\((.*?)\)"),"\")
                Break
            }
        }

        ; 提取成功则直接结束循环
        if (TargetFolderPath != "")
            Break
    }
    return TargetFolderPath
}

;-----------历史打开路径------------------------------------------------
HistoryOpenPath(软件安装路径2:=""){
    folder汇总:=""
    if FileExist(软件安装路径2 "\ICO\历史跳转.ini"){
        FileRead, 历史跳转路径, %软件安装路径2%\ICO\历史跳转.ini
        if (历史跳转路径 !=""){
            Loop, parse, 历史跳转路径, `n, `r
            {
                if !(RegExMatch(A_LoopField, "^\s*$")) ;判断是否是空白行
                    folder汇总.= A_LoopField "`n"
            }
        }
    }
    Return Trim(folder汇总, "`n")  ; 去掉末尾的换行符
}

;═════════════════════════════════合并重复行只保留一组═════════════════════════════════════════════════
;合并重复行只保留一组
RemoveDuplicateLines(str,jiangeci:="`n",yange:="0"){
    ; 将文本按行分割
    lines := StrSplit(str, jiangeci)
    ; 创建一个空的关联数组，用于存储唯一的行
    uniqueLines := []
    ; 遍历每一行，检查是否已存在于uniqueLines中
    result := ""
    for index, line in lines {
        if (yange="1")
            ;trimmedLine := line  ; 不移除空白字符
            trimmedLine := RegExReplace(line, "m)^\s*|\s*$") ;首尾空白字符的正则表达式
        Else
            trimmedLine := Trim(line," `t`r")  ; 去掉行首尾的空白字符
        if (uniqueLines[trimmedLine] = "") {
            uniqueLines[trimmedLine] := true  ; 如果该行还没有出现过，标记为已出现
            result .= trimmedLine . jiangeci  ; 将唯一行添加到结果中
        }
    }
    Return RTrim(result,jiangeci)
}

;=============================换行转换为|分隔=======================
换行符转换为竖杠(str){
    ; 将字符串中的换行符转换为竖杠
    str := StrReplace(str, "`n", "|")
    str := StrReplace(str, "`r", "|")  ; 处理回车符
    Return str
}
;=============================移除空白行=======================
移除空白行(str) {
    ; 使用正则表达式移除空白行
    str := RegExReplace(str, "m)^\s*$\r?\n", "")
    Return str
}

;---------------------------------------------------------------------
写入文本到(菜单项名,路径名,保留个数){
    If (RegExMatch(菜单项名, "^\((.*?)\)")){
        If (RegExMatch(菜单项名, "^\(&A\)")){
            菜单项名:=RegExReplace(菜单项名, "^\((.*?)\)")
            判断文本内容是否已存在(菜单项名,路径名,保留个数)
        }
    }Else
        判断文本内容是否已存在(菜单项名,路径名,保留个数)
}
;------------------------------------------------------------------------------
判断文本内容是否已存在(写入的内容,文件路径,保留个数:="5"){
    if not FileExist(文件路径)
        Return

    xieruneirong:=""
    FileRead, duquneirong,%文件路径%
    zongneirong:=写入的内容 "`n" duquneirong
    zongneirong:=RemoveDuplicateLines(zongneirong)
    Loop, parse, zongneirong, `n, `r
    {
        xieruneirong .= A_LoopField "`n"
        if (A_Index >= 保留个数){ ;设置最多储存多少个
            Break
        }
    }
    FileDelete,%文件路径%
    FileAppend,%xieruneirong%,%文件路径%
    Return
}

;删除匹配行-----------------------------------------------------------------------------
DeleteMatchingLines(content, matchStr) {
    result := ""
    Loop, Parse, content, `n, `r  ; 处理各种换行符（\n 和 \r\n）
    {
        if (A_LoopField != matchStr) {
            result .= A_LoopField "`n"  ; 用换行符重新连接
        }
    }
    return RTrim(result, "`n")  ; 移除末尾多余的换行符
}

;将字符串中的 %变量名% 替换为变量值----------------------------------------------------------------
ReplaceVars(str) {
    ; 创建新字符串避免修改原始数据
    result := str

    ; 使用更可靠的正则表达式匹配 %变量名%
    pos := 1
    While (pos := RegExMatch(result, "OiU)%([\w#@$]+)%", match, pos)) {
        varName := match.Value(1)  ; 提取变量名

        ; 检查是否是内置变量或全局变量
        if IsLabel(varName) || (%varName% != "") {
            varValue := %varName%  ; 获取变量值

            ; 替换匹配部分
            result := RegExReplace(result, "U)\Q" match.Value() "\E", varValue, , 1, pos)
            pos += StrLen(varValue)  ; 调整位置
        } else {
            ; 如果不是有效变量，跳过
            pos += match.Len
        }
    }

    ; 处理转义的 %% 为 %
    result := StrReplace(result, "``%``%", "``%")
    return result
}

;给行首加[文件名]-----------------------------------------------------------------------------
给行首加文件名(str) {
    result := ""
    Loop, Parse, str, `n, `r  ; 处理各种换行符（\n 和 \r\n）
    {
        if  not (RegExMatch(A_LoopField, "^\s*$")){ ;不匹配空白行
            移除末尾斜杠:= RTrim(A_LoopField, "\")  ; 移除行尾的斜杠
            SplitPath, 移除末尾斜杠 , OutFileName, OutDir
            If (OutFileName =""){
                result .= "<" A_LoopField ">" A_LoopField "`n"
            }Else
                result .= "<" OutFileName ">" A_LoopField "`n"  ; 在行首添加文件名
        }
    }
    return RTrim(result, "`n")  ; 移除末尾多余的换行符
}

;══════════════════════════════════════════════════════════════════════════════════
;ToolTip提示，不使用 Sleep(它会停止当前线程).
;text内容，time显示时间,at显示长度, at显示宽度，divider省略词
ttip(text:="",time:="5000",at:="100", ay:="20",divider="......"){
    time:= - time
    ;MsgBox, %time%
    text2:=""
    if InStr(text, "`n"){
        Loop, parse, text, `n, `r
        {
            if (RegExMatch(A_LoopField, "^\s*$")) ;匹配空白行
                Continue
            if (strLen(A_LoopField) > at)
                text2 :=text2 . A_Index " " subStr(A_LoopField, 1, at/2) . divider . subStr(A_LoopField, -at/2) "`n"
            Else
                text2 :=text2 . A_Index " " A_LoopField "`n"
            if (A_Index > ay)
                Break
        }
    }Else
        text2:=分割字符串(text,at,"`n")
    ToolTip,%text2%
    SetTimer, RemoveToolTip, %time%
    return
}

;══════════════════════════════════════════════════════════════════════════════════
分割字符串(字符串:="",间隔长度:="50",间隔词:="`n"){
    pattern := ".{1," 间隔长度 "}"
    ; 创建一个空数组来存储匹配的结果
    matches := []
    ; 使用循环提取每10个字符
    while (RegExMatch(字符串, pattern, match)) {
        matches.Push(match) ; 将匹配的结果添加到数组中
        字符串 := SubStr(字符串, StrLen(match) + 1) ; 从文本中去掉已匹配的部分
    }
    ; 输出结果
    result:=""
    for index, value in matches {
        ;MsgBox, % "匹配结果 " index ": " value
        result:=result . index " " value . 间隔词
        if (index>20)
            Break
    }
    ;MsgBox, % result
    Return result
}

;══════════════════════════════════════════════════════════════════════════════════
Single(flag) { ;,返回1为重复,返回0为第一个运行
    DllCall("CreateMutex", "Ptr",0, "int",0, "str", "Ahk_Single_" flag)
    return A_LastError=0xB7 ? true : false
}

;---------------------------------------------------
跳转方式4(DialogHwnd,SelectedPath,是否按下确定 :="否") {
    hctl:=""
    ;ControlGet, hctl, Hwnd,, SysTreeView321, % "ahk_id" DialogHwnd
    for _, ctrl in ["SysTreeView321", "TsShellTreeView1", "TUiDirectoryTreeView1", "TFolderTreeView1", "TJamShellTree.UnicodeClass1"]
        ControlGet, hctl, Hwnd,, % ctrl, % "ahk_id" DialogHwnd
    until hctl

    If !(hctl){
        WinGet CtlList, ControlList, % "ahk_id" DialogHwnd
        Loop, Parse, CtlList, `n
        {
            if InStr(A_LoopField, "Tree"){
                ControlGet, hctl, Hwnd,, % A_LoopField, % "ahk_id" DialogHwnd
                break
            }
        }
    }

    ;MsgBox,%hctl%
    ;Clipboard := hctl
    if hctl {
        RTV := new RemoteTreeview(hctl)

        PathTree := GetExplorerPathTree(SelectedPath)
        Loop, Parse, PathTree, `n, `r
        {
            Level := A_LoopField

            loop
            {
                重复次数:= A_Index

                指定句柄 := RTV.GetHandleByText(Level,重复次数)
                if !(指定句柄) {
                    Loop, 15
                    {
                        指定句柄 := RTV.GetHandleByText(Level,重复次数)
                        Sleep, 10
                        if 指定句柄
                            Break
                    }
                }

                ;MsgBox, 测试 %Level% %指定句柄%

                if 指定句柄 {

                    父节点句柄:= RTV.GetParent(指定句柄)
                    If 父节点句柄{
                        if (父节点句柄 = 上一层句柄) {
                            最终选中句柄 := 指定句柄
                            RTV.SetSelection(最终选中句柄, 0)
                            RTV.Expand(最终选中句柄)
                            if ErrorLevel
                                RTV.Expand(最终选中句柄)
                            Break
                        }
                    }Else{
                        最终选中句柄 := 指定句柄
                        RTV.SetSelection(最终选中句柄, 0)
                        RTV.Expand(最终选中句柄)
                        if ErrorLevel
                            RTV.Expand(最终选中句柄)
                        Break
                    }

                }Else{
                    Break
                }
            }
            上一层level := Level
            上一层句柄 := 指定句柄
        }

        if (是否按下确定 = "是"){
            ;MsgBox, 1
            WinActivate % "ahk_id" DialogHwnd
            WinWaitActive % "ahk_id" DialogHwnd, , 2
            ;Sleep, 500
            ControlFocus, SysTreeView321, % "ahk_id" DialogHwnd
            ControlSend, SysTreeView321, {enter},% "ahk_id" DialogHwnd
            ;RTV.Check(最终选中句柄, true)
            ;RTV.SetSelection(最终选中句柄)
        }
        ;MsgBox, %最终选中句柄%
        最终选中句柄:=""

    }else{
        $DialogType := SmellsLikeAFileDialog(DialogHwnd)
        FeedDialog%$DialogType%(DialogHwnd, SelectedPath)
    }
}

; ==================================================================================================================================
;获取路径的树结构
GetExplorerPathTree(FolderPath) {
    Shell := ComObjCreate("Shell.Application")
    Folder := Shell.NameSpace(FolderPath)
    PathTree := ""
    Loop
        PathTree := Folder.Self.Name "`n" PathTree
    Until !(Folder := Folder.ParentFolder)
    Return trim(PathTree, "`n")
}

;--------------------------------------------------------------------------------------------------
; Title:  Remote TreeView class
;         This class allows a script to work with TreeViews controlled by a third party process.
;
;         8/30/2012  Released for beta testing
;
;         8/31/2012  Added a wait parameter to SetSelection
;                    Changed name of ExpandCollapse to Expand
;                    Changed default WaitTime of Expand to 0
;
;         9/2/2012	 Removed GetState method and replaced it with the IsBold, IsChecked, IsExpanded
; 					 and IsSelected methods.
;
;         9/7/2012   Added Check method.
;                    For ease of use, changed parameters of SetSelection, Expand and IsChecked methods.
;
;         9/17/2012  Extended the "Full" option of GetNext() to allow it to transverse sub-trees.
;                    Given a starting node, all decendents of that node will be  transversed depth
;                    first. Those nodes which are not descendants of the starting node will NOT be
;                    visited. To traverse the entire tree, including the real root, pass zero as the
;                    starting node.
;
;         11/02/2014 Fix for GetText and ddditional function from just me
;                    See http://ahkscript.org/boards/viewtopic.php?f=5&t=4998#p29339
;
class RemoteTreeView
{
    ; ======================================================================================================================
    ; Function:         Constants for TreeView controls
    ; Version:          1.0.00.00/2012-04-01/just me
    ; ======================================================================================================================
    ; CCM_FIRST = 0x2000
    ; TV_FIRST  = 0x1100
    ; TVN_FIRST = -400
    ; ======================================================================================================================
    ; Class ================================================================================================================
    WC_TREEVIEW             := "SysTreeView32"
    ; Messages =============================================================================================================
    TVM_CREATEDRAGIMAGE     := 0x1112 ; (TV_FIRST + 18)
    TVM_DELETEITEM          := 0x1101 ; (TV_FIRST + 1)
    TVM_EDITLABELA          := 0x110E ; (TV_FIRST + 14)
    TVM_EDITLABELW          := 0x1141 ; (TV_FIRST + 65)
    TVM_ENDEDITLABELNOW     := 0x1116 ; (TV_FIRST + 22)
    TVM_ENSUREVISIBLE       := 0x1114 ; (TV_FIRST + 20)
    TVM_EXPAND              := 0x1102 ; (TV_FIRST + 2)
    TVM_GETBKCOLOR          := 0x112F ; (TV_FIRST + 31)
    TVM_GETCOUNT            := 0x1105 ; (TV_FIRST + 5)
    TVM_GETEDITCONTROL      := 0x110F ; (TV_FIRST + 15)
    TVM_GETEXTENDEDSTYLE    := 0x112D ; (TV_FIRST + 45)
    TVM_GETIMAGELIST        := 0x1108 ; (TV_FIRST + 8)
    TVM_GETINDENT           := 0x1106 ; (TV_FIRST + 6)
    TVM_GETINSERTMARKCOLOR  := 0x1126 ; (TV_FIRST + 38)
    TVM_GETISEARCHSTRINGA   := 0x1117 ; (TV_FIRST + 23)
    TVM_GETISEARCHSTRINGW   := 0x1140 ; (TV_FIRST + 64)
    TVM_GETITEMA            := 0x110C ; (TV_FIRST + 12)
    TVM_GETITEMHEIGHT       := 0x111C ; (TV_FIRST + 28)
    TVM_GETITEMPARTRECT     := 0x1148 ; (TV_FIRST + 72) ; >= Vista
    TVM_GETITEMRECT         := 0x1104 ; (TV_FIRST + 4)
    TVM_GETITEMSTATE        := 0x1127 ; (TV_FIRST + 39)
    TVM_GETITEMW            := 0x113E ; (TV_FIRST + 62)
    TVM_GETLINECOLOR        := 0x1129 ; (TV_FIRST + 41)
    TVM_GETNEXTITEM         := 0x110A ; (TV_FIRST + 10)
    TVM_GETSCROLLTIME       := 0x1122 ; (TV_FIRST + 34)
    TVM_GETSELECTEDCOUNT    := 0x1146 ; (TV_FIRST + 70) ; >= Vista
    TVM_GETTEXTCOLOR        := 0x1120 ; (TV_FIRST + 32)
    TVM_GETTOOLTIPS         := 0x1119 ; (TV_FIRST + 25)
    TVM_GETUNICODEFORMAT    := 0x2006 ; (CCM_FIRST + 6) CCM_GETUNICODEFORMAT
    TVM_GETVISIBLECOUNT     := 0x1110 ; (TV_FIRST + 16)
    TVM_HITTEST             := 0x1111 ; (TV_FIRST + 17)
    TVM_INSERTITEMA         := 0x1100 ; (TV_FIRST + 0)
    TVM_INSERTITEMW         := 0x1142 ; (TV_FIRST + 50)
    TVM_MAPACCIDTOHTREEITEM := 0x112A ; (TV_FIRST + 42)
    TVM_MAPHTREEITEMTOACCID := 0x112B ; (TV_FIRST + 43)
    TVM_SELECTITEM          := 0x110B ; (TV_FIRST + 11)
    TVM_SETAUTOSCROLLINFO   := 0x113B ; (TV_FIRST + 59)
    TVM_SETBKCOLOR          := 0x111D ; (TV_FIRST + 29)
    TVM_SETEXTENDEDSTYLE    := 0x112C ; (TV_FIRST + 44)
    TVM_SETIMAGELIST        := 0x1109 ; (TV_FIRST + 9)
    TVM_SETINDENT           := 0x1107 ; (TV_FIRST + 7)
    TVM_SETINSERTMARK       := 0x111A ; (TV_FIRST + 26)
    TVM_SETINSERTMARKCOLOR  := 0x1125 ; (TV_FIRST + 37)
    TVM_SETITEMA            := 0x110D ; (TV_FIRST + 13)
    TVM_SETITEMHEIGHT       := 0x111B ; (TV_FIRST + 27)
    TVM_SETITEMW            := 0x113F ; (TV_FIRST + 63)
    TVM_SETLINECOLOR        := 0x1128 ; (TV_FIRST + 40)
    TVM_SETSCROLLTIME       := 0x1121 ; (TV_FIRST + 33)
    TVM_SETTEXTCOLOR        := 0x111E ; (TV_FIRST + 30)
    TVM_SETTOOLTIPS         := 0x1118 ; (TV_FIRST + 24)
    TVM_SETUNICODEFORMAT    := 0x2005 ; (CCM_FIRST + 5) ; CCM_SETUNICODEFORMAT
    TVM_SHOWINFOTIP         := 0x1147 ; (TV_FIRST + 71) ; >= Vista
    TVM_SORTCHILDREN        := 0x1113 ; (TV_FIRST + 19)
    TVM_SORTCHILDRENCB      := 0x1115 ; (TV_FIRST + 21)
    ; Notifications ========================================================================================================
    TVN_ASYNCDRAW           := -420 ; (TVN_FIRST - 20) >= Vista
    TVN_BEGINDRAGA          := -427 ; (TVN_FIRST - 7)
    TVN_BEGINDRAGW          := -456 ; (TVN_FIRST - 56)
    TVN_BEGINLABELEDITA     := -410 ; (TVN_FIRST - 10)
    TVN_BEGINLABELEDITW     := -456 ; (TVN_FIRST - 59)
    TVN_BEGINRDRAGA         := -408 ; (TVN_FIRST - 8)
    TVN_BEGINRDRAGW         := -457 ; (TVN_FIRST - 57)
    TVN_DELETEITEMA         := -409 ; (TVN_FIRST - 9)
    TVN_DELETEITEMW         := -458 ; (TVN_FIRST - 58)
    TVN_ENDLABELEDITA       := -411 ; (TVN_FIRST - 11)
    TVN_ENDLABELEDITW       := -460 ; (TVN_FIRST - 60)
    TVN_GETDISPINFOA        := -403 ; (TVN_FIRST - 3)
    TVN_GETDISPINFOW        := -452 ; (TVN_FIRST - 52)
    TVN_GETINFOTIPA         := -412 ; (TVN_FIRST - 13)
    TVN_GETINFOTIPW         := -414 ; (TVN_FIRST - 14)
    TVN_ITEMCHANGEDA        := -418 ; (TVN_FIRST - 18) ; >= Vista
    TVN_ITEMCHANGEDW        := -419 ; (TVN_FIRST - 19) ; >= Vista
    TVN_ITEMCHANGINGA       := -416 ; (TVN_FIRST - 16) ; >= Vista
    TVN_ITEMCHANGINGW       := -417 ; (TVN_FIRST - 17) ; >= Vista
    TVN_ITEMEXPANDEDA       := -406 ; (TVN_FIRST - 6)
    TVN_ITEMEXPANDEDW       := -455 ; (TVN_FIRST - 55)
    TVN_ITEMEXPANDINGA      := -405 ; (TVN_FIRST - 5)
    TVN_ITEMEXPANDINGW      := -454 ; (TVN_FIRST - 54)
    TVN_KEYDOWN             := -412 ; (TVN_FIRST - 12)
    TVN_SELCHANGEDA         := -402 ; (TVN_FIRST - 2)
    TVN_SELCHANGEDW         := -451 ; (TVN_FIRST - 51)
    TVN_SELCHANGINGA        := -401 ; (TVN_FIRST - 1)
    TVN_SELCHANGINGW        := -450 ; (TVN_FIRST - 50)
    TVN_SETDISPINFOA        := -404 ; (TVN_FIRST - 4)
    TVN_SETDISPINFOW        := -453 ; (TVN_FIRST - 53)
    TVN_SINGLEEXPAND        := -415 ; (TVN_FIRST - 15)
    ; Styles ===============================================================================================================
    TVS_CHECKBOXES          := 0x0100
    TVS_DISABLEDRAGDROP     := 0x0010
    TVS_EDITLABELS          := 0x0008
    TVS_FULLROWSELECT       := 0x1000
    TVS_HASBUTTONS          := 0x0001
    TVS_HASLINES            := 0x0002
    TVS_INFOTIP             := 0x0800
    TVS_LINESATROOT         := 0x0004
    TVS_NOHSCROLL           := 0x8000 ; TVS_NOSCROLL overrides this
    TVS_NONEVENHEIGHT       := 0x4000
    TVS_NOSCROLL            := 0x2000
    TVS_NOTOOLTIPS          := 0x0080
    TVS_RTLREADING          := 0x0040
    TVS_SHOWSELALWAYS       := 0x0020
    TVS_SINGLEEXPAND        := 0x0400
    TVS_TRACKSELECT         := 0x0200
    ; Exstyles =============================================================================================================
    TVS_EX_AUTOHSCROLL         := 0x0020 ; >= Vista
    TVS_EX_DIMMEDCHECKBOXES    := 0x0200 ; >= Vista
    TVS_EX_DOUBLEBUFFER        := 0x0004 ; >= Vista
    TVS_EX_DRAWIMAGEASYNC      := 0x0400 ; >= Vista
    TVS_EX_EXCLUSIONCHECKBOXES := 0x0100 ; >= Vista
    TVS_EX_FADEINOUTEXPANDOS   := 0x0040 ; >= Vista
    TVS_EX_MULTISELECT         := 0x0002 ; >= Vista - Not supported. Do not use.
    TVS_EX_NOINDENTSTATE       := 0x0008 ; >= Vista
    TVS_EX_NOSINGLECOLLAPSE    := 0x0001 ; >= Vista - Intended for internal use; not recommended for use in applications.
    TVS_EX_PARTIALCHECKBOXES   := 0x0080 ; >= Vista
    TVS_EX_RICHTOOLTIP         := 0x0010 ; >= Vista
    ; Others ===============================================================================================================
    ; Item flags
    TVIF_CHILDREN           := 0x0040
    TVIF_DI_SETITEM         := 0x1000
    TVIF_EXPANDEDIMAGE      := 0x0200 ; >= Vista
    TVIF_HANDLE             := 0x0010
    TVIF_IMAGE              := 0x0002
    TVIF_INTEGRAL           := 0x0080
    TVIF_PARAM              := 0x0004
    TVIF_SELECTEDIMAGE      := 0x0020
    TVIF_STATE              := 0x0008
    TVIF_STATEEX            := 0x0100 ; >= Vista
    TVIF_TEXT               := 0x0001
    ; Item states
    TVIS_BOLD               := 0x0010
    TVIS_CUT                := 0x0004
    TVIS_DROPHILITED        := 0x0008
    TVIS_EXPANDED           := 0x0020
    TVIS_EXPANDEDONCE       := 0x0040
    TVIS_EXPANDPARTIAL      := 0x0080
    TVIS_OVERLAYMASK        := 0x0F00
    TVIS_SELECTED           := 0x0002
    TVIS_STATEIMAGEMASK     := 0xF000
    TVIS_USERMASK           := 0xF000
    ; TVITEMEX uStateEx
    TVIS_EX_ALL             := 0x0002 ; not documented
    TVIS_EX_DISABLED        := 0x0002 ; >= Vista
    TVIS_EX_FLAT            := 0x0001
    ; TVINSERTSTRUCT hInsertAfter
    TVI_FIRST               := -65535 ; (-0x0FFFF)
    TVI_LAST                := -65534 ; (-0x0FFFE)
    TVI_ROOT                := -65536 ; (-0x10000)
    TVI_SORT                := -65533 ; (-0x0FFFD)
    ; TVM_EXPAND wParam
    TVE_COLLAPSE            := 0x0001
    TVE_COLLAPSERESET       := 0x8000
    TVE_EXPAND              := 0x0002
    TVE_EXPANDPARTIAL       := 0x4000
    TVE_TOGGLE              := 0x0003
    ; TVM_GETIMAGELIST wParam
    TVSIL_NORMAL            := 0
    TVSIL_STATE             := 2
    ; TVM_GETNEXTITEM wParam
    TVGN_CARET              := 0x0009
    TVGN_CHILD              := 0x0004
    TVGN_DROPHILITE         := 0x0008
    TVGN_FIRSTVISIBLE       := 0x0005
    TVGN_LASTVISIBLE        := 0x000A
    TVGN_NEXT               := 0x0001
    TVGN_NEXTSELECTED       := 0x000B ; >= Vista (MSDN)
    TVGN_NEXTVISIBLE        := 0x0006
    TVGN_PARENT             := 0x0003
    TVGN_PREVIOUS           := 0x0002
    TVGN_PREVIOUSVISIBLE    := 0x0007
    TVGN_ROOT               := 0x0000
    ; TVM_SELECTITEM wParam
    TVSI_NOSINGLEEXPAND     := 0x8000 ; Should not conflict with TVGN flags.
    ; TVHITTESTINFO flags
    TVHT_ABOVE              := 0x0100
    TVHT_BELOW              := 0x0200
    TVHT_NOWHERE            := 0x0001
    TVHT_ONITEMBUTTON       := 0x0010
    TVHT_ONITEMICON         := 0x0002
    TVHT_ONITEMINDENT       := 0x0008
    TVHT_ONITEMLABEL        := 0x0004
    TVHT_ONITEMRIGHT        := 0x0020
    TVHT_ONITEMSTATEICON    := 0x0040
    TVHT_TOLEFT             := 0x0800
    TVHT_TORIGHT            := 0x0400
    TVHT_ONITEM             := 0x0046 ; (TVHT_ONITEMICON | TVHT_ONITEMLABEL | TVHT_ONITEMSTATEICON)
    ; TVGETITEMPARTRECTINFO partID (>= Vista)
    TVGIPR_BUTTON           := 0x0001
    ; NMTREEVIEW action
    TVC_BYKEYBOARD          := 0x0002
    TVC_BYMOUSE             := 0x0001
    TVC_UNKNOWN             := 0x0000
    ; TVN_SINGLEEXPAND return codes
    TVNRET_DEFAULT          := 0
    TVNRET_SKIPOLD          := 1
    TVNRET_SKIPNEW          := 2
    ; ======================================================================================================================

    PAGE_NOACCESS          := 0x01
    PAGE_READONLY          := 0x02
    PAGE_READWRITE         := 0x04
    PAGE_WRITECOPY         := 0x08
    PAGE_EXECUTE           := 0x10
    PAGE_EXECUTE_READ      := 0x20
    PAGE_EXECUTE_READWRITE := 0x40
    PAGE_EXECUTE_WRITECOPY := 0x80
    PAGE_GUARD            := 0x100
    PAGE_NOCACHE          := 0x200
    PAGE_WRITECOMBINE     := 0x400
    MEM_COMMIT           := 0x1000
    MEM_RESERVE          := 0x2000
    MEM_DECOMMIT         := 0x4000
    MEM_RELEASE          := 0x8000
    MEM_FREE            := 0x10000
    MEM_PRIVATE         := 0x20000
    MEM_MAPPED          := 0x40000
    MEM_RESET           := 0x80000
    MEM_TOP_DOWN       := 0x100000
    MEM_WRITE_WATCH    := 0x200000
    MEM_PHYSICAL       := 0x400000
    MEM_ROTATE         := 0x800000
    MEM_LARGE_PAGES  := 0x20000000
    MEM_4MB_PAGES    := 0x80000000

    PROCESS_TERMINATE                  := (0x0001)
    PROCESS_CREATE_THREAD              := (0x0002)
    PROCESS_SET_SESSIONID              := (0x0004)
    PROCESS_VM_OPERATION               := (0x0008)
    PROCESS_VM_READ                    := (0x0010)
    PROCESS_VM_WRITE                   := (0x0020)
    PROCESS_DUP_HANDLE                 := (0x0040)
    PROCESS_CREATE_PROCESS             := (0x0080)
    PROCESS_SET_QUOTA                  := (0x0100)
    PROCESS_SET_INFORMATION            := (0x0200)
    PROCESS_QUERY_INFORMATION          := (0x0400)
    PROCESS_SUSPEND_RESUME             := (0x0800)
    PROCESS_QUERY_LIMITED_INFORMATION  := (0x1000)

    ;----------------------------------------------------------------------------------------------
    ; Method: __New
    ;         Stores the TreeView's Control HWnd in the object for later use
    ;
    ; Parameters:
    ;         TVHwnd			- HWND of the TreeView control
    ;
    ; Returns:
    ;         Nothing
    ;
    __New(TVHwnd){
        this.TVHwnd := TVHwnd
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: GetHandleByText
    ;         Retrieves the currently item with a specific text
    ;
    ; Parameters:
    ;         text			- Text of the item
    ;         index			- Index of item if you do not want to use the first item
    ;
    ; Returns:
    ;         Handle of Item
    ;
    GetHandleByText(Text, index := 1) {
        hItem := "0"    ; Causes the loop's first iteration to start the search at the top of the tree.
        i := 0
        Loop {
            hItem := this.GetNext(hItem, "Full")
            if !hItem{ ; No more items in tree.
                return false
            }
            if (this.GetText(hItem)=Text){
                i++
                if (index = i){
                    return hItem
                }
            }
        }
        return false
    }
    ;----------------------------------------------------------------------------------------------
    ; Method: SetSelection
    ;         Makes the given item selected and expanded. Optionally scrolls the
    ;         TreeView so the item is visible.
    ;
    ; Parameters:
    ;         pItem			    - Handle to the item you wish selected
    ;         defaultAction     - Determines of the default action is activated
    ;                         true : Send an Enter (default)
    ;                         false : do noting
    ;
    ; Returns:
    ;         TRUE if successful, or FALSE otherwise
    ;
    SetSelection(pItem, defaultAction := true){
        ; ORI SendMessage this.TVM_SELECTITEM, this.TVGN_CARET|this.TVSI_NOSINGLEEXPAND, pItem, , % "ahk_id " this.TVHwnd
        ; sle118 :
        ; SendMessage this.TVM_SELECTITEM, this.TVGN_FIRSTVISIBLE, pItem, , % "ahk_id " this.TVHwnd
        SendMessage this.TVM_SELECTITEM, this.TVGN_CARET, pItem, , % "ahk_id " this.TVHwnd
        if (defaultAction){
            Controlsend,  , {Enter}, % "ahk_id " this.TVHwnd
        }
        return ErrorLevel
    }
    ;----------------------------------------------------------------------------------------------
    ; Method: SetSelectionByText
    ;         Makes the given item selected and expanded. Optionally scrolls the
    ;         TreeView so the item is visible.
    ;
    ; Parameters:
    ;         text			    - Text of the item you wish selected
    ;         defaultAction     - Determines of the default action is activated
    ;                               true : Send an Enter (default)
    ;                               false : do noting
    ;         index			    - Index of item if you do not want to use the first item
    ;
    ; Returns:
    ;         TRUE if successful, or FALSE otherwise
    ;
    SetSelectionByText(text, defaultAction := true, index := 1) {
        ; hItem := "0"    ; Causes the loop's first iteration to start the search at the top of the tree.
        hItem := this.GetHandleByText(text, index)
        if hItem{
            return this.SetSelection(hItem, defaultAction)
        }
        return false
    }
    ;----------------------------------------------------------------------------------------------
    ; Method: GetSelection
    ;         Retrieves the currently selected item
    ;
    ; Parameters:
    ;         None
    ;
    ; Returns:
    ;         Handle to the selected item if successful, Null otherwise.
    ;
    GetSelection(){
        SendMessage this.TVM_GETNEXTITEM, this.TVGN_CARET, 0, , % "ahk_id " this.TVHwnd
        return ErrorLevel
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: GetRoot
    ;         Retrieves the root item of the treeview
    ;
    ; Parameters:
    ;         None
    ;
    ; Returns:
    ;         Handle to the topmost or very first item of the tree-view control
    ;         if successful, NULL otherwise.
    ;
    GetRoot(){
        SendMessage this.TVM_GETNEXTITEM, this.TVGN_ROOT, 0, , % "ahk_id " this.TVHwnd
        return ErrorLevel
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: GetParent
    ;         Retrieves an item's parent
    ;
    ; Parameters:
    ;         pItem			- Handle to the item
    ;
    ; Returns:
    ;         Handle to the parent of the specified item. Returns
    ;         NULL if the item being retrieved is the root node of the tree.
    ;
    GetParent(pItem){
        SendMessage this.TVM_GETNEXTITEM, this.TVGN_PARENT, pItem, , % "ahk_id " this.TVHwnd
        return ErrorLevel
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: GetChild
    ;         Retrieves an item's first child
    ;
    ; Parameters:
    ;         pItem			- Handle to the item
    ;
    ; Returns:
    ;         Handle to the first Child of the specified item, NULL otherwise.
    ;
    GetChild(pItem){
        SendMessage this.TVM_GETNEXTITEM, this.TVGN_CHILD, pItem, , % "ahk_id " this.TVHwnd
        return ErrorLevel
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: GetNext
    ;         Returns the handle of the sibling below the specified item (or 0 if none).
    ;
    ; Parameters:
    ;         pItem			- (Optional) Handle to the item
    ;
    ;         flag          - (Optional) "FULL" or "F"
    ;
    ; Returns:
    ;         This method has the following modes:
    ;              1. When all parameters are omitted, it returns the handle
    ;                 of the first/top item in the TreeView (or 0 if none).
    ;
    ;              2. When the only first parameter (pItem) is present, it returns the
    ;                 handle of the sibling below the specified item (or 0 if none).
    ;                 If the first parameter is 0, it returns the handle of the first/top
    ;                 item in the TreeView (or 0 if none).
    ;
    ;              3. When the second parameter is "Full" or "F", the first time GetNext()
    ;                 is called the hItem passed is considered the "root" of a sub-tree that
    ;                 will be transversed in a depth first manner. No nodes except the
    ;                 decendents of that "root" will be visited. To traverse the entire tree,
    ;                 including the real root, pass zero in the first call.
    ;
    ;                 When all descendants have benn visited, the method returns zero.
    ;
    ; Example:
    ;				hItem = 0  ; Start the search at the top of the tree.
    ;				Loop
    ;				{
    ;					hItem := MyTV.GetNext(hItem, "Full")
    ;					if not hItem  ; No more items in tree.
    ;						break
    ;					ItemText := MyTV.GetText(hItem)
    ;					MsgBox The next Item is %hItem%, whose text is "%ItemText%".
    ;				}
    ;
    GetNext(pItem = 0, flag = ""){
        static Root := -1

        if (RegExMatch(flag, "i)^\s*(F|Full)\s*$")) {
            if (Root = -1) {
                Root := pItem
            }
            SendMessage this.TVM_GETNEXTITEM, this.TVGN_CHILD, pItem, , % "ahk_id " this.TVHwnd
            if (ErrorLevel = 0) {
                SendMessage this.TVM_GETNEXTITEM, this.TVGN_NEXT, pItem, , % "ahk_id " this.TVHwnd
                if (ErrorLevel = 0) {
                    Loop {
                        SendMessage this.TVM_GETNEXTITEM, this.TVGN_PARENT, pItem, , % "ahk_id " this.TVHwnd
                        if (ErrorLevel = Root) {
                            Root := -1
                            return 0
                        }
                        pItem := ErrorLevel
                        SendMessage this.TVM_GETNEXTITEM, this.TVGN_NEXT, pItem, , % "ahk_id " this.TVHwnd
                    } until ErrorLevel
                }
            }
            return ErrorLevel
        }

        Root := -1
        if (!pItem)
            SendMessage this.TVM_GETNEXTITEM, this.TVGN_ROOT, 0, , % "ahk_id " this.TVHwnd
        else
            SendMessage this.TVM_GETNEXTITEM, this.TVGN_NEXT, pItem, , % "ahk_id " this.TVHwnd
        return ErrorLevel
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: GetPrev
    ;         Returns the handle of the sibling above the specified item (or 0 if none).
    ;
    ; Parameters:
    ;         pItem			- Handle to the item
    ;
    ; Returns:
    ;         Handle of the sibling above the specified item (or 0 if none).
    ;
    GetPrev(pItem){
        SendMessage this.TVM_GETNEXTITEM, this.TVGN_PREVIOUS, pItem, , % "ahk_id " this.TVHwnd
        return ErrorLevel
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: Expand
    ;         Expands or collapses the specified tree node
    ;
    ; Parameters:
    ;         pItem			- Handle to the item
    ;
    ;         flag			- Determines whether the node is expanded or collapsed.
    ;                         true : expand the node (default)
    ;                         false : collapse the node
    ;
    ;
    ; Returns:
    ;         Nonzero if the operation was successful, or zero otherwise.
    ;
    Expand(pItem, DoExpand = true){
        flag := DoExpand ? this.TVE_EXPAND : this.TVE_COLLAPSE
        SendMessage this.TVM_EXPAND, flag, pItem, , % "ahk_id " this.TVHwnd
        return ErrorLevel
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: Check
    ;         Changes the state of a treeview item's check box
    ;
    ; Parameters:
    ;         pItem			- Handle to the item
    ;
    ;         fCheck        - If true, check the node
    ;                         If false, uncheck the node
    ;
    ;         Force			- If true (default), prevents this method from failing due to
    ;                         the node having an invalid initial state. See IsChecked
    ;                         method for more info.
    ;
    ; Returns:
    ;         Returns true if if successful, otherwise false
    ;
    ; Remarks:
    ;         This method makes pItem the current selection.
    ;
    Check(pItem, fCheck, Force = true){
        SavedDelay := A_KeyDelay
        SetKeyDelay 30

        CurrentState := this.IsChecked(pItem, false)
        if (CurrentState = -1)
            if (Force) {
                ControlSend, , {Space}, % "ahk_id " this.TVHwnd
                CurrentState := this.IsChecked(pItem, false)
            }
            else
                return false

        if (CurrentState and not fCheck) or (not CurrentState and fCheck )
            ControlSend, , {Space}, % "ahk_id " this.TVHwnd

        SetKeyDelay %SavedDelay%
        return true
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: GetText
    ;         Retrieves the text/name of the specified node
    ;
    ; Parameters:
    ;         pItem         - Handle to the item
    ;
    ; Returns:
    ;         The text/name of the specified Item. If the text is longer than 127, only
    ;         the first 127 characters are retrieved.
    ;
    ; Fix from just me (http://ahkscript.org/boards/viewtopic.php?f=5&t=4998#p29339)
    ;
    GetText(pItem){
        this.TVM_GETITEM := A_IsUnicode ? this.TVM_GETITEMW : this.TVM_GETITEMA

        WinGet, ProcessId, pid, % "ahk_id " this.TVHwnd
        hProcess := this.OpenProcess(this.PROCESS_VM_OPERATION|this.PROCESS_VM_READ
            |this.PROCESS_VM_WRITE|this.PROCESS_QUERY_INFORMATION
            , false, ProcessId)

        ; Try to determine the bitness of the remote tree-view's process
        ProcessIs32Bit := A_PtrSize = 8 ? False : True
        If (A_Is64bitOS) && DllCall("Kernel32.dll\IsWow64Process", "Ptr", hProcess, "UIntP", WOW64)
            ProcessIs32Bit := WOW64

        Size := ProcessIs32Bit ?  60 : 80 ; Size of a TVITEMEX structure

        _tvi := this.VirtualAllocEx(hProcess, 0, Size, this.MEM_COMMIT, this.PAGE_READWRITE)
        _txt := this.VirtualAllocEx(hProcess, 0, 256,  this.MEM_COMMIT, this.PAGE_READWRITE)

        ; TVITEMEX Structure
        VarSetCapacity(tvi, Size, 0)
        NumPut(this.TVIF_TEXT|this.TVIF_HANDLE, tvi, 0, "UInt")
        If (ProcessIs32Bit){
            NumPut(pItem, tvi,  4, "UInt")
            NumPut(_txt , tvi, 16, "UInt")
            NumPut(127  , tvi, 20, "UInt")
        } Else {
            NumPut(pItem, tvi,  8, "UInt64")
            NumPut(_txt , tvi, 24, "UInt64")
            NumPut(127  , tvi, 32, "UInt")
        }

        VarSetCapacity(txt, 256, 0)
        this.WriteProcessMemory(hProcess, _tvi, &tvi, Size)
        SendMessage this.TVM_GETITEM, 0, _tvi, ,  % "ahk_id " this.TVHwnd
        this.ReadProcessMemory(hProcess, _txt, txt, 256)

        this.VirtualFreeEx(hProcess, _txt, 0, this.MEM_RELEASE)
        this.VirtualFreeEx(hProcess, _tvi, 0, this.MEM_RELEASE)
        this.CloseHandle(hProcess)

        return txt
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: EditLabel
    ;         Begins in-place editing of the specified item's text, replacing the text of the
    ;         item with a single-line edit control containing the text. This method implicitly
    ;         selects and focuses the specified item.
    ;
    ; Parameters:
    ;         pItem			- Handle to the item
    ;
    ; Returns:
    ;         Returns the handle to the edit control used to edit the item text if successful,
    ;         or NULL otherwise. When the user completes or cancels editing, the edit control
    ;         is destroyed and the handle is no longer valid.
    ;
    EditLabel(pItem){
        this.TVM_EDITLABEL := A_IsUnicode ? this.TVM_EDITLABELW : this.TVM_EDITLABELA
        SendMessage this.TVM_EDITLABEL, 0, pItem, , % "ahk_id " this.TVHwnd
        return ErrorLevel
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: GetCount
    ;         Returns the total number of expanded items in the control
    ;
    ; Parameters:
    ;         None
    ;
    ; Returns:
    ;         Returns the total number of expanded items in the control
    ;
    GetCount(){
        SendMessage this.TVM_GETCOUNT, 0, 0, , % "ahk_id " this.TVHwnd
        return ErrorLevel
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: IsChecked
    ;         Retrieves an item's checked status
    ;
    ; Parameters:
    ;         pItem			- Handle to the item
    ;
    ;         Force			- If true (default), forces the node to return a valid state.
    ;                         Since this involves toggling the state of the check box, it
    ;                         can have undesired side effects. Make this false to disable
    ;                         this feature.
    ; Returns:
    ;         Returns 1 if the item is checked, 0 if unchecked.
    ;
    ;         Returns -1 if the checkbox state cannot be determined because no checkbox
    ;         image is currently associated with the node and Force is false.
    ;
    ; Remarks:
    ;         Due to a "feature" of Windows, a checkbox can be displayed even if no checkbox image
    ;         is associated with the node. It is important to either check the actual value returned
    ;         or make the Force parameter true.
    ;
    ;         This method makes pItem the current selection.
    ;
    IsChecked(pItem, Force = true){
        SavedDelay := A_KeyDelay
        SetKeyDelay 30

        this.SetSelection(pItem)
        SendMessage this.TVM_GETITEMSTATE, pItem, 0, , % "ahk_id " this.TVHwnd
        State := ((ErrorLevel & this.TVIS_STATEIMAGEMASK) >> 12) - 1

        if (State = -1 and Force) {
            ControlSend, , {Space 2}, % "ahk_id " this.TVHwnd
            SendMessage this.TVM_GETITEMSTATE, pItem, 0, , % "ahk_id " this.TVHwnd
            State := ((ErrorLevel & this.TVIS_STATEIMAGEMASK) >> 12) - 1
        }

        SetKeyDelay %SavedDelay%
        return State
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: IsBold
    ;         Check if a node is in bold font
    ;
    ; Parameters:
    ;         pItem			- Handle to the item
    ;
    ; Returns:
    ;         Returns true if the item is in bold, false otherwise.
    ;
    IsBold(pItem){
        SendMessage this.TVM_GETITEMSTATE, pItem, 0, , % "ahk_id " this.TVHwnd
        return (ErrorLevel & this.TVIS_BOLD) >> 4
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: IsExpanded
    ;         Check if a node has children and is expanded
    ;
    ; Parameters:
    ;         pItem			- Handle to the item
    ;
    ; Returns:
    ;         Returns true if the item has children and is expanded, false otherwise.
    ;
    IsExpanded(pItem){
        SendMessage this.TVM_GETITEMSTATE, pItem, 0, , % "ahk_id " this.TVHwnd
        return (ErrorLevel & this.TVIS_EXPANDED) >> 5
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: IsSelected
    ;         Check if a node is Selected
    ;
    ; Parameters:
    ;         pItem			- Handle to the item
    ;
    ; Returns:
    ;         Returns true if the item is selected, false otherwise.
    ;
    IsSelected(pItem){
        SendMessage, this.TVM_GETITEMSTATE, pItem, 0, , % "ahk_id " this.TVHwnd
        return (ErrorLevel & this.TVIS_SELECTED) >> 1
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: GetControlContent
    ;     Returns a text representation of the control content, indented with tabs.
    ;
    ; Parameters:
    ;         Level         - (Optional) Indention level
    ;         pItem   - (Optional) Handle to the starting item
    ;
    ; Returns:
    ;         A text representation of the control content

    GetControlContent(Level:=0, pItem:=0){
        passed := false
        ControlText =

        loop {
            SendMessage this.TVM_GETNEXTITEM, passed ? this.TVGN_NEXT : this.TVGN_CHILD , pItem, , % "ahk_id " this.TVHwnd
            if(ErrorLevel != 0){
                pItem := ErrorLevel

                while (A_Index < Level) {
                    ControlText .= "`t"
                }
                ControlText .= this.GetText(pItem) "`n"
                ; ControlText .= RegexReplace(this.GetText(pItem),"[-\.]","`t",donechanges,1) . "`n"
                NextLevel := Level+1

                ControlText .= this.GetControlContent(NextLevel,pItem, LowestLevel)
                passed=true
            } else {
                break
            }
        }

        return ControlText
    }

    ;==================================================================================================
    ;
    ;	Functions
    ;
    ;==================================================================================================

    ;----------------------------------------------------------------------------------------------
    ; Method: OpenProcess
    ;         Opens an existing local process object.
    ;
    ; Parameters:
    ;         DesiredAccess - The desired access to the process object.
    ;
    ;         InheritHandle - If this value is TRUE, processes created by this process will inherit
    ;                         the handle. Otherwise, the processes do not inherit this handle.
    ;
    ;         ProcessId     - The Process ID of the local process to be opened.
    ;
    ; Returns:
    ;         If the Method succeeds, the return value is an open handle to the specified process.
    ;         If the Method fails, the return value is NULL.
    ;
    OpenProcess(DesiredAccess, InheritHandle, ProcessId){
        return DllCall("OpenProcess"
            , "Int", DesiredAccess
            , "Int", InheritHandle
            , "Int", ProcessId
            , "Ptr")
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: CloseHandle
    ;         Closes an open object handle.
    ;
    ; Parameters:
    ;         hObject       - A valid handle to an open object
    ;
    ; Returns:
    ;         If the Method succeeds, the return value is nonzero.
    ;         If the Method fails, the return value is zero.
    ;
    CloseHandle(hObject){
        return DllCall("CloseHandle"
            , "Ptr", hObject
            , "Int")
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: VirtualAllocEx
    ;         Reserves or commits a region of memory within the virtual address space of the
    ;         specified process, and specifies the NUMA node for the physical memory.
    ;
    ; Parameters:
    ;         hProcess      - A valid handle to an open object. The handle must have the
    ;                         PROCESS_VM_OPERATION access right.
    ;
    ;         Address       - The pointer that specifies a desired starting address for the region
    ;                         of pages that you want to allocate.
    ;
    ;                         If you are reserving memory, the Method rounds this address down to
    ;                         the nearest multiple of the allocation granularity.
    ;
    ;                         If you are committing memory that is already reserved, the Method rounds
    ;                         this address down to the nearest page boundary. To determine the size of a
    ;                         page and the allocation granularity on the host computer, use the GetSystemInfo
    ;                         function.
    ;
    ;                         If Address is NULL, the function determines where to allocate the region.
    ;
    ;         Size          - The size of the region of memory to be allocated, in bytes.
    ;
    ;         AllocationType - The type of memory allocation. This parameter must contain ONE of the
    ;                          following values:
    ;								MEM_COMMIT
    ;								MEM_RESERVE
    ;								MEM_RESET
    ;
    ;         ProtectType   - The memory protection for the region of pages to be allocated. If the
    ;                         pages are being committed, you can specify any one of the memory protection
    ;                         constants:
    ;								 PAGE_NOACCESS
    ;								 PAGE_READONLY
    ;								 PAGE_READWRITE
    ;								 PAGE_WRITECOPY
    ;								 PAGE_EXECUTE
    ;								 PAGE_EXECUTE_READ
    ;								 PAGE_EXECUTE_READWRITE
    ;								 PAGE_EXECUTE_WRITECOPY
    ;
    ; Returns:
    ;         If the Method succeeds, the return value is the base address of the allocated region of pages.
    ;         If the Method fails, the return value is NULL.
    ;
    VirtualAllocEx(hProcess, Address, Size, AllocationType, ProtectType){
        return DllCall("VirtualAllocEx"
            , "Ptr", hProcess
            , "Ptr", Address
            , "UInt", Size
            , "UInt", AllocationType
            , "UInt", ProtectType
            , "Ptr")
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: VirtualFreeEx
    ;         Releases, decommits, or releases and decommits a region of memory within the
    ;         virtual address space of a specified process
    ;
    ; Parameters:
    ;         hProcess      - A valid handle to an open object. The handle must have the
    ;                         PROCESS_VM_OPERATION access right.
    ;
    ;         Address       - The pointer that specifies a desired starting address for the region
    ;                         to be freed. If the dwFreeType parameter is MEM_RELEASE, lpAddress
    ;                         must be the base address returned by the VirtualAllocEx Method when
    ;                         the region is reserved.
    ;
    ;         Size          - The size of the region of memory to be allocated, in bytes.
    ;
    ;                         If the FreeType parameter is MEM_RELEASE, dwSize must be 0 (zero). The Method
    ;                         frees the entire region that is reserved in the initial allocation call to
    ;                         VirtualAllocEx.
    ;
    ;                         If FreeType is MEM_DECOMMIT, the Method decommits all memory pages that
    ;                         contain one or more bytes in the range from the Address parameter to
    ;                         (lpAddress+dwSize). This means, for example, that a 2-byte region of memory
    ;                         that straddles a page boundary causes both pages to be decommitted. If Address
    ;                         is the base address returned by VirtualAllocEx and dwSize is 0 (zero), the
    ;                         Method decommits the entire region that is allocated by VirtualAllocEx. After
    ;                         that, the entire region is in the reserved state.
    ;
    ;         FreeType      - The type of free operation. This parameter can be one of the following values:
    ;								MEM_DECOMMIT
    ;								MEM_RELEASE
    ;
    ; Returns:
    ;         If the Method succeeds, the return value is a nonzero value.
    ;         If the Method fails, the return value is 0 (zero).
    ;
    VirtualFreeEx(hProcess, Address, Size, FType){
        return DllCall("VirtualFreeEx"
            , "Ptr", hProcess
            , "Ptr", Address
            , "UINT", Size
            , "UInt", FType
            , "Int")
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: WriteProcessMemory
    ;         Writes data to an area of memory in a specified process. The entire area to be written
    ;         to must be accessible or the operation fails
    ;
    ; Parameters:
    ;         hProcess      - A valid handle to an open object. The handle must have the
    ;                         PROCESS_VM_WRITE and PROCESS_VM_OPERATION access right.
    ;
    ;         BaseAddress   - A pointer to the base address in the specified process to which data
    ;                         is written. Before data transfer occurs, the system verifies that all
    ;                         data in the base address and memory of the specified size is accessible
    ;                         for write access, and if it is not accessible, the Method fails.
    ;
    ;         Buffer        - A pointer to the buffer that contains data to be written in the address
    ;                         space of the specified process.
    ;
    ;         Size          - The number of bytes to be written to the specified process.
    ;
    ;         NumberOfBytesWritten
    ;                       - A pointer to a variable that receives the number of bytes transferred
    ;                         into the specified process. This parameter is optional. If NumberOfBytesWritten
    ;                         is NULL, the parameter is ignored.
    ;
    ; Returns:
    ;         If the Method succeeds, the return value is a nonzero value.
    ;         If the Method fails, the return value is 0 (zero).
    ;
    WriteProcessMemory(hProcess, BaseAddress, Buffer, Size, ByRef NumberOfBytesWritten = 0){
        return DllCall("WriteProcessMemory"
            , "Ptr", hProcess
            , "Ptr", BaseAddress
            , "Ptr", Buffer
            , "Uint", Size
            , "UInt*", NumberOfBytesWritten
            , "Int")
    }

    ;----------------------------------------------------------------------------------------------
    ; Method: ReadProcessMemory
    ;         Reads data from an area of memory in a specified process. The entire area to be read
    ;         must be accessible or the operation fails
    ;
    ; Parameters:
    ;         hProcess      - A valid handle to an open object. The handle must have the
    ;                         PROCESS_VM_READ access right.
    ;
    ;         BaseAddress   - A pointer to the base address in the specified process from which to
    ;                         read. Before any data transfer occurs, the system verifies that all data
    ;                         in the base address and memory of the specified size is accessible for read
    ;                         access, and if it is not accessible the Method fails.
    ;
    ;         Buffer        - A pointer to a buffer that receives the contents from the address space
    ;                         of the specified process.
    ;
    ;         Size          - The number of bytes to be read from the specified process.
    ;
    ;         NumberOfBytesWritten
    ;                       - A pointer to a variable that receives the number of bytes transferred
    ;                         into the specified buffer. If lpNumberOfBytesRead is NULL, the parameter
    ;                         is ignored.
    ;
    ; Returns:
    ;         If the Method succeeds, the return value is a nonzero value.
    ;         If the Method fails, the return value is 0 (zero).
    ;
    ReadProcessMemory(hProcess, BaseAddress, ByRef Buffer, Size, ByRef NumberOfBytesRead = 0){
        return DllCall("ReadProcessMemory"
            , "Ptr", hProcess
            , "Ptr", BaseAddress
            , "Ptr", &Buffer
            , "UInt", Size
            , "UInt*", NumberOfBytesRead
            , "Int")
    }

}

FilterExistingPaths(paths) {
    existingPaths := ""
    Loop, Parse, paths, `n, `r  ; 处理Windows（`r`n）和Unix（`n）换行符
    {
        currentPath := Trim(A_LoopField)  ; 移除两端空格和换行符
        if (currentPath = "")
            Continue

        ; --- 开始清洗路径，提取用于检测的“纯净”路径 ---
        realPath := currentPath

        ; 1. 移除 ? 及其后面的自定义名称
        if (Pos := InStr(realPath, "?"))
            realPath := SubStr(realPath, 1, Pos - 1)

        ; 2. 移除 = 及其前面的程序专属标识 (如 ahk_exe dopus.exe=)
        if (Pos := InStr(realPath, "="))
            realPath := SubStr(realPath, Pos + 1)

        ; 3. 移除双引号
        realPath := StrReplace(realPath, """")

        ; 4. 替换双斜杠 \\ 和正斜杠 / 为单斜杠 \
        realPath := RegExReplace(realPath, "\\\\|/", "\")

        ; 5. 再次清理两端可能因为拆分而残留的空格
        realPath := Trim(realPath)
        ; ------------------------------------------------

        ; 使用最纯粹的路径进行验证，但原封不动地保留包含配置参数的原字符串
        if (FileExist(realPath))
            existingPaths .= currentPath . "`n"
    }
    return Trim(existingPaths, "`n")  ; 移除末尾多余的换行符
}

程序专属路径筛选(str, 指定窗口id:=""){
    str2:=""
    Loop, Parse, str, `n, `r
    {
        if not (RegExMatch(A_LoopField, "^\s*$")){  ; 跳过空行
            if RegExMatch(A_LoopField, "=") {   ; 包含等号的行
                StringSplit, parts, A_LoopField, =
                返回指定窗口id := WinExist(parts1)
                if (返回指定窗口id = 指定窗口id) {
                    str2 .= parts2 . "`n"
                }
                continue
            }

            str2 .= A_LoopField . "`n"
        }
    }
    Return Trim(str2, "`n")
}

; 定义带超时的 RunWait 函数
RunWaitWithTimeout(Command, TimeoutMs := 30000)
{
    Run, %Command%

    MaxWaitTime := 200
    StartTime := A_TickCount
    Loop
    {
        if FileExist(A_Temp "\pathlist.txt")    ;如果生成了文件
            Break
        if (A_TickCount - StartTime > MaxWaitTime)  ; 检查是否超时
            Break

    }
}

;[读取配置]
Var_Read(rValue,defVar:="",Section名:="基础配置",Config:="个人配置.ini",是否删除默认项:="是"){
    IniRead, regVar,%Config%, %Section名%, %rValue%,% defVar ? defVar : A_Space

    if(regVar!=""){
        if(defVar!="" && regVar=defVar){
            if (是否删除默认项 = "是")
                IniDelete, %Config%, %Section名%, %rValue%
            return defVar
        }else
            return regVar
    }else{
        if (是否删除默认项 = "是")
            IniDelete, %Config%, %Section名%, %rValue%
        return defVar
    }
}

;[写入配置]
Var_Set(vGui, var, sz,Section名:="基础配置",Config:="个人配置.ini"){
    StringCaseSense, On
    if(vGui!=var){
        if(vGui=""){
            IniDelete,%Config%,%Section名%, %sz%
        }else{
            IniWrite,%vGui%,%Config%, %Section名%, %sz%
        }
    }
    StringCaseSense, Off
}

; 暗黑模式相关函数
Menu_Dark(d) { ; 0=Default  1=AllowDark  2=ForceDark  3=ForceLight  4=Max
    static uxtheme := DllCall("GetModuleHandle", "str", "uxtheme", "ptr")
    static SetPreferredAppMode := DllCall("GetProcAddress", "ptr", uxtheme, "ptr", 135, "ptr")
    static FlushMenuThemes := DllCall("GetProcAddress", "ptr", uxtheme, "ptr", 136, "ptr")

    DllCall(SetPreferredAppMode, "int", d) ; 0=Default  1=AllowDark  2=ForceDark  3=ForceLight  4=Max
    DllCall(FlushMenuThemes)
}

; 读取系统深色模式状态
IsDarkMode() {
    ; 注册表路径和值名称
    static RegPath := "HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize"
    static ValueName := "AppsUseLightTheme"

    ; 读取注册表值
    RegRead, AppsUseLightTheme, %RegPath%, %ValueName%

    ; AppsUseLightTheme = 0 表示深色模式，1 表示浅色模式
    return (AppsUseLightTheme = 0)
}

;获取窗口大小函数--------------------------------------
;hwnd := WinExist("A")
;读取客户端区域的宽度（w）和高度（h）
;GetWindowRect(hwnd, x, y)
;GetClientSize(hwnd, w, h)
GetClientSize(hwnd, ByRef w, ByRef h) {
    VarSetCapacity(rect, 16)
        , DllCall("GetClientRect", "uint", hwnd, "uint", &rect)
    w := NumGet(rect, 8, "int")
        , h := NumGet(rect, 12, "int")
}
GetWindowRect(hwnd, ByRef x, ByRef y) {
    VarSetCapacity(rect, 16, 0)
        , DllCall("GetWindowRect", "Ptr", hwnd, "Ptr", &rect)
    x := NumGet(rect, 0, "int")
    y := NumGet(rect, 4, "int")
}
;获取窗口大小函数--------------------------------------

;守护一个或多个语句不受 Throw 语句抛出的运行时错误和异常的影响.
runtry(str,是否新建:="关闭"){
    if not FileExist(str){
        if (是否新建="开启"){
            FileCreateDir, %str%
            Sleep, 50
        }
    }
    try{
        Run, % str
    } catch {
        ttip("无法打开该路径: " str,3000)
    }
}

检测窗口列表的窗口是否激活(list123){
    Loop, parse, list123, `n, `r
    {
        SetTitleMatchMode RegEx
        if WinActive(A_LoopField)
            return true
    }
    return false
}

;-------------------------------------------

; 函数：检查文件中是否存在包含目标字符串的行
; 参数：
;   filePath - 文本文件路径
;   targetString - 要查找的字符串
; 返回值：
;   成功找到：返回匹配行的完整内容
;   未找到：返回空字符串 ""
;   文件读取错误：返回 "FILE_ERROR"
CheckStringInFile(filePath, targetString) {
    ; 尝试读取文件
    FileRead, fileContent, %filePath%
    ;MsgBox, %fileContent%
    if (ErrorLevel)  ; 文件读取失败
        return "FILE_ERROR"

    ; 逐行检查
    foundLine := ""
    Loop, Parse, fileContent, `n, `r  ; 处理不同换行符
    {
        if InStr(A_LoopField, targetString) and WinExist("ahk_id " A_LoopField)
        {
            foundLine := A_LoopField
            break  ; 找到后立即退出循环
        }
    }

    return foundLine
}

; ==========================================
; 函数：IsProcessElevated(PID)
; 作用：判断指定 PID 的进程是否以管理员权限运行
; 返回值：1 = 是管理员； 0 = 不是管理员； -1 = 发生错误/无法检测
; ==========================================
IsProcessElevated(PID) {
    ; PROCESS_QUERY_LIMITED_INFORMATION = 0x1000
    hProcess := DllCall("OpenProcess", "UInt", 0x1000, "Int", 0, "UInt", PID, "Ptr")

    if (!hProcess) {
        ; 如果当前 AHK 脚本是普通权限，尝试读取管理员进程时，API 会返回“拒绝访问” (Error 5)
        ; 遇到这种情况，可以合理推断目标进程的权限比当前脚本高（即属于管理员或系统进程）
        if (A_LastError == 5)
            return 1
        return -1
    }

    ; TOKEN_QUERY = 0x0008
    hToken := 0
    if (!DllCall("Advapi32.dll\OpenProcessToken", "Ptr", hProcess, "UInt", 0x0008, "PtrP", hToken)) {
        DllCall("CloseHandle", "Ptr", hProcess)
        return -1
    }

    ; TokenElevation class = 20
    VarSetCapacity(elevation, 4, 0)
    size := 0
    success := DllCall("Advapi32.dll\GetTokenInformation"
        , "Ptr", hToken
        , "Int", 20          ; 20 代表查询 TokenElevation
        , "Ptr", &elevation
        , "UInt", 4
        , "UIntP", size)

    isElevated := NumGet(elevation, 0, "UInt")

    ; 释放句柄防内存泄漏
    DllCall("CloseHandle", "Ptr", hToken)
    DllCall("CloseHandle", "Ptr", hProcess)

    return success ? isElevated : -1
}

;==================================================================================================
; 【常用路径 · 原始写法归一化】2026-11-07
; ini 的 [常用路径] / [常用路径N] 段允许这些写法：
;   %A_Desktop%?桌面                            内置变量 + ?别名
;   ahk_exe QQ.exe=D:\软件\安装版               程序专属路径
;   ahk_exe QQ.exe=D:\\软件\\单文件             双斜杠（需开启"替换双斜杠单反斜杠双引号"）
;   ahk_exe dopus.exe="D:/软件/绿色版"?绿色     双引号 + 正斜杠 + 别名
; 列表/菜单里显示的是"展开并清洗后的真实路径"，与 ini 里的原始行并不相同。
; 右键"从常用中移除"拿到的是显示值，直接拿它去 DeleteMatchingLines 做整行精确比较时，
; 上面几种写法永远匹配不上，删除会静默失败。下面这组函数负责把原始行换算成显示值再比较。
;==================================================================================================

; 把一行 ini 原始写法换算成列表/菜单中显示的真实路径。
; 窗口ID      : 与 程序专属路径筛选() 使用同一个窗口 ID
; 是否替换斜杠: "开启" 时移除双引号并把 \\ 与 / 统一成 \（与读取配置时的处理链保持一致）
; 严格        : true  = 程序专属行仅在窗口匹配时才返回路径（与用户实际看到的列表一致）
;               false = 忽略窗口判断，直接剥离 "程序条件=" 前缀（兜底，保证一定能删掉）
; 返回 "" 表示该行在当前窗口不可见 / 无有效路径
常用行转显示路径(原始行, 窗口ID := "", 是否替换斜杠 := "关闭", 严格 := true) {
    行 := Trim(原始行)
    if (行 = "" or SubStr(行, 1, 1) = ";")
        return ""

    行 := ReplaceVars(行)

    if (严格) {
        行 := 程序专属路径筛选(行, 窗口ID)
        if (行 = "")
            return ""
    } else {
        if (Pos := InStr(行, "="))
            行 := SubStr(行, Pos + 1)
    }

    if (行 = "")
        return ""
    if (是否替换斜杠 = "开启")
        行 := RegExReplace(StrReplace(行, """", ""), "\\\\|/", "\")
    ; 与 更新ListView内容() / ShowMenu 一致：去掉 ?别名，只留真实路径
    if (Pos := InStr(行, "?"))
        行 := SubStr(行, 1, Pos - 1)

    return Trim(行)
}

; Windows 路径比较：忽略首尾空格、忽略大小写、忽略末尾反斜杠
常用路径相等(a, b) {
    a := Trim(a), b := Trim(b)
    if (a = "" or b = "")
        return false
    return (RTrim(a, "\") = RTrim(b, "\"))
}

; 右键可多选，选中值是 `n 分隔的多行
选中列表包含(选中列表, 值) {
    Loop, Parse, 选中列表, `n, `r
    {
        if (常用路径相等(A_LoopField, 值))
            return true
    }
    return false
}

; 从指定 ini 段中删除"显示值命中"的原始行，原封不动保留其它行的原始写法。
; 返回被删除的行数（0 = 没找到）。
从常用段删除匹配(段名, ini路径, 选中列表, 窗口ID, 是否替换斜杠) {
    原始段 := Var_Read("", "", 段名, ini路径, "是")
    if (Trim(原始段) = "")
        return 0

    待删 := {}
    命中数 := 0

    ; 第一轮：严格匹配，只删当前窗口真正能看到的行
    ; 先保存 A_Index，避免被子函数内部的循环改掉
    Loop, Parse, 原始段, `n, `r
    {
        当前行号 := A_Index
        显示值 := 常用行转显示路径(A_LoopField, 窗口ID, 是否替换斜杠, true)
        if (显示值 != "" and 选中列表包含(选中列表, 显示值)) {
            待删[当前行号] := true
            命中数++
        }
    }

    ; 第二轮：严格模式一个都没命中时放宽窗口判断（例如跟随的窗口已切换），
    ; 保证用户点"从常用中移除"一定能删掉，而不是静默失败。
    if (命中数 = 0) {
        Loop, Parse, 原始段, `n, `r
        {
            当前行号 := A_Index
            显示值 := 常用行转显示路径(A_LoopField, 窗口ID, 是否替换斜杠, false)
            if (显示值 != "" and 选中列表包含(选中列表, 显示值)) {
                待删[当前行号] := true
                命中数++
            }
        }
    }

    if (命中数 = 0)
        return 0

    新段 := ""
    Loop, Parse, 原始段, `n, `r
    {
        当前行号 := A_Index
        if (RegExMatch(A_LoopField, "^\s*$"))
            Continue
        if (待删[当前行号])
            Continue
        新段 .= A_LoopField "`n"
    }
    新段 := RTrim(新段, "`n")

    IniDelete, %ini路径%, %段名%
    if (新段 != "")
        IniWrite, %新段%, %ini路径%, %段名%

    return 命中数
}

;====================================================================================
; 【常驻窗口自动恢复】
;   场景：在设置里点保存、或用托盘菜单切换界面风格时，主程序会整体重启；
;   重启第一步就把所有常驻跟随窗口 kill 掉，于是「另存为窗口」旁边的常驻窗口
;   就再也不会自己回来（对话框已经打开过，不会再有弹出事件）。
;   做法：
;     1) 常驻窗口显示成功后，把自己的启动参数记到 %A_Temp%\XY_常驻恢复\<目标窗口句柄>.txt
;     2) 主程序重启时先写一个「正在重载」标记再去关窗口；常驻窗口关闭时看到标记
;        就保留记录（说明是重启导致的关闭，不是用户主动关的）
;     3) 主程序启动完按记录重新拉起常驻窗口，并清理掉失效记录
;====================================================================================
常驻恢复_目录() {
    return A_Temp . "\XY_常驻恢复"
}

常驻恢复_标记路径() {
    return 常驻恢复_目录() . "\重载中.mark"
}

常驻恢复_记录路径(目标句柄) {
    return 常驻恢复_目录() . "\" . 目标句柄 . ".txt"
}

; 写入/刷新自己的恢复记录（附加参数为启动时的第 3 个参数，如「全局版」）
常驻恢复_写入(目标句柄, 附加参数 := "") {
    if (目标句柄 = "")
        return
    FileCreateDir, % 常驻恢复_目录()
    FileDelete, % 常驻恢复_记录路径(目标句柄)
    FileAppend, %附加参数%, % 常驻恢复_记录路径(目标句柄), UTF-8
}

; 用户真正关掉这个常驻窗口（或跟随的窗口没了）时删掉记录
常驻恢复_清除(目标句柄) {
    if (目标句柄 = "")
        return
    FileDelete, % 常驻恢复_记录路径(目标句柄)
}

; 当前是否处于「主程序正在重载」的过程中
常驻恢复_重载中() {
    return FileExist(常驻恢复_标记路径()) ? 1 : 0
}

; 主程序：开始重载——先打标记，这样随后被关掉的常驻窗口不会删掉记录
常驻恢复_开始重载() {
    FileCreateDir, % 常驻恢复_目录()
    FileDelete, % 常驻恢复_标记路径()
    FileAppend, 1, % 常驻恢复_标记路径()
}

; 主程序：启动完成后按记录重新拉起常驻窗口，并清掉标记与失效记录
常驻恢复_执行(脚本目录) {
    FileDelete, % 常驻恢复_标记路径()
    if !InStr(FileExist(常驻恢复_目录()), "D")
        return
    Loop, Files, % 常驻恢复_目录() . "\*.txt"
    {
        目标句柄 := RegExReplace(A_LoopFileName, "i)\.txt$")
        FileRead, 附加参数, %A_LoopFileFullPath%
        附加参数 := Trim(附加参数, " `t`r`n")
        ; 被跟随的窗口（打开/另存为对话框）还在，才需要恢复；否则记录作废
        if (目标句柄 = "") or !WinExist("ahk_id " 目标句柄) {
            FileDelete, %A_LoopFileFullPath%
            continue
        }
        启动参数 := "-常驻窗口跟随 " 目标句柄
        if (附加参数 != "")
            启动参数 .= " " 附加参数
        Run, "%A_AhkPath%" "%脚本目录%\常驻跟随窗口.ahk" %启动参数%
    }
}

