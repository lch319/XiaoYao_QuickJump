#SingleInstance Off ;~可多开脚本
;#SingleInstance,Force ;~运行替换旧实例
#NoTrayIcon ;~不显示托盘图标
#Persistent ;;~让脚本持久运行
#Include %A_ScriptDir%\公用函数.ahk
#Include %A_ScriptDir%\语言包.ahk
#Include %A_ScriptDir%\XY_现代UI.ahk

; 说明：本文件为「现代界面」本体，界面风格分发只存在于 常驻跟随窗口.ahk，
; 此处不能再放分发逻辑，否则会无限自我重启（Run 自己 → ExitApp → 再 Run…）。
;===============================================================

SplitPath, A_ScriptDir,, localeRoot
I18n_Init(localeRoot)

SetWinDelay, -1 ;设置在每次执行窗口命令,使用 -1 表示无延时
SetBatchLines, -1   ;让操作以最快速度进行.
SetTimer, ExitScript, -5000 ; 设置5秒后执行退出函数

;F1::
;global 参数1 := "-常驻窗口跟随"
;global 参数2 := "0x700404"
global 参数1 := A_Args[1]
global 参数2 := A_Args[2]
global 参数3 := A_Args[3]
global 参数4 := A_Args[4]

;【新增】常用路径变更广播：某个常驻窗口移除/添加常用后，通知其它常驻窗口即时刷新
global 常用变更消息 := DllCall("user32\RegisterWindowMessage", "Str", "XiaoYao_QuickJump_FavChanged", "UInt")
if (常用变更消息)
    OnMessage(常用变更消息, "收到常用变更通知")

;功能一:
if (参数1="-常驻窗口跟随"){
    DetectHiddenWindows, off
    if !WinExist("ahk_id " 参数2) or (参数2="")
        ExitApp
    Else
        SetTimer,父窗口关闭运行事件, 1 ;每1毫秒检测一次父窗口是否关闭

    ;避免重复打开
    if (Single(参数2)) {  ;独一无二的字符串用于识别脚本,或者称为指纹?
        ExitApp
    }
    Single(参数2)

    global 唯一性:= 参数2 ;获取当前活动窗口的ID
    global 窗口标题名称:="常用路径跳转" 唯一性
    ;[读取用户自定义配置]-------------------------------------
    ;global 自动弹出常驻窗口:="开启"
    ;常驻搜索窗口呼出热键=^d

    ;父窗口X, 父窗口Y, 父窗口W, 父窗口H
    global 窗口初始坐标x:= "父窗口X + 父窗口W"
    global 窗口初始坐标y:= "父窗口Y + 20"
    global 默认右侧贴边 := false, 默认贴边高度 := false

    global 窗口初始宽度:= "240"
    global 窗口初始高度:= "360"

    global 窗口背景颜色:=""
    global 窗口字体颜色:=""
    global 窗口字体名称:="WenQuanYi Micro Hei"
    global 窗口字体大小:="12"
    global 窗口透明度:="225"

    global 文件夹名显示在前:="关闭"
    ;[读取软件自己的配置]------------------------------------------------
    global 跳转方式:="1"
    global 历史跳转保留数:="5"
    global DO的收藏夹:="开启"
    global 自动按修改时间排序:="关闭"
    global 修改时间排序方向:="降序"

    ;global 软件安装路径:="D:\RunAny\PortableSoft\XiaoYao_快速跳转"
    SplitPath, A_ScriptDir, , parentDir
    ;SplitPath, parentDir, , parentDir2
    global 软件安装路径:= parentDir
    ;MsgBox, %软件安装路径%
    if not FileExist(软件安装路径 "\个人配置.ini")
        FileCopy,%软件安装路径%\ICO\默认.ini, %软件安装路径%\个人配置.ini

    if FileExist(软件安装路径 "\个人配置.ini"){
        ;自定义常用路径2:=ReplaceVars(Var_Read("","","常用路径",软件安装路径 "\个人配置.ini","是"))
        替换双斜杠单反斜杠双引号:=Var_Read("替换双斜杠单反斜杠双引号","关闭","基础配置",软件安装路径 "\个人配置.ini","是")
        DO的收藏夹:=Var_Read("DO的收藏夹","开启","基础配置",软件安装路径 "\个人配置.ini","是")
        跳转方式:=Var_Read("跳转方式","1","基础配置",软件安装路径 "\个人配置.ini","是")
        历史跳转保留数:=Var_Read("历史跳转保留数","5","基础配置",软件安装路径 "\个人配置.ini","是")
        自动按修改时间排序:=Var_Read("自动按修改时间排序","关闭","基础配置",软件安装路径 "\个人配置.ini","否")
        修改时间排序方向:=Var_Read("修改时间排序方向","降序","基础配置",软件安装路径 "\个人配置.ini","否")
        自动弹出常驻窗口:=Var_Read("自动弹出常驻窗口","开启","基础配置",软件安装路径 "\个人配置.ini","是")
        窗口初始坐标x:=Var_Read("窗口初始坐标x","父窗口X + 父窗口W","基础配置",软件安装路径 "\个人配置.ini","是")
        窗口初始坐标y:=Var_Read("窗口初始坐标y","父窗口Y + 20","基础配置",软件安装路径 "\个人配置.ini","是")
        窗口初始宽度:=Var_Read("窗口初始宽度","300","基础配置",软件安装路径 "\个人配置.ini","是")
        窗口初始高度:=Var_Read("窗口初始高度","360","基础配置",软件安装路径 "\个人配置.ini","是")
        窗口背景颜色:=Var_Read("窗口背景颜色","","基础配置",软件安装路径 "\个人配置.ini","是")
        窗口字体颜色:=Var_Read("窗口字体颜色","","基础配置",软件安装路径 "\个人配置.ini","是")
        窗口字体名称:=Var_Read("窗口字体名称","","基础配置",软件安装路径 "\个人配置.ini","是")
        窗口字体大小:=Var_Read("窗口字体大小","9","基础配置",软件安装路径 "\个人配置.ini","是")
        窗口透明度:=Var_Read("窗口透明度","225","基础配置",软件安装路径 "\个人配置.ini","是")
        global 文件夹名显示在前:=Var_Read("文件夹名显示在前","关闭","基础配置",软件安装路径 "\个人配置.ini","是")
        全局性菜单项功能:=Var_Read("全局性菜单项功能","复制到剪切板","基础配置",软件安装路径 "\个人配置.ini","是")
        初始文本框内容:=Var_Read("初始文本框内容","当前打开","基础配置",软件安装路径 "\个人配置.ini","是")
        失效路径显示设置:=Var_Read("失效路径显示设置","开启","基础配置",软件安装路径 "\个人配置.ini","是")
        给dc发送热键:=Var_Read("给dc发送热键","^+{F12}","基础配置",软件安装路径 "\个人配置.ini","是")
        窗口文本行距:=Var_Read("窗口文本行距","20","基础配置",软件安装路径 "\个人配置.ini","是")
        屏蔽xiaoyao窗口列表:=Var_Read("","ahk_exe IDMan.exe","窗口列表2",软件安装路径 "\个人配置.ini","是")
        屏蔽xiaoyao程序列表:=Var_Read("屏蔽xiaoyao程序列表","War3.exe,dota2.exe,League of Legends.exe","基础配置",软件安装路径 "\个人配置.ini","是")
        深浅主题切换:=Var_Read("深浅主题切换","跟随系统","基础配置",软件安装路径 "\个人配置.ini","是")
        自动弹出常驻窗口次数:=Var_Read("自动弹出常驻窗口次数","0","基础配置",软件安装路径 "\个人配置.ini","是")

        自定义_当前打开:=Var_Read("自定义_当前打开","1","基础配置",软件安装路径 "\个人配置.ini","是")
        自定义_常用路径:=Var_Read("自定义_常用路径","1","基础配置",软件安装路径 "\个人配置.ini","是")
        自定义_历史打开:=Var_Read("自定义_历史打开","1","基础配置",软件安装路径 "\个人配置.ini","是")
        自定义_全部路径:=Var_Read("自定义_全部路径","1","基础配置",软件安装路径 "\个人配置.ini","是")
        自定义_do收藏夹:=Var_Read("自定义_do收藏夹","1","基础配置",软件安装路径 "\个人配置.ini","是")
        自定义_粘贴:=Var_Read("自定义_粘贴","1","基础配置",软件安装路径 "\个人配置.ini","是")
        自定义_更多:=Var_Read("自定义_更多","1","基础配置",软件安装路径 "\个人配置.ini","是")

        自定义_当前打开_文本 :=Var_Read("自定义_当前打开_文本","当前","基础配置",软件安装路径 "\个人配置.ini","是")
        自定义_常用路径_文本 :=Var_Read("自定义_常用路径_文本","常用","基础配置",软件安装路径 "\个人配置.ini","是")
        自定义_历史打开_文本 :=Var_Read("自定义_历史打开_文本","历史","基础配置",软件安装路径 "\个人配置.ini","是")
        自定义_全部路径_文本 :=Var_Read("自定义_全部路径_文本","全部","基础配置",软件安装路径 "\个人配置.ini","是")
        自定义_do收藏夹_文本 :=Var_Read("自定义_do收藏夹_文本","dopus","基础配置",软件安装路径 "\个人配置.ini","是")
        自定义_粘贴_文本 :=Var_Read("自定义_粘贴_文本","粘贴","基础配置",软件安装路径 "\个人配置.ini","是")
        自定义_更多_文本 :=Var_Read("自定义_更多_文本","更多","基础配置",软件安装路径 "\个人配置.ini","是")

        global 名称列最大宽度:=Var_Read("名称列最大宽度","200","基础配置",软件安装路径 "\个人配置.ini","是")
        global 单击运行跳转:=Var_Read("单击运行跳转","关闭","基础配置",软件安装路径 "\个人配置.ini","是")

        global 悬停提示状态:=Var_Read("悬停提示状态","1","基础配置",软件安装路径 "\个人配置.ini","是")
        global 延迟悬停显示:=Var_Read("延迟悬停显示","300","基础配置",软件安装路径 "\个人配置.ini","是")
        global 不存在时新建:=Var_Read("不存在时新建","关闭","基础配置",软件安装路径 "\个人配置.ini","是")
        global 隐藏标题栏:=Var_Read("隐藏标题栏","关闭","基础配置",软件安装路径 "\个人配置.ini","是")
        global 现代UI强调色:=Var_Read("现代UI强调色","","基础配置",软件安装路径 "\个人配置.ini","是")

        gosub, 重新读取分组常用路径
    }
    ;-----------------------------------------------------------------------------------
    global ev排除列表:=Var_Read("ev排除列表","!C:\Windows* !?:\$RECYCLE.BIN* !?:\Users\*\AppData\Local\Temp\* !?:\Users\*\AppData\Roaming\*","基础配置",软件安装路径 "\个人配置.ini","是")
    global 返回的最多结果次数:=Var_Read("返回的最多结果次数","150","基础配置",软件安装路径 "\个人配置.ini","是")
    global 启用ev进行搜索:=Var_Read("启用ev进行搜索","开启","基础配置",软件安装路径 "\个人配置.ini","是")
    global 搜索延迟:=Var_Read("搜索延迟","50","基础配置",软件安装路径 "\个人配置.ini","是")
    ; 上一次搜索的关键字（原来借用 searchbox 里的静态变量，跨函数取不到，等于没有去重）
    global 搜索上次文本:=""

    if (启用ev进行搜索="开启"){
        ;指定Everything.dll或Everything64.dll的路径
        global evdll位置:= A_ScriptDir
        global everyDLL
        ;[检查当前运行Everything的位数]
        if(FileExist(evdll位置 "\Everything.dll")){
            everyDLL:=DllCall("LoadLibrary", str, "Everything.dll") ? "Everything.dll" : "Everything64.dll"
        }else if(FileExist(evdll位置 "\Everything64.dll")){
            everyDLL:=DllCall("LoadLibrary", str, "Everything64.dll") ? "Everything64.dll" : "Everything.dll"
        }
        ;Else{
        ;MsgBox, 16, 错误, 未找到Everything.dll或Everything64.dll文件.`n请将其放置在脚本同目录下或指定路径中.
        ;Return
        ;}
        ;最终确定DLL路径
        global everyDLL:=evdll位置 "\" everyDLL

        ;global ev排除列表:="!C:\Windows* !?:\$RECYCLE.BIN* !?:\Users\*\AppData\Local\Temp\* !?:\Users\*\AppData\Roaming\*"
        ;global 返回的最多结果次数:="150"
    }
    ;-------------------------------------------------------------------
    gosub,将所有内容路径加入到数组
    gosub,将所有内容路径加入到数组2

    ;【新增】记住当前列表对应的视图标签，右键移除/添加后据此即时刷新
    global 当前视图标签 := "当前打开"
    if (初始文本框内容="常用路径")
        当前视图标签 := "常用路径"
    Else if (初始文本框内容="历史打开")
        当前视图标签 := "历史打开"
    Else if (初始文本框内容="全部路径")
        当前视图标签 := "全部目录路径"
    Else if (初始文本框内容="do收藏夹")
        当前视图标签 := "do收藏夹"

    if (初始文本框内容="常用路径"){
        global 文本框内容写入:= 换行符转换为竖杠(移除空白行(自定义常用路径))
    }Else if (初始文本框内容="历史打开"){
        global 文本框内容写入:= 换行符转换为竖杠(移除空白行(历史所有路径))
    }Else if (初始文本框内容="全部路径"){
        global 文本框内容写入:= 换行符转换为竖杠(Trim(移除空白行(合并所有路径),"`n"))
    }Else if (初始文本框内容="do收藏夹"){
        global 文本框内容写入:= 换行符转换为竖杠(移除空白行(获取到的do收藏夹路径))
    }Else{
        global 文本框内容写入:= 换行符转换为竖杠(RemoveDuplicateLines(移除空白行(Trim(资管所有路径 "`n" do所有路径 "`n" tc所有路径 "`n" xy所有路径 "`n" qdir所有路径 "`n" dc所有路径 "`n" arke所有路径,"`n"))))
        if (文本框内容写入=""){
            global 文本框内容写入:= 换行符转换为竖杠(移除空白行(自定义常用路径))
            当前视图标签 := "常用路径"   ; 回退显示的是常用列表，视图标签同步
        }
    }
    gosub,显示常驻搜索窗口
    gosub,跟随当前窗口
    ; 【常驻窗口自动恢复】记下自己跟随的是哪个窗口。设置保存 / 切换界面风格会重启主程序，
    ; 主程序起来后据此把这个窗口重新拉起来，不用等对话框再弹一次
    常驻恢复_写入(参数2, 参数3)
    Return
}
if (参数1="-跳转事件"){
    global 跳转方式:="1"
    global 自动按修改时间排序:="关闭"
    global 修改时间排序方向:="降序"
    SplitPath, A_ScriptDir, , parentDir
    global 软件安装路径:= parentDir
    if not FileExist(软件安装路径 "\个人配置.ini")
        FileCopy,%软件安装路径%\ICO\默认.ini, %软件安装路径%\个人配置.ini

    if FileExist(软件安装路径 "\个人配置.ini"){
        跳转方式:=Var_Read("跳转方式","1","基础配置",软件安装路径 "\个人配置.ini","是")
        不存在时新建:=Var_Read("不存在时新建","关闭","基础配置",软件安装路径 "\个人配置.ini","是")
        自动按修改时间排序:=Var_Read("自动按修改时间排序","关闭","基础配置",软件安装路径 "\个人配置.ini","否")
        修改时间排序方向:=Var_Read("修改时间排序方向","降序","基础配置",软件安装路径 "\个人配置.ini","否")
    }
    另存为窗口id值:= 参数2
    跳转目标路径:= 参数3

    gosub,读取配置跳转方式
    ExitApp
}
;没有参数则关闭脚本
ExitApp
Return
;[显示窗口]-------------------------------------
显示常驻搜索窗口:
    if WinExist(窗口标题名称 " ahk_class AutoHotkeyGUI")
        ExitApp

    Gui,Destroy

    ;================ 现代界面：主题 ================
    是否深色 := (IsDarkMode() and 深浅主题切换="跟随系统") or (深浅主题切换="深色")
    if (是否深色)
        Menu_Dark(2)

    global Gui_winID
    ; 不要用 +Resize：那会给无边框窗口加一圈真实 WS_THICKFRAME 边框（约 7px/边），
    ; 窗口外框比客户区大，WinSet Region 的圆角就会错位。缩放由 UI 库自己做八向命中。
    ; GUI 和 Win32 共用客户区像素，只有自绘布局按 96 DPI 的设计尺寸计算。
    Gui, +ToolWindow -Caption -DPIScale +0x02000000 +HwndGui_winID  ; WS_CLIPCHILDREN
    FileAppend,%Gui_winID%`n,%A_Temp%\后台隐藏运行脚本记录.txt

    现代背景 := 是否深色 ? "1E2128" : "F7F8FA"
    现代控件背景 := 是否深色 ? "262B34" : "FFFFFF"
    现代文字 := 是否深色 ? "E7EAF0" : "1F2329"
    自定义背景 := MUI_规范化颜色(窗口背景颜色)
    if (自定义背景 != "")
        现代背景 := 自定义背景
    自定义文字 := MUI_规范化颜色(窗口字体颜色)
    if (自定义文字 != "")
        现代文字 := 自定义文字

    Gui, Color,%现代背景%,%现代控件背景%
    现代字体 := (窗口字体名称 != "" and 窗口字体名称 != "ERROR") ? 窗口字体名称 : "Microsoft YaHei UI"
    Gui, Font,c%现代文字% s%窗口字体大小%,%现代字体%

    窗口初始宽度 := Calculate(字符坐标替换(窗口初始宽度))
    窗口初始高度 := Calculate(字符坐标替换(窗口初始高度))
    if (窗口初始宽度 = "" or 窗口初始宽度 = "ERROR" or 窗口初始宽度 < 300)
        窗口初始宽度 := 340
    if (窗口初始高度 = "" or 窗口初始高度 = "ERROR" or 窗口初始高度 < 260)
        窗口初始高度 := 400
    窗口DPI := MUI_窗口DPI(Gui_winID)
    画布宽度 := Round(窗口初始宽度 * 窗口DPI / 96)
    画布高度 := Round(窗口初始高度 * 窗口DPI / 96)

    ; 自绘画布（SS_BITMAP 静态控件对鼠标透明，消息统一由父窗口处理）
    Gui, Add, Picture, 0xE x0 y0 w%画布宽度% h%画布高度% Hwnd现代画布句柄
    Gui, Add, Edit, x0 y0 w1 h1 -E0x200 -VScroll -Wrap Hwnd搜索框ID v搜索框输入值

    MUI_初始化(Gui_winID, 现代画布句柄, 搜索框ID, 画布宽度, 画布高度, 窗口DPI)
    MUI_主题(是否深色, 窗口背景颜色, 窗口字体颜色, 现代UI强调色)
    MUI.字体 := 现代字体
    MUI.字号 := 窗口字体大小
    ; 字号层级（标题 / 正文 / 路径 / 标签 / 页脚）统一由主字号派生，避免比例失衡
    MUI_派生字号()
    ; 行高：由显示模式（单行/双行）与真实字高共同决定，用户行距只做微调
    MUI_设置行距(窗口文本行距)
    MUI.显示标题栏 := (隐藏标题栏 = "开启") ? 0 : 1
    MUI.悬停提示 := (悬停提示状态 = "1") ? 1 : 0
    MUI.提示延迟 := 延迟悬停显示
    MUI.单击跳转 := (单击运行跳转 = "开启" and 参数3 != "全局版") ? 1 : 0
    MUI_布局计算()
    MUI_移动控件()
    gosub, 构建现代标签栏
    MUI_消息注册()
    ; 第三参数在系统 API 里是 fDrawFocused：true=即使获得焦点也显示提示文字。
    ; 现代窗口显示时焦点会自动落在搜索框上，必须为 true，否则提示一出现就被隐藏。
    EM_SETCUEBANNER(搜索框ID, T("follow.search_hint"), true)

    ; 默认贴边使用可见边界，自定义表达式继续用原有坐标变量。
    默认右侧贴边 := (RegExReplace(窗口初始坐标x, "\s+") = "父窗口X+父窗口W")
    默认贴边高度 := (RegExReplace(窗口初始坐标y, "\s+") = "父窗口Y+20")
    窗口初始坐标x := Calculate(字符坐标替换(窗口初始坐标x))
    窗口初始坐标y := Calculate(字符坐标替换(窗口初始坐标y))
    if (窗口初始坐标x="" || 窗口初始坐标x="ERROR")
        窗口初始坐标x:=100
    if (窗口初始坐标y="" || 窗口初始坐标y="ERROR")
        窗口初始坐标y:=100
    if (窗口初始坐标x="0" and 窗口初始坐标y="0" and !默认右侧贴边){
        CoordMode, Mouse, Screen
        MouseGetPos, 鼠标位置X, 鼠标位置Y
        窗口初始坐标x:=鼠标位置X
        窗口初始坐标y:=鼠标位置Y
    }
    if (默认右侧贴边) {
        ; 先在父窗口所在屏上准备隐藏窗口，再用实测的物理尺寸落位。
        WinGetPos, 父窗暂用X, 父窗暂用Y, , , ahk_id %唯一性%
        暂用Y := 默认贴边高度 ? 父窗暂用Y : 窗口初始坐标y
        Gui, Show, Hide h%画布高度% w%画布宽度% X%父窗暂用X% Y%暂用Y%,%窗口标题名称%
        if (现代窗口贴边(唯一性, Gui_winID, true))
            Gui, Show, NoActivate
        Else
            Gui, Show, NoActivate X%窗口初始坐标x% Y%窗口初始坐标y%
    } Else {
        SysGet, VirtualWidth, 78
        SysGet, VirtualHeight, 79
        if (VirtualWidth < (窗口初始坐标x + 画布宽度))
            窗口初始坐标x := VirtualWidth - 画布宽度 - 5
        if (VirtualHeight < (窗口初始坐标y + 画布高度))
            窗口初始坐标y := VirtualHeight - 画布高度
        Gui, Show, NoActivate h%画布高度% w%画布宽度% X%窗口初始坐标x% Y%窗口初始坐标y%,%窗口标题名称%
    }
    SetTimer, ExitScript, Off

    If (参数3="自动弹出"){
        自动弹出常驻窗口次数++
        IniWrite, %自动弹出常驻窗口次数%, %软件安装路径%\个人配置.ini,基础配置,自动弹出常驻窗口次数
    }

    ; 现代界面默认「完全不透明」。注意：只要调用 WinSet Transparent，窗口就变成 WS_EX_LAYERED，
    ; 而 Windows 会在分层窗口上禁用 ClearType，自绘文字会明显发虚。
    ; 所以 255 时用 Transparent Off（彻底不启用分层），只有用户显式配 200-254 才走半透明。
    现代UI透明度 := Var_Read("现代UI透明度","255","基础配置",软件安装路径 "\个人配置.ini","是")
    现代透明度 := 255
    if 现代UI透明度 is number
        if (现代UI透明度 >= 200 and 现代UI透明度 <= 254)
            现代透明度 := Round(现代UI透明度)
    if (现代透明度 >= 255)
        WinSet, Transparent, Off, %窗口标题名称% ahk_class AutoHotkeyGUI
    Else
        WinSet, Transparent,%现代透明度%,%窗口标题名称% ahk_class AutoHotkeyGUI
    Sleep, 20

    MUI_应用圆角()
    MUI_添加阴影(Gui_winID)

    文本框内容写入 := Trim(文本框内容写入,"|")
    ; 实时Text = 「当前这个标签页应当显示的完整列表」，是搜索框清空后的回退目标。
    ; 必须在这里初始化：否则启动后还没点过任何标签时它是空的，
    ; 一旦按键触发搜索框清空分支，列表就会被刷成空白。
    实时Text := 文本框内容写入
    更新ListView内容(文本框内容写入)
    OnMessage(0x0101, "searchbox")
Return

构建现代标签栏:
    if (自定义_当前打开 != "0")
        MUI_添加标签((自定义_当前打开_文本 = "当前" ? T("follow.current") : 自定义_当前打开_文本), "当前打开")
    if (自定义_常用路径 != "0"){
        MUI_添加标签((自定义_常用路径_文本 = "常用" ? T("follow.favorites") : 自定义_常用路径_文本), "常用路径")
        Loop, 5
        {
            if (常用路径开关%A_Index%="1" and 常用路径%A_Index%!="" and 常用路径名称%A_Index%!="")
                MUI_添加标签(常用路径名称%A_Index%, "常用路径" A_Index)
        }
    }
    if (自定义_历史打开 != "0")
        MUI_添加标签((自定义_历史打开_文本 = "历史" ? T("follow.history") : 自定义_历史打开_文本), "历史打开")
    if (自定义_全部路径 != "0")
        MUI_添加标签((自定义_全部路径_文本 = "全部" ? T("follow.all") : 自定义_全部路径_文本), "全部目录路径")
    if (DO的收藏夹="开启") and (获取到的do收藏夹路径 !="") and (自定义_do收藏夹 != "0")
        MUI_添加标签((自定义_do收藏夹_文本 = "dopus" ? T("follow.dopus") : 自定义_do收藏夹_文本), "do收藏夹")
    if (自定义_粘贴 != "0")
        MUI_添加标签((自定义_粘贴_文本 = "粘贴" ? T("follow.paste") : 自定义_粘贴_文本), "直接复制粘贴")
    if (自定义_更多 != "0")
        MUI_添加标签((自定义_更多_文本 = "更多" ? T("follow.more") : 自定义_更多_文本), "更多功能设置")
Return
;[跟随当前窗口]-------------------------------------
跟随当前窗口:
    global menu:= "searchbox"
    global MinMax变量:="最小化"
    global 是否是第一次激活切换:="是"
    global 是否是第一次非激活切换:="是"
    global 是否是第一次最大化切换:="是"
    global 是否是第一次最小化切换:="是"
    global 是否是第一次中化切换:="是"
    global 是否是第一次置顶:="是"
    global 上次父窗口激活状态 := 0
    global Gs_tcWinID := 参数2  ; 获取当前活动窗口的ID
    上次父窗口激活状态 := WinActive("ahk_id " Gs_tcWinID) ? 1 : 0
    WinGet, 父进程名, ProcessName, ahk_id %Gs_tcWinID%
    global 是否Adobe父窗口 := RegExMatch(父进程名, "i)^(Photoshop|Acrobat|AcroRd32|Illustrator|InDesign|AfterFX|Premiere|Bridge|Audition|Lightroom)\.exe$")
    WinGetPos, newX2, newY2, , , ahk_id %Gs_tcWinID%
    if (Gs_tcWinID=Gui_winID ) or (WinActive("ahk_class Progman")){
        MsgBox, % T("message.follow_failed")
        Return
    }
    if (是否Adobe父窗口) {
        DllCall(A_PtrSize = 8 ? "user32\SetWindowLongPtr" : "user32\SetWindowLong", "Ptr", Gui_winID, "Int", -8, "Ptr", Gs_tcWinID, "Ptr")
        Gosub, 应用窗口层级
    }

    SetTimer, FollowParentWindow, 1  ; 每1毫秒检测一次
Return

;[允许gui窗口调整大小]----------------------------------
GuiSize:
    if (A_EventInfo != 1)
        MUI_尺寸适配客户区()
Return
;[gui窗口关闭事件]----------------------------------
GuiClose:
    MUI_销毁()
    ; 主程序重载中（设置保存 / 切换界面风格）时不要清掉恢复记录，也不要记成
    ; 「用户主动关闭」，否则重启后这个窗口就不会再自动跟随打开了
    if !常驻恢复_重载中() {
        FileAppend,%唯一性%`n,%A_Temp%\常驻窗口关闭记录.txt
        常驻恢复_清除(参数2)
    }
    SetTimer, FollowParentWindow, Off  ; 停止跟随父窗口
    Gui, Destroy
ExitApp
Return
;[gui右键点击事件]----------------------------------
GuiContextMenu:
    if (MUI.数量 < 1)
        return
    if (MUI.右键行 > 0)
        MUI_选择行(MUI.右键行)
    global 文本框选择值1:= 获取选中项的值2()
    Menu, searchbox2, Add, % T("menu.open"), 打开
    Menu, searchbox2, Add, % T("menu.open_containing"), 打开所在路径

    Menu, searchbox2, Add, % T("menu.copy"), 复制到剪切板
    Menu, searchbox2, Add, % T("menu.paste"),直接复制粘贴

    自动跳转到默认路径:=Var_Read("自动跳转到默认路径","关闭","基础配置",软件安装路径 "\个人配置.ini","是")
    历史路径设为默认路径:=Var_Read("历史路径设为默认路径","关闭","基础配置",软件安装路径 "\个人配置.ini","是")

    Menu, searchbox2, Add, % T("menu.make_default"), 选中项设为默认路径
    if (自动跳转到默认路径="关闭") or (自动跳转到默认路径="开启" and 历史路径设为默认路径="开启")
        Menu, searchbox2, Disable, % T("menu.make_default")
    Else
        Menu, searchbox2, Enable, % T("menu.make_default")

    Menu, searchbox2, Add, % T("menu.add_favorite"), 添加到常用
    Menu, searchbox2, Add, % T("menu.remove_favorite"), 从常用中移除
    Menu, searchbox2, Show
return
;[窗口各个按钮功能直达]-------------------------------------
当前打开:
    当前视图标签 := A_ThisLabel
    gosub,将所有内容路径加入到数组
    实时Text:= 换行符转换为竖杠(RemoveDuplicateLines(移除空白行(Trim(资管所有路径 "`n" do所有路径 "`n" tc所有路径 "`n" xy所有路径 "`n" qdir所有路径 "`n" dc所有路径 "`n" arke所有路径,"`n"))))
    更新ListView内容(实时Text)
Return

常用路径:
    当前视图标签 := A_ThisLabel
    gosub,将所有内容路径加入到数组
    实时Text:= 换行符转换为竖杠(移除空白行(自定义常用路径))
    更新ListView内容(实时Text)
Return
常用路径1:
    当前视图标签 := A_ThisLabel
    gosub, 重新读取分组常用路径
    实时Text:= 换行符转换为竖杠(移除空白行(常用分组路径[1]))
    更新ListView内容(实时Text)
Return
常用路径2:
    当前视图标签 := A_ThisLabel
    gosub, 重新读取分组常用路径
    实时Text:= 换行符转换为竖杠(移除空白行(常用分组路径[2]))
    更新ListView内容(实时Text)
Return
常用路径3:
    当前视图标签 := A_ThisLabel
    gosub, 重新读取分组常用路径
    实时Text:= 换行符转换为竖杠(移除空白行(常用分组路径[3]))
    更新ListView内容(实时Text)
Return
常用路径4:
    当前视图标签 := A_ThisLabel
    gosub, 重新读取分组常用路径
    实时Text:= 换行符转换为竖杠(移除空白行(常用分组路径[4]))
    更新ListView内容(实时Text)
Return
常用路径5:
    当前视图标签 := A_ThisLabel
    gosub, 重新读取分组常用路径
    实时Text:= 换行符转换为竖杠(移除空白行(常用分组路径[5]))
    更新ListView内容(实时Text)
Return

历史打开:
    当前视图标签 := A_ThisLabel
    gosub,将所有内容路径加入到数组
    实时Text:= 换行符转换为竖杠(移除空白行(历史所有路径))
    更新ListView内容(实时Text)
Return
全部目录路径:
    当前视图标签 := A_ThisLabel
    gosub,将所有内容路径加入到数组
    gosub,将所有内容路径加入到数组2
    实时Text:= 换行符转换为竖杠(Trim(移除空白行(合并所有路径),"`n"))
    更新ListView内容(实时Text)
Return
do收藏夹:
    当前视图标签 := A_ThisLabel
    gosub,将所有内容路径加入到数组
    实时Text:= 换行符转换为竖杠(移除空白行(获取到的do收藏夹路径))
    更新ListView内容(实时Text)
Return
直接复制粘贴:
    WinActivate,ahk_id %唯一性%
    文本框选择值1:=获取选中项的值2()
    ;MsgBox, %文本框选择值1%
    Clipboard:=文本框选择值1
    SendInput, ^v
    ;ControlSend, , ^v, ahk_id %唯一性%
    ttip(T("message.pasted", "path", 文本框选择值1),3000)
    写入文本到(文本框选择值1,软件安装路径 "\ICO\历史跳转.ini",历史跳转保留数)
Return
更多设置:
Return

文本框选择后执行的操作:
    ; 现代界面的单击/双击由 XY_现代UI.ahk 的鼠标消息命中测试处理，此标签仅作兼容占位
Return
复制到剪切板:
    ;文本框选择值1:=获取选中项的值(A_EventInfo)

    Clipboard:=文本框选择值1
    ttip(T("message.copied", "path", 文本框选择值1),3000)
Return

打开:
    ;文本框选择值1:=获取选中项的值(A_EventInfo)
    runtry(文本框选择值1, 不存在时新建)
Return

打开所在路径:
    if not FileExist(文本框选择值1){
        ttip(T("message.path_missing", "path", 文本框选择值1),3000)
    }Else{
        if not InStr(FileExist(文本框选择值1), "D")
            SplitPath, 文本框选择值1, , 文本框选择值1
    }
    runtry(文本框选择值1, 不存在时新建)
Return
添加到常用:
    if (Trim(文本框选择值1) = "")
        Return

    原始段 := Trim(Var_Read("","","常用路径",软件安装路径 "\个人配置.ini","是"), "`n`r")
    ; 先把已有行换算成显示值用于查重，避免同一路径被写成两种写法重复添加
    已有显示值 := ""
    Loop, Parse, 原始段, `n, `r
        已有显示值 .= 常用行转显示路径(A_LoopField, 参数2, 替换双斜杠单反斜杠双引号, false) . "`n"

    新段 := 原始段
    添加数 := 0
    Loop, Parse, 文本框选择值1, `n, `r
    {
        待添加 := Trim(A_LoopField)
        if (待添加 = "") or 选中列表包含(已有显示值, 待添加)
            Continue
        新段 .= (新段 != "" ? "`n" : "") . 待添加
        已有显示值 .= 待添加 "`n"
        添加数++
    }
    if (添加数 > 0){
        IniDelete, %软件安装路径%\个人配置.ini,常用路径
        IniWrite, %新段%, %软件安装路径%\个人配置.ini,常用路径
        gosub, 刷新当前列表
        广播常用变更()
        ttip(T("message.favorites_added", "count", 添加数), 2000)
    }Else{
        ttip(T("message.already_favorite"), 2000)
    }
Return

从常用中移除:
    if (Trim(文本框选择值1) = "")
        Return

    ini路径 := 软件安装路径 "\个人配置.ini"
    ; 当前是某个分类视图时只删该段；其它视图（当前打开/历史/全部/搜索结果）
    ; 无法确定来源，就把主段和所有分类段里命中该路径的行一起删掉。
    段列表 := []
    if (当前视图标签 = "常用路径"){
        段列表.Push("常用路径")
    }Else if (SubStr(当前视图标签, 1, 4) = "常用路径" and StrLen(当前视图标签) = 5){
        段列表.Push(当前视图标签)
    }Else{
        段列表.Push("常用路径")
        Loop, 5
            段列表.Push("常用路径" A_Index)
    }

    删除数 := 0
    for 序号, 段名 in 段列表
        删除数 += 从常用段删除匹配(段名, ini路径, 文本框选择值1, 参数2, 替换双斜杠单反斜杠双引号)

    if (删除数 > 0){
        gosub, 刷新当前列表
        广播常用变更()
        ttip(T("message.favorites_removed", "count", 删除数), 2000)
    }Else{
        ttip(T("message.favorite_missing"), 2500)
    }
Return

更多功能设置:
    自动跳转到默认路径:=Var_Read("自动跳转到默认路径","关闭","基础配置",软件安装路径 "\个人配置.ini","是")
    历史路径设为默认路径:=Var_Read("历史路径设为默认路径","关闭","基础配置",软件安装路径 "\个人配置.ini","是")
    默认路径:=ReplaceVars(Var_Read("默认路径","","基础配置",软件安装路径 "\个人配置.ini","是"))
    自动跳转到文件管理器路径:=Var_Read("自动跳转到文件管理器路径","关闭","基础配置",软件安装路径 "\个人配置.ini","是")

    ;if (自动跳转到文件管理器路径="关闭")
    ;Menu, searchbox, Add, 开启 自动跳转到文件管理器路径, 开启自动跳转到文件管理器路径
    ;if (自动跳转到文件管理器路径="开启"){
    ;Menu, searchbox, Add, 自动跳转到文件管理器路径, 关闭自动跳转到文件管理器路径
    ;Menu, searchbox, Icon, 自动跳转到文件管理器路径, shell32.dll, 145
    ;}

    if (自动跳转到默认路径="关闭"){
        Menu, searchbox, Add, % T("menu.enable_auto_default"), 开启自动跳默认路径
        if (自动跳转到文件管理器路径="开启")
            Menu, searchbox, Disable, % T("menu.enable_auto_default")
    }
    if (自动跳转到默认路径="开启"){
        Menu, searchbox, Add, % T("menu.auto_default"), 关闭自动跳默认路径
        Menu, searchbox, Icon, % T("menu.auto_default"), shell32.dll, 145
        if (自动跳转到文件管理器路径="开启")
            Menu, searchbox, Disable, % T("menu.auto_default")
    }

    if (历史路径设为默认路径="关闭"){
        Menu, searchbox, Add, % T("menu.enable_recent_default"), 开启历史路径设为默认
        if (自动跳转到默认路径="关闭") or (自动跳转到文件管理器路径="开启")
            Menu, searchbox, Disable, % T("menu.enable_recent_default")
    }
    if (历史路径设为默认路径="开启"){
        Menu, searchbox, Add, % T("menu.recent_default"), 关闭历史路径设为默认
        Menu, searchbox, Icon, % T("menu.recent_default"), shell32.dll, 145
        if (自动跳转到默认路径="关闭") or (自动跳转到文件管理器路径="开启")
            Menu, searchbox, Disable, % T("menu.recent_default")
    }

    Menu, searchbox, Add, % T("menu.set_default"), 设置默认路径
    Menu, searchbox, Add, % T("menu.view_default"), 查看默认路径
    if (自动跳转到默认路径="关闭") or (自动跳转到默认路径="开启" and 历史路径设为默认路径="开启") or (自动跳转到文件管理器路径="开启"){
        Menu, searchbox, Disable, % T("menu.set_default")
        Menu, searchbox, Disable, % T("menu.view_default")
    }
    /*
        Menu, searchbox, Add, % T("menu.view_default"), 查看默认路径
        if (自动跳转到默认路径="关闭")
            Menu, searchbox, Disable, % T("menu.view_default")
    */
    Menu, searchbox, Add

    if (自动弹出常驻窗口="开启"){
        gosub,获取窗口信息
        ; -----------------------------------------------------
        ; 动态显示“允许”或“移除”菜单
        ; -----------------------------------------------------
        gosub,获取自动弹出窗口信息
        if (!EntryExists_AutoPopup){
            Menu, searchbox, Add, % T("menu.add_auto_popup"), 允许当前窗口自动弹出
        } Else {
            Menu, searchbox, Add, % T("menu.remove_auto_popup"), 从自动弹出列表中移除
            ; 如果你希望移除菜单带个图标，可以保留下面这行（132 对应一个红叉图标）
            Menu, searchbox, Icon, % T("menu.remove_auto_popup"), shell32.dll, 132
        }
        ; -----------------------------------------------------
        Menu, searchbox, Add
        if (!EntryExists)
            Menu, searchbox, Add, % T("menu.disable_auto_popup"), 禁止当前窗口自动弹出
        Else{
            Menu, searchbox, Add, % T("menu.disable_auto_popup"), 禁止当前窗口自动弹出
            Menu, searchbox, Icon, % T("menu.disable_auto_popup"), shell32.dll, 145
        }

    }
    Menu, searchbox, Add, % T("menu.disable_app"), 在该程序中禁用xiaoyao

    Menu, searchbox, Add
    Menu, searchbox, Add, % T("menu.export_log"), 导出日志
    Menu, searchbox, Add, % T("menu.settings"), 设置可视化
    Menu, searchbox, Add, % T("menu.restart"), Menu_Reload
    Menu, searchbox, Add, % T("menu.close_window"), GuiClose
    Menu, searchbox, Add, % T("menu.exit"), Menu_Exit
    Menu, searchbox, Show
    Menu, searchbox, DeleteAll
Return

设置可视化:
    run,"%A_AhkPath%" "%A_ScriptDir%\用户设置GUI.ahk"
Return
Menu_Reload:
    Critical
    FileDelete, %A_Temp%\常驻窗口关闭记录.txt
    FileDelete, %A_Temp%\跳转默认打开记录.txt
    SplitPath, A_ScriptDir,, 软件配置路径
    run,"%软件配置路径%\XiaoYao_快速跳转.exe" "%软件配置路径%\主程序.ahk"
ExitApp
return

Menu_Exit:
    FileDelete, %A_Temp%\常驻窗口关闭记录.txt
    FileDelete, %A_Temp%\跳转默认打开记录.txt
    run,%comSpec% /c taskkill /f /im XiaoYao_快速跳转.exe,,Hide
ExitApp
return

;[菜单项打开事件]-------------------------------------
打开跳转事件:
    ;Gui, Show,NoActivate
    文本框选择值1:=获取选中项的值2()
    if (文本框选择值1="")
        Return

    if (参数3="全局版"){ ;如果是全局版
        ;MsgBox, %全局性菜单项功能%
        if (全局性菜单项功能="直接打开"){
            runtry(文本框选择值1, 不存在时新建)
        }Else{
            Clipboard:=文本框选择值1
            ttip(T("message.copied", "path", 文本框选择值1),3000)
        }
        Return
    }
    跳转目标路径:=文本框选择值1
    另存为窗口id值:= 参数2 ;获取当前活动窗口的ID
    gosub 读取配置跳转方式

    if FileExist(跳转目标路径){
        写入文本到(跳转目标路径,软件安装路径 "\ICO\历史跳转.ini",历史跳转保留数)
    }
Return

读取配置跳转方式:

    if not FileExist(跳转目标路径){
        if (不存在时新建="开启"){
            FileCreateDir, %跳转目标路径%
            Sleep, 50
        }
        if not FileExist(跳转目标路径)
            ttip(T("message.path_missing", "path", 跳转目标路径),3000)
        ;MsgBox, 1
        ;Return
    }Else{
        if not InStr(FileExist(跳转目标路径), "D")
            SplitPath, 跳转目标路径, , 跳转目标路径
    }
    ;MsgBox, 跳转目标路径: %跳转目标路径%`n另存为窗口id值: %另存为窗口id值%`n跳转方式: %跳转方式%

    WinGet CtlList, ControlList, ahk_id %另存为窗口id值%
    ControlGet, hctl222, Hwnd,, SysTreeView321, ahk_id %另存为窗口id值%
    ControlGet, hctl333, Hwnd,, Edit1, ahk_id %另存为窗口id值%

    $DialogType := SmellsLikeAFileDialog(另存为窗口id值)
    if ($DialogType = "WPS") {
        跳转成功 := FeedDialogWPS(另存为窗口id值, 跳转目标路径)
        if (跳转成功 && 自动按修改时间排序 = "开启")
            按修改时间排序窗口(另存为窗口id值, 修改时间排序方向)
        WinActivate,ahk_id %Gui_winID%
        Return
    }

    if (跳转方式="2"){
        If (InStr(CtlList, "SHBrowseForFolder ShellNameSpace Control")){    ;如果是旧式对话框
            run,"%A_AhkPath%" "%A_ScriptDir%\外部调用跳转.ahk" %另存为窗口id值% "%跳转目标路径%"
        }Else if not(hctl333) {  ;如果没有Edit1控件
            run,"%A_AhkPath%" "%A_ScriptDir%\外部调用跳转.ahk" %另存为窗口id值% "%跳转目标路径%"
        }else{
            $DialogType := SmellsLikeAFileDialog(另存为窗口id值)
            FeedDialog%$DialogType%(另存为窗口id值, 跳转目标路径)
        }

    }else if (跳转方式="3")
        run,"%A_AhkPath%" "%A_ScriptDir%\外部调用跳转.ahk" %另存为窗口id值% "%跳转目标路径%" 是
    else if (跳转方式="4"){

        $DialogType := SmellsLikeAFileDialog(另存为窗口id值)
        If $DialogType      ;如果是新式对话框
            run,"%A_AhkPath%" "%A_ScriptDir%\外部调用跳转.ahk" %另存为窗口id值% "%跳转目标路径%" 是
        else
            run,"%A_AhkPath%" "%A_ScriptDir%\外部调用跳转.ahk" %另存为窗口id值% "%跳转目标路径%"

    }else if (跳转方式="5")
        跳转方式2(另存为窗口id值, 跳转目标路径)
    ;else if (跳转方式="6")
    ;跳转方式3(另存为窗口id值, 跳转目标路径)
    Else{   ;智能跳转方式
        ;if (InStr(CtlList, "DirectUIHWND2") ){
        $DialogType := SmellsLikeAFileDialog(另存为窗口id值)
        If ($DialogType="SYSLISTVIEW" or $DialogType="GENERAL"){    ;如果是新式对话框
            FeedDialog%$DialogType%(另存为窗口id值, 跳转目标路径)
        }Else
            run,"%A_AhkPath%" "%A_ScriptDir%\外部调用跳转.ahk" %另存为窗口id值% "%跳转目标路径%"

    }
    if (自动按修改时间排序 = "开启")
        按修改时间排序窗口(另存为窗口id值, 修改时间排序方向)
    WinActivate,ahk_id %Gui_winID%
Return

父窗口关闭运行事件:
    if !WinExist("ahk_id " 参数2)  ; 如果父窗口已关闭
    {
        Gui,  Destroy
        SetTimer, FollowParentWindow, Off
        SetTimer, 父窗口关闭运行事件, Off
        常驻恢复_清除(参数2)   ; 目标窗口没了，恢复记录一并作废
        ExitApp
        return
    }
Return
;[搜索框内容定位和右键菜单]-------------------------------------
/*
#If MouseIsOver(%窗口标题名称% " ahk_class AutoHotkeyGUI") ;当前鼠标所指的窗口
 ~LButton::
     MouseGetPos, , ,,OutputVarControl
     if (OutputVarControl="Edit1"){
         ;WinGet, activeWindow22, ID, A
         WinActivate,ahk_id %Gui_winID%
     }
 return

     RButton::
         Critical
         KeyWait, RButton
         KeyWait, RButton, D T0.1
         if (ErrorLevel=1){
             MouseGetPos, , ,,OutputVarControl2
             if (OutputVarControl2="ListBox1"){

                 Menu, searchbox2, Add, % T("menu.copy"), 复制到剪切板
                 Menu, searchbox2, Add, % T("menu.paste"),直接复制粘贴
                 Menu, searchbox2, Add, % T("menu.open_path"), 打开路径

                 自动跳转到默认路径:=Var_Read("自动跳转到默认路径","关闭","基础配置",软件安装路径 "\个人配置.ini","是")
                 历史路径设为默认路径:=Var_Read("历史路径设为默认路径","关闭","基础配置",软件安装路径 "\个人配置.ini","是")

                 Menu, searchbox2, Add, % T("menu.make_default"), 选中项设为默认路径
                 if (自动跳转到默认路径="关闭") or (自动跳转到默认路径="开启" and 历史路径设为默认路径="开启")
                     Menu, searchbox2, Disable, % T("menu.make_default")
                 Else
                     Menu, searchbox2, Enable, % T("menu.make_default")

                 Menu, searchbox2, Add, % T("menu.add_favorite"), 添加到常用
                 Menu, searchbox2, Add, % T("menu.remove_favorite"), 从常用中移除
                 Menu, searchbox2, Show
                 ;

             }
         }
         Critical, Off
     return

#If
return
 */
#If WinActive("ahk_id " Gui_winID) ; 搜索框与列表的键盘操作
    Up::
        if (MUI.数量 > 0)
            MUI_选择行(MUI.选中行 <= 1 ? MUI.数量 : MUI.选中行 - 1)
    Return

    Down::
        if (MUI.数量 > 0)
            MUI_选择行(MUI.选中行 >= MUI.数量 ? 1 : MUI.选中行 + 1)
    Return

    Enter::
        ToolTip
        Gosub, 打开跳转事件
    Return

    PgUp::
        MUI_滚动(-MUI.可见行数)
    Return

    PgDn::
        MUI_滚动(MUI.可见行数)
    Return

    Esc::
        Gosub, GuiClose
    Return

#If

#If MUI_鼠标在窗口内()
    WheelUp::
        if MUI_鼠标在标签区()
            MUI_标签滚动(-40)
        Else
            MUI_滚动(-3)
    Return

    WheelDown::
        if MUI_鼠标在标签区()
            MUI_标签滚动(40)
        Else
            MUI_滚动(3)
    Return
#If
;[跟随父窗口移动]═════════════════════════════════════════════════
;需要传递的全局变量
;global menu:= "窗口menu名"
;global MinMax变量:="最小化"
;global 是否是第一次激活切换:="是"
;global 是否是第一次非激活切换:="是"
;global 是否是第一次最大化切换:="是"
;global 是否是第一次最小化切换:="是"
;global 是否是第一次中化切换:="是"
;global 是否是第一次置顶:="是"
;global Gs_tcWinID := Gs_tcWinID2  ; 父窗口ID
;global newX2:="",newY2:=""

FollowParentWindow:
    menu名:= menu
    if !WinExist("ahk_id " Gs_tcWinID)  ; 如果父窗口已关闭 [cite: 64]
    {
        Gui,  Destroy
        SetTimer, FollowParentWindow, Off
        ExitApp
        return
    }

    ; 父窗口重新获得焦点时刷新一次当前列表（外部程序新开目录等场景）
    WinGet, 当前前台窗口ID, ID, A
    父窗口在前台 := (当前前台窗口ID <> "" and (当前前台窗口ID + 0) = (Gs_tcWinID + 0)) ? 1 : 0
    if (父窗口在前台 != 上次父窗口激活状态){
        上次父窗口激活状态 := 父窗口在前台
        if (父窗口在前台)
            Gosub, 焦点刷新文件管理器路径
    }

    ;=============== 窗口层级（Z 序）统一维护 ===============
    ; 目标：让本窗口始终「紧贴父窗口的上方一层」——谁挡住父窗口，就同样挡住本窗口。
    ; 旧写法有两个致命问题：
    ;   1) 用「是否是第一次激活切换 / 是否是第一次非激活切换」这类一次性开关决定置顶，
    ;      开关一辈子只翻转一次，取消置顶的分支之后再也走不到，窗口就永久留在最上层；
    ;   2) 取消置顶时把窗口插到「当前前台窗口」之后，等于把它抬到除前台窗口以外所有窗口
    ;      之上 —— 打开设置窗口、点任意其它窗口，它都会以「又跑到最上层」的样子出现。
    ; 现在改为按父窗口的真实 Z 序邻居定位，并每帧自检，一旦没贴合立刻重排。
    ; Adobe 文件对话框由应用维护窗口层级，保留位置跟随并停用逐帧层级重排。
    if (!是否Adobe父窗口) {
        WinGet, Active_HWnd, ID, A
        本窗口在前台 := (Active_HWnd <> "" and (Active_HWnd + 0) = (Gui_winID + 0))
        if (窗口是否置顶(Gs_tcWinID) != 窗口是否置顶(Gui_winID))
            Gosub, 应用窗口层级
        Else if (!本窗口在前台 and (父窗口上方窗口ID() + 0) != (Gui_winID + 0))
            Gosub, 应用窗口层级
    }
    ;======================================================
    ;.....................................................................
    WinGet, active_MinMax, MinMax, ahk_id %Gs_tcWinID%

    ;判断最大化到最小化的切换..........................................

    if (active_MinMax="-1"){
        if (是否是第一次最小化切换="是"){
            是否是第一次最大化切换:="是"
            是否是第一次最小化切换:="否"
            是否是第一次中化切换:="是"
            ;WinGetPos, guiX3, guiY3, guiW3, guiH3, ahk_id %Gui_winID%
            Gui,hide
            ;print("最小化" guiX3 "`n" guiY3)
        }
        Return
    }Else if (active_MinMax="1"){
        if (是否是第一次最大化切换="是"){
            是否是第一次最大化切换:="否"
            是否是第一次最小化切换:="是"
            是否是第一次中化切换:="是"
            ;MsgBox, 2
            Gui,Show,NoActivate
            ;WinMove, ahk_id %Gui_winID%,, %guiX3%, %guiY3%
            ; Z 序由「应用窗口层级」每帧自检，Show 之后下一帧会自动排回父窗口上方
            ;WinActivate, ahk_id %Gs_tcWinID%
            ;print("最大化" guiX3 "`n" guiY3)
        } ;Else
        if (!默认右侧贴边)
            Return
    }Else{
        if (是否是第一次中化切换="是"){
            是否是第一次最大化切换:="是"
            是否是第一次最小化切换:="是"
            是否是第一次中化切换:="否"
            ;MsgBox, 2
            Gui,Show,NoActivate
            ;WinMove, ahk_id %Gui_winID%,, %guiX3%, %guiY3%
            ;WinActivate, ahk_id %Gs_tcWinID%
            ;print("中化" guiX3 "`n" guiY3)
        }
    }

    if (默认右侧贴边) {
        if (MUI.拖动模式 != "拖动" and MUI.拖动模式 != "缩放")
            现代窗口贴边(Gs_tcWinID, Gui_winID)
        Return
    }

    ; 自定义位置继续按父窗口左上角的位移量跟随。
    WinGetPos, newX, newY, , , ahk_id %Gs_tcWinID%
    if (newX = newX2 && newY = newY2)
        Return

    gX := newX2 - newX
    gY := newY2 - newY
    ;MsgBox, %newX%`n%newX2%`n%newY%`n%newY2%
    WinGetPos, guiX, guiY, guiW, guiH, ahk_id %Gui_winID%
    guiX2:= guiX - gX
    guiY2:= guiY - gY
    WinMove, ahk_id %Gui_winID%,, %guiX2%, %guiY2%
    ;MsgBox, %newX%`n%newX2%`n%newY%`n%newY2%`n

    global newX2:=newX
    global newY2:=newY
return

; DWM 可见边界是物理像素。临时统一取矩形、工作区和移动窗口的坐标，
; 不改变 GUI 本身的 DPI 感知，也不影响其他 AHK 定时器和鼠标消息。
现代窗口贴边(父窗, 浮窗, 首次 := false) {
    原Critical := A_IsCritical
    Critical, On
    原DPI := DllCall("user32\SetThreadDpiAwarenessContext", "Ptr", -4, "Ptr")
    if (!原DPI)
        原DPI := DllCall("user32\SetThreadDpiAwarenessContext", "Ptr", -3, "Ptr")
    try {
        return 现代窗口应用贴边(父窗, 浮窗, 首次, 原DPI != 0 && 原DPI != "")
    } finally {
        if (原DPI)
            DllCall("user32\SetThreadDpiAwarenessContext", "Ptr", 原DPI, "Ptr")
        Critical, %原Critical%
    }
}

现代窗口应用贴边(父窗, 浮窗, 首次, 物理坐标) {
    global 默认贴边高度
    static 上次基准X, 上次基准Y, 上次显示器, 上次浮窗宽, 上次浮窗高
    static 上次浮窗X, 上次浮窗Y, 手动偏移X, 手动偏移Y
    VarSetCapacity(父窗矩形, 16, 0)
    VarSetCapacity(浮窗矩形, 16, 0)
    ; 旧系统没有线程 DPI 上下文时，使用同一坐标空间的 Win32 外框。
    取得可见边界 := 物理坐标 && (DllCall("dwmapi\DwmGetWindowAttribute", "Ptr", 父窗, "UInt", 9
        , "Ptr", &父窗矩形, "UInt", 16, "Int") = 0)
    if (!取得可见边界 || NumGet(父窗矩形, 8, "Int") <= NumGet(父窗矩形, 0, "Int"))
        if (!DllCall("user32\GetWindowRect", "Ptr", 父窗, "Ptr", &父窗矩形))
            return false
    if (!DllCall("user32\GetWindowRect", "Ptr", 浮窗, "Ptr", &浮窗矩形))
        return false

    父窗左 := NumGet(父窗矩形, 0, "Int")
    父窗上 := NumGet(父窗矩形, 4, "Int")
    父窗右 := NumGet(父窗矩形, 8, "Int")
    浮窗X := NumGet(浮窗矩形, 0, "Int")
    浮窗Y := NumGet(浮窗矩形, 4, "Int")
    浮窗宽 := NumGet(浮窗矩形, 8, "Int") - 浮窗X
    浮窗高 := NumGet(浮窗矩形, 12, "Int") - 浮窗Y

    显示器 := DllCall("user32\MonitorFromWindow", "Ptr", 父窗, "UInt", 2, "Ptr")
    VarSetCapacity(显示器信息, 40, 0)
    NumPut(40, 显示器信息, 0, "UInt")
    if (!DllCall("user32\GetMonitorInfoW", "Ptr", 显示器, "Ptr", &显示器信息))
        return false
    工作区左 := NumGet(显示器信息, 20, "Int")
    工作区上 := NumGet(显示器信息, 24, "Int")
    工作区右 := NumGet(显示器信息, 28, "Int")
    工作区下 := NumGet(显示器信息, 32, "Int")
    最大X := Max(工作区左, 工作区右 - 浮窗宽)
    最大Y := Max(工作区上, 工作区下 - 浮窗高)

    基准X := 父窗右
    if (基准X > 最大X && 父窗左 - 浮窗宽 >= 工作区左)
        基准X := 父窗左 - 浮窗宽
    基准X := Max(工作区左, Min(基准X, 最大X))
    基准Y := Max(工作区上, Min(父窗上 + (默认贴边高度 ? 20 : 0), 最大Y))

    if (首次 || 上次基准X = "") {
        手动偏移X := 0
        手动偏移Y := 默认贴边高度 ? 0 : 浮窗Y - 基准Y
    } Else {
        ; 实际位置的变化来自用户拖动。保留相对偏移，停在屏边时不累积钳制误差。
        手动偏移X += 浮窗X - 上次浮窗X
        手动偏移Y += 浮窗Y - 上次浮窗Y
        上次浮窗X := 浮窗X
        上次浮窗Y := 浮窗Y
        if (基准X = 上次基准X && 基准Y = 上次基准Y && 显示器 = 上次显示器
            && 浮窗宽 = 上次浮窗宽 && 浮窗高 = 上次浮窗高)
            return true
    }

    目标X := Max(工作区左, Min(基准X + 手动偏移X, 最大X))
    目标Y := Max(工作区上, Min(基准Y + 手动偏移Y, 最大Y))
    if (目标X != 浮窗X || 目标Y != 浮窗Y) {
        ; 不改变尺寸和 Z 序，也不激活浮窗。
        if (!DllCall("user32\SetWindowPos", "Ptr", 浮窗, "Ptr", 0, "Int", 目标X, "Int", 目标Y
            , "Int", 0, "Int", 0, "UInt", 0x215))
            return false
        if (DllCall("user32\GetWindowRect", "Ptr", 浮窗, "Ptr", &浮窗矩形)) {
            目标X := NumGet(浮窗矩形, 0, "Int")
            目标Y := NumGet(浮窗矩形, 4, "Int")
        }
    }
    上次基准X := 基准X
    上次基准Y := 基准Y
    上次显示器 := 显示器
    上次浮窗宽 := 浮窗宽
    上次浮窗高 := 浮窗高
    上次浮窗X := 目标X
    上次浮窗Y := 目标Y
    return true
}

;[按父窗口位置维护窗口层级]─────────────────────────────────────
; 不再用「置顶 / 取消置顶」的开关思路，而是让本窗口在 Z 序里紧贴父窗口上方：
;   · 父窗口自己置顶 → 本窗口也置顶，再插到父窗口上方；
;   · 父窗口不置顶   → 本窗口也非置顶，同样插到父窗口上方，
;     于是任何盖住父窗口的窗口都会顺手把本窗口一起盖住，不会再浮在所有窗口最上层。
; 0x13 = SWP_NOSIZE|SWP_NOMOVE|SWP_NOACTIVATE：只调 Z 序，不动位置尺寸、不抢焦点。
应用窗口层级:
    父窗口已置顶 := 窗口是否置顶(Gs_tcWinID)
    本窗口已置顶 := 窗口是否置顶(Gui_winID)
    if (父窗口已置顶 and !本窗口已置顶)
        DllCall("user32\SetWindowPos", "Ptr", Gui_winID, "Ptr", -1, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x13)  ; HWND_TOPMOST
    Else if (!父窗口已置顶 and 本窗口已置顶)
        DllCall("user32\SetWindowPos", "Ptr", Gui_winID, "Ptr", -2, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x13)  ; HWND_NOTOPMOST

    锚点 := 父窗口上方窗口ID()
    if ((锚点 + 0) = (Gui_winID + 0))
        Return
    ; 锚点必须与本窗口同层（同为置顶或同为非置顶），否则插到它后面会把本窗口一起染成置顶
    if (锚点 and (窗口是否置顶(锚点) != 父窗口已置顶))
        锚点 := 0
    DllCall("user32\SetWindowPos", "Ptr", Gui_winID, "Ptr", 锚点, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x13)
Return

;[取窗口是否带 WS_EX_TOPMOST]─────────────────────────────────────
窗口是否置顶(hwnd) {
    if !hwnd
        Return 0
    WinGet, 扩展样式, ExStyle, ahk_id %hwnd%
    Return (扩展样式 & 0x8) ? 1 : 0
}

;[取 Z 序中紧挨在父窗口上方（更靠前）的那个窗口]───────────────────
父窗口上方窗口ID() {
    global Gs_tcWinID
    Return DllCall("user32\GetWindow", "Ptr", Gs_tcWinID, "UInt", 3, "Ptr")   ; 3 = GW_HWNDPREV
}

;[将所有内容路径加入到数组]═════════════════════════════════════════════════
将所有内容路径加入到数组:

    资管所有路径:=""
    do所有路径:=""
    tc所有路径:=""
    xy所有路径:=""
    qdir所有路径:=""
    dc所有路径:=""
    arke所有路径:=""

    global 历史所有路径:= HistoryOpenPath(软件安装路径)
    if (失效路径显示设置 ="关闭")
        历史所有路径:= FilterExistingPaths(历史所有路径)

    DetectHiddenWindows,Off
    if WinExist("ahk_exe explorer.exe ahk_class CabinetWClass")
        资管所有路径:=Explorer_Path() "`n" Explorer_Path全部()

    if WinExist("ahk_exe dopus.exe")
        do所有路径:= Trim(DirectoryOpusgetinfo(0),"`n")

    if WinExist("ahk_class TTOTAL_CMD")
        tc所有路径:= TotalCommander_path("0")

    xy所有路径:=XYplorer_Path()
    qdir所有路径:=Q_Dir_Path()
    dc所有路径:=DoubleCommander_path(给dc发送热键)
    arke所有路径:=Arke_Path()

    自定义常用路径2:=Var_Read("","","常用路径",软件安装路径 "\个人配置.ini","是")

    自定义常用路径:=ReplaceVars(自定义常用路径2)
    自定义常用路径:=程序专属路径筛选(自定义常用路径, 参数2)

    if (替换双斜杠单反斜杠双引号="开启"){
        自定义常用路径:=RegExReplace(StrReplace(自定义常用路径, """", ""), "\\\\|/", "\")
    }

    if (失效路径显示设置 ="关闭")
        自定义常用路径:= FilterExistingPaths(自定义常用路径)

    常用所有路径:= 自定义常用路径

    ;【新增】每次重建列表都重读分类段，保证外部修改配置后能立刻反映出来
    gosub, 重新读取分组常用路径
return

将所有内容路径加入到数组2:

    global 获取到的do收藏夹路径:=""
    if (DO的收藏夹="开启"){
        获取到的do收藏夹路径:=DirectoryOpusgetfa()
        if (失效路径显示设置 ="关闭")
            获取到的do收藏夹路径:= FilterExistingPaths(获取到的do收藏夹路径)
    }

    合并所有路径:= Trim(资管所有路径, "`n") "`n" Trim(do所有路径, "`n") "`n" Trim(tc所有路径, "`n") "`n" Trim(获取到的do收藏夹路径, "`n") "`n" Trim(常用所有路径, "`n") "`n" Trim(历史所有路径, "`n") "`n" Trim(xy所有路径, "`n") "`n" Trim(qdir所有路径, "`n") "`n" Trim(dc所有路径, "`n") "`n" Trim(arke所有路径, "`n")
    合并所有路径:=RemoveDuplicateLines(合并所有路径)    ;移除重复内容

    global 所有路径合集:= []
    ;MsgBox, %合并所有路径%
    Loop, Parse, 合并所有路径, `n, `r
    {
        所有路径合集.Insert(A_LoopField)
    }
return

开启自动跳默认路径:
    IniWrite, 开启, %软件安装路径%\个人配置.ini,基础配置,自动跳转到默认路径
    if (默认路径="" || 默认路径="ERROR" || !FileExist(默认路径)){
        gosub,设置默认路径
    }
return
关闭自动跳默认路径:
    IniWrite, 关闭, %软件安装路径%\个人配置.ini,基础配置,自动跳转到默认路径
return

开启自动跳转到文件管理器路径:
    IniWrite, 开启, %软件安装路径%\个人配置.ini,基础配置,自动跳转到文件管理器路径
return
关闭自动跳转到文件管理器路径:
    IniWrite, 关闭, %软件安装路径%\个人配置.ini,基础配置,自动跳转到文件管理器路径
return

开启历史路径设为默认:
    IniWrite, 开启, %软件安装路径%\个人配置.ini,基础配置,历史路径设为默认路径
return
关闭历史路径设为默认:
    IniWrite, 关闭, %软件安装路径%\个人配置.ini,基础配置,历史路径设为默认路径
return
查看默认路径:
    ttip(T("message.current_default", "path", 默认路径), 3000)
return

设置默认路径:
    run,"%A_AhkPath%" "%A_ScriptDir%\设置默认路径.ahk"
return

选中项设为默认路径:
    ;MsgBox, 1
    ;文本框选择值1:=获取选中项的值(A_EventInfo)
    默认路径222:=RegExReplace(文本框选择值1, "^\<(.*?)\>")
    IniWrite, %默认路径222%, %软件安装路径%\个人配置.ini,基础配置,默认路径

    ttip(T("message.current_default", "path", 默认路径222), 3000)
return
;========================================================================================================================================
;========================================================================================================================================
;[需要用到的函数]-------------------------------------------------

;设置Edit控件默认提示文本
EM_SETCUEBANNER(handle, string, hideonfocus := true){
    static EM_SETCUEBANNER := 0x1501
    return DllCall("user32\SendMessage", "ptr", handle, "uint", EM_SETCUEBANNER, "int", hideonfocus, "str", string, "int")
}
;搜索框搜索内容【没加防抖的版本】--------------------------------------------------------
/*
searchbox(W, L, M, H)
{
    global 搜索框ID,文本框ID,所有路径合集,文本框内容写入,返回的最多结果次数,ev排除列表,启用ev进行搜索,文件夹名显示在前
    Static LastText := ""
    If (H = 搜索框ID)
    {
        GuiControlGet, value, , % 搜索框ID

        if (启用ev进行搜索="开启"){
            value2:=everythingSearch(ev排除列表 " " value,返回的最多结果次数)   ;调用everything进行搜索
            if (文件夹名显示在前="开启")
                value2:=给行首加文件名(value2)
            value2:=StrReplace(value2, "`n", "|")
        }
        ;MsgBox, %value%
        If (value And value!=LastText)
        {
            Text := ""
            for index, ele in 所有路径合集
                if (InStr(ele,value))
                    Text .= (Text ? "|" ele : ele)
            if (启用ev进行搜索="开启")
                Text := trim(value2 "|" Text, "|")
            GuiControl, , % 文本框ID, % "|" Text
        }
        Else If (!value)
            GuiControl, , % 文本框ID, % "|" 文本框内容写入
        LastText := value
    }
}
*/

;搜索框搜索内容[加了防抖]
searchbox(W, L, M, H)
{
    global 搜索框ID,文本框ID,所有路径合集,文本框内容写入,搜索延迟
    Static LastText := ""
    Static DebounceTimer := 0  ; 防抖计时器

    If (H = 搜索框ID)
    {
        GuiControlGet, value, , % 搜索框ID
        if (搜索延迟 > 0){
            ; 取消之前的计时器
            if (DebounceTimer) {
                SetTimer, % DebounceTimer, Delete
            }

            ; 设置新的防抖计时器（300毫秒后执行）
            DebounceTimer := Func("PerformSearch").Bind(value, LastText)
            SetTimer, % DebounceTimer, -%搜索延迟%
        }Else{
            PerformSearch(value, LastText)
        }
    }
}

PerformSearch(value, LastText)
{
    global 搜索框ID,文本框ID,所有路径合集,文本框内容写入,启用ev进行搜索,ev排除列表,返回的最多结果次数,文件夹名显示在前,Text2,搜索上次文本,实时Text

    ; 重置计时器标识
    searchbox.DebounceTimer := 0

    If (value And value != 搜索上次文本)
    {
        ; 第一步永远是「不依赖 Everything 的本地匹配」：常用路径 / 所有路径 /
        ; 历史打开 / 当前打开都在 所有路径合集 里。这一步先算出来，EV 开着关着都不影响，
        ; 这样关掉 Everything 之后依然能搜到这些内容。
        Text := ""
        for index, ele in 所有路径合集
        {
            if (ele = "")
                continue
            if (InStr(ele,value))
                Text .= (Text ? "|" ele : ele)
        }

        ; 第二步才叠加 Everything 的全盘结果
        if (启用ev进行搜索 = "开启") {
            value2 := everythingSearch(ev排除列表 " " value, 返回的最多结果次数)   ;调用everything进行搜索
            if (value2 != "") {
                value2 := StrReplace(value2, "`n", "|")
                Text := Text ? (value2 "|" Text) : value2
            }
            ; 返回空就代表 Everything 没在跑（或查询失败），此时保持上面算好的本地结果，
            ; 不做任何覆盖——原来的写法一旦 EV 不可用就会把列表刷成空白
        }

        if (Text != Text2)
            更新ListView内容(Text)
        Text2:=Text
    }
    Else If (!value)
    {
        ; 搜索框被清空 → 回到「当前标签页」的列表。
        ;
        ; 这里原来无条件执行 更新ListView内容(文本框内容写入)，两个问题：
        ;   1) 文本框内容写入 只在启动和"刷新当前列表"时更新，它记的是启动那一刻的默认列表；
        ;      用户点过"全部目录路径 / 常用 / 历史"等标签后，一按键盘就被刷回默认的"当前打开"。
        ;   2) searchbox() 挂在 WM_KEYDOWN 上，任何按键（方向键、翻页键、Ctrl）都会调到这儿，
        ;      哪怕搜索框本来就是空的，列表也会被重刷一遍，选中行和滚动位置跟着复位。
        ; 所以改成：只在「刚才是搜索状态、现在清空了」时才回退，且回退到 实时Text。
        if (搜索上次文本 != "" or Text2 != "")
        {
            Text2 := ""
            更新ListView内容(实时Text)
        }
    }

    ; 更新LastText（原来写的是 searchbox.LastText，那是另一个不存在的对象，
    ; 导致这个去重值从未生效过；改为真正的全局变量）
    搜索上次文本 := value
}

; 搜索框右键菜单里点「剪切 / 粘贴」之后触发。
; 这两条路走的是 EDIT 自己的消息处理，不产生 WM_KEYDOWN，searchbox() 收不到，
; 所以在这里补一次重新过滤，否则列表会停在上一次的搜索词上。
搜索框内容变更:
    GuiControlGet, 变更后值, , %搜索框ID%
    Text2 := ""
    PerformSearch(变更后值, "")
return

RemoveToolTip:
    ToolTip
return

;字符坐标替换------------------------------------------------------------------------------
字符坐标替换(str){
    global 唯一性
    WinGetPos, 父窗口X, 父窗口Y, 父窗口W, 父窗口H, ahk_id %唯一性%
    ;GetWindowRect(唯一性, 父窗口X, 父窗口Y)
    GetClientSize(唯一性, 父窗口W, 父窗口H)

    CoordMode, Mouse, Screen
    MouseGetPos, 鼠标位置X, 鼠标位置Y

    str := StrReplace(str, "鼠标位置X", 鼠标位置X)
    str := StrReplace(str, "鼠标位置Y", 鼠标位置Y)

    str := StrReplace(str, "父窗口X", 父窗口X)
    str := StrReplace(str, "父窗口Y", 父窗口Y)
    str := StrReplace(str, "父窗口W", 父窗口W)
    str := StrReplace(str, "父窗口H", 父窗口H)
    Return str
}

ExitScript:
常驻恢复_清除(参数2)   ; 走到这里说明窗口没能正常显示出来，恢复记录不该留着
ExitApp ; 退出脚本
return

获取窗口信息:

    屏蔽xiaoyao窗口列表:=Var_Read("","ahk_exe IDMan.exe","窗口列表2",软件安装路径 "\个人配置.ini","是")

    WinGetTitle, WinTitle22, ahk_id %参数2%
    WinGetClass, WinClass22, ahk_id %参数2%
    WinGet, WinExe22, ProcessName, ahk_id %参数2%
    ; 格式化窗口信息
    NewEntry := WinTitle22 " ahk_class " WinClass22 " ahk_exe " WinExe22

    ; 检查是否已存在相同条目

    EntryExists := false
    Loop, Parse, 屏蔽xiaoyao窗口列表, `n, `r
    {
        ; 比较忽略前后空格
        if (Trim(A_LoopField) = Trim(NewEntry)){
            EntryExists := true
            break
        }
    }
Return

禁止当前窗口自动弹出:
    gosub,获取窗口信息

    if (!EntryExists){
        ; 添加到编辑框
        NewList := 屏蔽xiaoyao窗口列表 ? 屏蔽xiaoyao窗口列表 "`n" NewEntry : NewEntry
        ;MsgBox,% NewList
        IniDelete, %软件安装路径%\个人配置.ini,窗口列表2
        IniWrite, %NewList%, %软件安装路径%\个人配置.ini,窗口列表2
        run,"%软件安装路径%\XiaoYao_快速跳转.exe" "%软件安装路径%\主程序.ahk"
    }Else{
        ; 如果已存在，则从编辑框中移除
        NewList := ""
        Loop, Parse, 屏蔽xiaoyao窗口列表, `n, `r
        {
            if !(Trim(A_LoopField) = Trim(NewEntry)){
                NewList .= (NewList ? "`n" : "") A_LoopField
            }
        }

        ;MsgBox,2%NewList%
        IniDelete, %软件安装路径%\个人配置.ini,窗口列表2
        IniWrite, %NewList%, %软件安装路径%\个人配置.ini,窗口列表2
        run,"%软件安装路径%\XiaoYao_快速跳转.exe" "%软件安装路径%\辅助\自动弹出常驻窗口.ahk"
    }

return

允许当前窗口自动弹出:
    gosub,获取自动弹出窗口信息

    if (!EntryExists_AutoPopup){
        ; 添加到配置列表中
        NewList := 常驻窗口窗口列表 ? 常驻窗口窗口列表 "`n" NewEntry : NewEntry
        IniDelete, %软件安装路径%\个人配置.ini,窗口列表1
        IniWrite, %NewList%, %软件安装路径%\个人配置.ini,窗口列表1
        ; 添加后重启主程序生效
        run,"%软件安装路径%\XiaoYao_快速跳转.exe" "%软件安装路径%\主程序.ahk"
    }
return

从自动弹出列表中移除:
    gosub,获取自动弹出窗口信息

    if (EntryExists_AutoPopup){
        ; 从配置列表中过滤掉当前窗口
        NewList := ""
        Loop, Parse, 常驻窗口窗口列表, `n, `r
        {
            if !(Trim(A_LoopField) = Trim(NewEntry)){
                NewList .= (NewList ? "`n" : "") A_LoopField
            }
        }
        IniDelete, %软件安装路径%\个人配置.ini,窗口列表1
        IniWrite, %NewList%, %软件安装路径%\个人配置.ini,窗口列表1
        ; 移除后重启常驻窗口辅助脚本生效
        run,"%软件安装路径%\XiaoYao_快速跳转.exe" "%软件安装路径%\辅助\自动弹出常驻窗口.ahk"
    }
return

在该程序中禁用xiaoyao:
    WinGet, WinExe22, ProcessName, ahk_id %参数2%
    NewList2 := RemoveDuplicateLines(屏蔽xiaoyao程序列表 "`," WinExe22,jiangeci:="`,")
    IniWrite, %NewList2%, %软件安装路径%\个人配置.ini,基础配置,屏蔽xiaoyao程序列表
    run,"%软件安装路径%\XiaoYao_快速跳转.exe" "%软件安装路径%\主程序.ahk"
;MsgBox, %NewList2%
return

导出日志:
    未转化之前的坐标x:=Var_Read("窗口初始坐标x","","基础配置",软件安装路径 "\个人配置.ini","是")
    未转化之前的坐标y:=Var_Read("窗口初始坐标y","","基础配置",软件安装路径 "\个人配置.ini","是")
    窗口初始宽度:=Var_Read("窗口初始宽度","","基础配置",软件安装路径 "\个人配置.ini","是")
    窗口初始高度:=Var_Read("窗口初始高度","","基础配置",软件安装路径 "\个人配置.ini","是")

    转化之后的坐标x:= Calculate(字符坐标替换(未转化之前的坐标x))
    转化之后的坐标y:= Calculate(字符坐标替换(未转化之前的坐标y))

    SysGet, VirtualWidth, 78
    SysGet, VirtualHeight, 79
    ;坐标保护防止显示在屏幕外面
    转化之后的坐标x2:= 转化之后的坐标x
    转化之后的坐标y2:= 转化之后的坐标y
    if  (VirtualWidth < (转化之后的坐标x + 窗口初始宽度))
        转化之后的坐标x2:= VirtualWidth - 窗口初始宽度
    if  (VirtualHeight < (转化之后的坐标y + 窗口初始高度))
        转化之后的坐标y2:= VirtualHeight - 窗口初始高度

    常驻窗口的相关坐标信息:="未转化之前的坐标x：" 未转化之前的坐标x "`n未转化之前的坐标y：" 未转化之前的坐标y "`n转化之后的坐标x：" 转化之后的坐标x "`n转化之后的坐标y：" 转化之后的坐标y "`n屏幕保护后的坐标x2：" 转化之后的坐标x2 "`n屏幕保护后的坐标y2：" 转化之后的坐标y2

    SysGet, MonitorCount, MonitorCount
    SysGet, MonitorPrimary, MonitorPrimary
    ;MsgBox, 显示器的数量‌:`t%MonitorCount%`n主显示器:`t%MonitorPrimary%
    显示屏信息:=""
    Loop, %MonitorCount%
    {
        SysGet, MonitorName, MonitorName, %A_Index%
        SysGet, Monitor, Monitor, %A_Index%
        SysGet, MonitorWorkArea, MonitorWorkArea, %A_Index%
        显示屏信息 .="显示屏:`t#" A_Index "`n名称:`t" MonitorName "`n左边:`t" MonitorLeft " (" MonitorWorkAreaLeft " work)`n上边:`t" MonitorTop " (" MonitorWorkAreaTop " work)`n右边:`t" MonitorRight " (" MonitorWorkAreaRight " work)`n下边:`t" MonitorBottom " (" MonitorWorkAreaBottom " work)`n"
        ;MsgBox, 显示屏:`t#%A_Index%`n名称:`t%MonitorName%`n左边:`t%MonitorLeft% (%MonitorWorkAreaLeft% work)`n上边:`t%MonitorTop% (%MonitorWorkAreaTop% work)`n右边:`t%MonitorRight% (%MonitorWorkAreaRight% work)`n下边:`t%MonitorBottom% (%MonitorWorkAreaBottom% work)
    }

    显示器的信息:= "显示器数量: " MonitorCount "`n主显示器: " MonitorPrimary "`n`n显示屏信息:`n" 显示屏信息

    WinGetPos, 活动窗口X, 活动窗口Y, 活动窗口W, 活动窗口H, ahk_id %唯一性%
    WinGetPos, 常驻窗口X2, 常驻窗口Y2, 常驻窗口W2, 常驻窗口H2, %窗口标题名称%

    父窗口的信息:= "活动窗口：X: " 活动窗口X "  Y: " 活动窗口Y "  W: " 活动窗口W "  H: " 活动窗口H
    常驻窗口的信息:= "常驻窗口：X2: " 常驻窗口X2 "  Y2: " 常驻窗口Y2 "  W2: " 常驻窗口W2 "  H2: " 常驻窗口H2

    ;MsgBox, % 常驻窗口的相关坐标信息 "`n`n" 父窗口的信息 "`n" 常驻窗口的信息 "`n`n" 显示器的信息
    ttip(T("message.log_exported"),3000)
    FileAppend,% "窗口边界信息：" VirtualWidth " " VirtualHeight "`n`n" 常驻窗口的相关坐标信息 "`n`n" 父窗口的信息 "`n" 常驻窗口的信息 "`n`n" 显示器的信息,%软件安装路径%\导出日志%A_Now%.txt
Return

;Everything搜=========================================================================================
;[使用everything搜索,返回第一个匹配值]
everythingSearch(str,最多次数:="150",MatchPath:="0",MatchWholeWord:="0",MatchCase:="0",Regex:="0",Max:="150",Sort1:="1"){
    global everyDLL
    ; DLL 没加载成功（没装 Everything / 文件缺失）时不要硬调，否则 DllCall 会弹错误框
    if (everyDLL = "" or !FileExist(everyDLL))
        return ""
    ev := new everything_xiaoyao
    ;set
    ;MatchPath 完整路径匹配(true)
    ;MatchWholeWord 全字匹配(true)
    ;MatchCase 匹配大小写(true)
    ;Regex 匹配正则表达式(true)
    ;Max 返回的最大结果数(1)
    ;Sort 结果的排序方式(1-26) https://www.voidtools.com/zh-cn/support/everything/sdk/everything_setsort/
    ;ev.SetMatchPath(MatchPath)  ;完整路径匹配(1)
    ;ev.SetMatchWholeWord(MatchWholeWord)     ;全字匹配(1)
    ;ev.SetMatchCase(MatchCase)  ;匹配大小写(1)
    ;ev.SetRegex(Regex)  ;匹配正则表达式(1)
    ;ev.SetMax(Max)    ;返回的最大结果数(10)
    ;ev.SetSort(Sort1)   ;结果的排序方式(1-26) https://www.voidtools.com/zh-cn/support/everything/sdk/everything_setsort/

    ev.SetSearch(str)
    ;执行搜索
    ;返回 0 说明 IPC 不通（Everything 没启动 / 刚被关掉），直接给空字符串，
    ;由调用方退回本地匹配；不做这一步会取回上一次查询残留的结果，看起来像"搜错了"
    if !(ev.Query())
        return ""
    所有结果文件路径:=""
    Loop,%最多次数%
    {
        结果路径 := ev.GetResultFullPathName(A_Index-1)
        if (结果路径 = "")
            break
        所有结果文件路径.=结果路径 "`n"
    }
    return trim(所有结果文件路径, "`n")
}

;[IPC方式和everything进行通讯，修改于AHK论坛]
class everything_xiaoyao
{
    __New(){
        this.hModule := DllCall("LoadLibrary", str, everyDLL)
    }
    __Get(aName){
    }
    __Set(aName, aValue){
    }
    __Delete(){
        DllCall("FreeLibrary", "UInt", this.hModule)
        return
    }
    SetSearch(aValue){
        this.eSearch := aValue
        ; DLL 里只有 Everything_SetSearchW / A，没有不带后缀的 Everything_SetSearch，
        ; 写错名字 DllCall 会静默失败（返回 0，不报错），搜索词根本没送给 Everything
        dllcall(everyDLL "\Everything_SetSearchW","wstr",aValue)
        return
    }
    ;设置全字匹配
    SetMatchWholeWord(aValue){
        this.eMatchWholeWord := aValue
        dllcall(everyDLL "\Everything_SetMatchWholeWord",int,aValue)
        return
    }
    ;完整路径匹配
    SetMatchPath(aValue){
        this.eMatchPath := aValue
        dllcall(everyDLL "\Everything_SetMatchPath",int,aValue)
        return
    }
    ;大小写匹配
    SetMatchCase(aValue){
        this.eMatchCase := aValue
        dllcall(everyDLL "\Everything_SetMatchCase",int,aValue)
        return
    }
    ;设置正则表达式搜索
    SetRegex(aValue){
        this.eRegex := aValue
        dllcall(everyDLL "\Everything_SetRegex",int,aValue)
        return
    }
    ;【新增】设置返回的最大结果数
    SetMax(aValue){
        this.eMax := aValue
        dllcall(everyDLL "\Everything_SetMax", "int", aValue)
        return
    }
    ;【新增】设置结果的排序方式
    SetSort(aValue){
        this.eSort := aValue
        dllcall(everyDLL "\Everything_SetSort", "int", aValue)
        return
    }
    ;【新增】最大结果数
    GetMax(){
        return dllcall(everyDLL "\Everything_GetMax")
    }
    ;【新增】结果的排序方式
    GetSort(){
        return dllcall(everyDLL "\Everything_GetSort")
    }
    ;【新增】实际的结果的排序方式
    GetResultListSort(){
        return dllcall(everyDLL "\Everything_GetResultListSort")
    }

    ;执行搜索动作
    Query(aValue=1){
        ; 导出名只有 Everything_QueryW / A；返回值 1=成功，0=失败（Everything 未运行）
        return dllcall(everyDLL "\Everything_QueryW","int",aValue,"int")
    }
    ;返回管理员权限状态
    GetIsAdmin(){
        return dllcall(everyDLL "\Everything_IsAdmin")
    }
    ;返回匹配总数
    GetTotResults(){
        return dllcall(everyDLL "\Everything_GetTotResults")
    }
    ;返回可见文件结果的数量
    GetNumFileResults(){
        return dllcall(everyDLL "\Everything_GetNumFileResults")
    }
    ;返回文件名
    GetResultFileName(aValue){
        ; 导出名只有 Everything_GetResultFileNameW；返回值是指针，必须按 Ptr 取，
        ; 否则 64 位下会被截断成 int
        h := dllcall(everyDLL "\Everything_GetResultFileNameW","int",aValue,"ptr")
        return h ? strget(h, 0, "UTF-16") : ""
    }
    ;返回文件全路径
    GetResultFullPathName(aValue,cValue=1000){
        VarSetCapacity(bValue, cValue*2, 0)
        ; 导出名只有 Everything_GetResultFullPathNameW
        if !dllcall(everyDLL "\Everything_GetResultFullPathNameW","int",aValue,"ptr",&bValue,"int",cValue)
            return ""
        return StrGet(&bValue, cValue, "UTF-16")
    }
}

更新ListView内容(str,分隔符:="|"){
    ; 现代界面适配：把原来的 LV_Add 数据转成自绘虚拟列表
    MUI_设置列表(str, 分隔符)
}
; 设置列宽并限制最大值的函数
SetColumnWidthWithLimit(col, maxWidth){
    ; 现代界面为自绘列表，无固定列宽；保留函数以兼容旧调用
    return
}
获取选中项的值(行号){
    Return MUI_取路径(行号)
}

获取选中项的值2(){
    Return MUI_选中路径()
}
; 悬停提示 / 鼠标移动由 XY_现代UI.ahk 的 MUI_WM_MOUSEMOVE 与 MUI_显示提示 接管
获取自动弹出窗口信息:
    常驻窗口窗口列表:=Var_Read("","", "窗口列表1",软件安装路径 "\个人配置.ini","是")

    WinGetTitle, WinTitle22, ahk_id %参数2%
    WinGetClass, WinClass22, ahk_id %参数2%
    WinGet, WinExe22, ProcessName, ahk_id %参数2%
    ; 格式化窗口信息
    NewEntry := WinTitle22 " ahk_class " WinClass22 " ahk_exe " WinExe22

    ; 检查是否已存在相同条目
    EntryExists_AutoPopup := false
    Loop, Parse, 常驻窗口窗口列表, `n, `r
    {
        ; 比较忽略前后空格
        if (Trim(A_LoopField) = Trim(NewEntry)){
            EntryExists_AutoPopup := true
            break
        }
    }
Return

;==================================================================================================
; 【新增】常用路径实时刷新 2026-11-07
; 右键移除/添加后立刻做三件事：重读 ini 重建内存数据、刷新当前 ListView、通知其它常驻窗口。
;==================================================================================================
重新读取分组常用路径:
    常用分组路径 := []
    loop 5
    {
        常用路径开关%A_Index% := Var_Read("常用路径开关" A_Index,"0","基础配置",软件安装路径 "\个人配置.ini","是")
        if (常用路径开关%A_Index% = "1"){
            常用路径名称%A_Index% := Var_Read("常用路径名称" A_Index,"常用" A_Index,"基础配置",软件安装路径 "\个人配置.ini","是")
            段内容 := 程序专属路径筛选(ReplaceVars(Var_Read("","","常用路径" A_Index,软件安装路径 "\个人配置.ini","是")), 参数2)
            if (替换双斜杠单反斜杠双引号 = "开启")
                段内容 := RegExReplace(StrReplace(段内容, """", ""), "\\\\|/", "\")
            常用分组路径[A_Index] := 段内容
            常用路径%A_Index% := 段内容
        }Else{
            常用路径名称%A_Index% := ""
            常用路径%A_Index% := ""
            常用分组路径[A_Index] := ""
        }
    }
Return

;[父窗口重新获得焦点时，只同步各文件管理器的当前路径]--------------------
; 配置类数据（常用、分类、历史、DO 收藏夹）沿用内存里的值；内容一致时跳过重建，保留选中行与滚动位置
焦点刷新文件管理器路径:
    if (当前视图标签 != "当前打开" and 当前视图标签 != "全部目录路径")
        Return
    DetectHiddenWindows,Off
    资管所有路径:=""
    do所有路径:=""
    tc所有路径:=""
    xy所有路径:=""
    qdir所有路径:=""
    dc所有路径:=""
    arke所有路径:=""
    if WinExist("ahk_exe explorer.exe ahk_class CabinetWClass")
        资管所有路径:=Explorer_Path() "`n" Explorer_Path全部()
    if WinExist("ahk_exe dopus.exe")
        do所有路径:= Trim(DirectoryOpusgetinfo(0),"`n")
    if WinExist("ahk_class TTOTAL_CMD")
        tc所有路径:= TotalCommander_path("0")
    xy所有路径:=XYplorer_Path()
    qdir所有路径:=Q_Dir_Path()
    dc所有路径:=DoubleCommander_path(给dc发送热键)
    arke所有路径:=Arke_Path()

    if (当前视图标签 = "当前打开")
        实时Text:= 换行符转换为竖杠(RemoveDuplicateLines(移除空白行(Trim(资管所有路径 "`n" do所有路径 "`n" tc所有路径 "`n" xy所有路径 "`n" qdir所有路径 "`n" dc所有路径 "`n" arke所有路径,"`n"))))
    Else {
        合并所有路径:= Trim(资管所有路径, "`n") "`n" Trim(do所有路径, "`n") "`n" Trim(tc所有路径, "`n") "`n" Trim(获取到的do收藏夹路径, "`n") "`n" Trim(常用所有路径, "`n") "`n" Trim(历史所有路径, "`n") "`n" Trim(xy所有路径, "`n") "`n" Trim(qdir所有路径, "`n") "`n" Trim(dc所有路径, "`n") "`n" Trim(arke所有路径, "`n")
        合并所有路径:=RemoveDuplicateLines(合并所有路径)
        实时Text:= 换行符转换为竖杠(Trim(移除空白行(合并所有路径),"`n"))
    }
    if (实时Text = 文本框内容写入)
        Return
    文本框内容写入 := 实时Text
    更新ListView内容(实时Text)
    ; 搜索框里正有关键字时重新过滤一次
    GuiControlGet, 搜索值, , %搜索框ID%
    if (搜索值 != ""){
        Text2 := ""
        搜索上次文本 := ""
        PerformSearch(搜索值, "")
    }
Return

刷新当前列表:
    gosub, 将所有内容路径加入到数组    ; 重读 ini 主段 + 分类段
    gosub, 将所有内容路径加入到数组2   ; 重建 所有路径合集 / 合并所有路径
    if (当前视图标签 = "")
        当前视图标签 := "当前打开"
    Gosub, %当前视图标签%
    文本框内容写入 := 实时Text
    ; 若搜索框里正有关键字，重新过滤一次，避免移除后突然跳回未过滤列表
    GuiControlGet, 搜索值, , %搜索框ID%
    if (搜索值 != ""){
        Text2 := ""
        搜索上次文本 := ""   ; 清掉去重值，否则关键字没变时会被判定为"重复搜索"直接跳过
        PerformSearch(搜索值, "")
    }
Return

; 向所有常驻窗口广播变更（wParam 带自己的脚本窗口句柄，接收方据此忽略自己）
广播常用变更(){
    global 常用变更消息
    if (常用变更消息)
        DllCall("user32\PostMessage", "Ptr", 0xFFFF, "UInt", 常用变更消息, "Ptr", A_ScriptHwnd, "Ptr", 0, "Int")
}

收到常用变更通知(wParam, lParam, msg, hwnd){
    global 常用变更消息
    if (msg != 常用变更消息) or (wParam = A_ScriptHwnd)
        return 0
    SetTimer, 收到后刷新常用列表, -100
    return 0
}

收到后刷新常用列表:
    SetTimer, 收到后刷新常用列表, Off
    if (参数1 != "-常驻窗口跟随") or (Gui_winID = "") or !WinExist("ahk_id " Gui_winID)
        Return
    gosub, 刷新当前列表
Return
