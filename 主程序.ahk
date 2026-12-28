;====================================================================================
;仿Listary_C+G 列出打开的路径 （支持文件管理器、Directory Opus、 TC）最后更新：20260728
;代码借鉴 https://www.autohotkey.com/boards/viewtopic.php?f=6&t=102377
;====================================================================================
#NoEnv
#Persistent ;~让脚本持久运行
#SingleInstance,Force ;~运行替换旧实例
#Include %A_ScriptDir%\辅助\公用函数.ahk
#Include %A_ScriptDir%\辅助\语言包.ahk

SendMode Input
SetWorkingDir %A_ScriptDir%
SetBatchLines -1

软件版本号:="4.6.7"

;如果配置不存在，新建一个默认配置
if not FileExist(A_ScriptDir "\个人配置.ini")
    FileCopy,%A_ScriptDir%\ICO\默认.ini, %A_ScriptDir%\个人配置.ini

I18n_Init(A_ScriptDir)

;判断是否管理员启动
Gosub, Label_AdminLaunch

;清除辅助脚本进程
;【常驻窗口自动恢复·第 1 步】先打「正在重载」标记：随后被关掉的常驻窗口看到标记，
;就知道这是重启导致的关闭，从而保留自己的恢复记录（否则会被当成用户主动关闭而清掉）
常驻恢复_开始重载()
FileRead,后台隐藏运行脚本记录,%A_Temp%\后台隐藏运行脚本记录.txt
Loop, parse, 后台隐藏运行脚本记录, `n, `r
{
    WinKill,ahk_id %A_LoopField%
}
FileDelete, %A_Temp%\后台隐藏运行脚本记录.txt
;【常驻窗口自动恢复·第 2 步】等主程序初始化完，把刚才被关掉的跟随窗口重新拉起来
SetTimer, 恢复常驻跟随窗口, -800

run,"%A_ScriptDir%\XiaoYao_快速跳转.exe" "%A_ScriptDir%\辅助\解决菜单不消失.ahk"

;------------------ 读取配置 ------------------
热键:="^g"
自动弹出菜单:="开启"
菜单背景颜色:=""
延迟自动弹出时间:="250"
自定义常用路径:=A_Desktop "`n" A_MyDocuments
开机自启:="0"
global 全局变量11:="0"

global DO的收藏夹
global do收藏夹所有路径
global 全局性菜单
global processList:="ahk_class #32770"

global 全局历史跳转
FileRead, 全局历史跳转, %A_ScriptDir%\ICO\历史跳转.ini

热键:=Var_Read("热键","","基础配置",A_ScriptDir "\个人配置.ini","否")
自动弹出菜单:=Var_Read("自动弹出菜单","关闭","基础配置",A_ScriptDir "\个人配置.ini","是")
自动跳转到文件管理器路径:=Var_Read("自动跳转到文件管理器路径","关闭","基础配置",A_ScriptDir "\个人配置.ini","否")
菜单背景颜色:=Var_Read("菜单背景颜色","","基础配置",A_ScriptDir "\个人配置.ini","是")
global 延迟自动弹出时间:=Var_Read("延迟自动弹出时间","100","基础配置",A_ScriptDir "\个人配置.ini","是")

替换双斜杠单反斜杠双引号:=Var_Read("替换双斜杠单反斜杠双引号","关闭","基础配置",A_ScriptDir "\个人配置.ini","是")

DirectoryOpus全标签路径:=Var_Read("DirectoryOpus全标签路径","开启","基础配置",A_ScriptDir "\个人配置.ini","是")
弹出位置X坐标:=Var_Read("弹出位置X坐标","","基础配置",A_ScriptDir "\个人配置.ini","是")
弹出位置Y坐标:=Var_Read("弹出位置Y坐标","","基础配置",A_ScriptDir "\个人配置.ini","是")

一键跳转热键:=Var_Read("一键跳转热键","","基础配置",A_ScriptDir "\个人配置.ini","否")
跳转方式:=Var_Read("跳转方式","1","基础配置",A_ScriptDir "\个人配置.ini","是")
保留个数:=Var_Read("历史跳转保留数","5","基础配置",A_ScriptDir "\个人配置.ini","是")
开机自启:=Var_Read("开机自启","关闭","基础配置",A_ScriptDir "\个人配置.ini","是")

DO的收藏夹:=Var_Read("DO的收藏夹","开启","基础配置",A_ScriptDir "\个人配置.ini","是")
if (DO的收藏夹="开启")
    do收藏夹所有路径:=DirectoryOpusgetfa()

自动弹出常驻窗口:=Var_Read("自动弹出常驻窗口","开启","基础配置",A_ScriptDir "\个人配置.ini","是")
常驻搜索窗口呼出热键:=Var_Read("常驻搜索窗口呼出热键","","基础配置",A_ScriptDir "\个人配置.ini","否")
窗口初始坐标x:=Var_Read("窗口初始坐标x","父窗口X + 父窗口W","基础配置",A_ScriptDir "\个人配置.ini","是")
窗口初始坐标y:=Var_Read("窗口初始坐标y","父窗口Y + 20","基础配置",A_ScriptDir "\个人配置.ini","是")
窗口初始宽度:=Var_Read("窗口初始宽度","300","基础配置",A_ScriptDir "\个人配置.ini","是")
窗口初始高度:=Var_Read("窗口初始高度","360","基础配置",A_ScriptDir "\个人配置.ini","是")
窗口背景颜色:=Var_Read("窗口背景颜色","","基础配置",A_ScriptDir "\个人配置.ini","是")
窗口字体颜色:=Var_Read("窗口字体颜色","","基础配置",A_ScriptDir "\个人配置.ini","是")
窗口字体名称:=Var_Read("窗口字体名称","","基础配置",A_ScriptDir "\个人配置.ini","是")
窗口字体大小:=Var_Read("窗口字体大小","9","基础配置",A_ScriptDir "\个人配置.ini","是")
窗口透明度:=Var_Read("窗口透明度","245","基础配置",A_ScriptDir "\个人配置.ini","是")
失效路径显示设置:=Var_Read("失效路径显示设置","开启","基础配置",A_ScriptDir "\个人配置.ini","是")
文件夹名显示在前:=Var_Read("文件夹名显示在前","关闭","基础配置",A_ScriptDir "\个人配置.ini","是")
菜单全局热键:=Var_Read("菜单全局热键","","基础配置",A_ScriptDir "\个人配置.ini","否")
常驻窗口全局热键:=Var_Read("常驻窗口全局热键","","基础配置",A_ScriptDir "\个人配置.ini","否")
全局性菜单项功能:=Var_Read("全局性菜单项功能","复制到剪切板","基础配置",A_ScriptDir "\个人配置.ini","是")
初始文本框内容:=Var_Read("初始文本框内容","当前打开","基础配置",A_ScriptDir "\个人配置.ini","是")
是否加载图标:=Var_Read("是否加载图标","开启","基础配置",A_ScriptDir "\个人配置.ini","是")
常用路径最多显示数量:=Var_Read("常用路径最多显示数量","9","基础配置",A_ScriptDir "\个人配置.ini","是")
屏蔽xiaoyao程序列表:=Var_Read("屏蔽xiaoyao程序列表","War3.exe,dota2.exe,League of Legends.exe","基础配置",A_ScriptDir "\个人配置.ini","是")
深浅主题切换:=Var_Read("深浅主题切换","跟随系统","基础配置",A_ScriptDir "\个人配置.ini","是")
global 只显示文件夹名:=Var_Read("只显示文件夹名","关闭","基础配置",A_ScriptDir "\个人配置.ini","是") ; 【新增配置项】
global 显示此电脑子菜单:=Var_Read("显示此电脑子菜单","开启","基础配置",A_ScriptDir "\个人配置.ini","是")

默认常驻窗口窗口列表:="
(
选择解压路径 ahk_class #32770 ahk_exe Bandizip.exe
选择 ahk_class #32770 ahk_exe Bandizip.exe
解压路径和选项 ahk_class #32770 ahk_exe WinRAR.exe
选择目标文件夹 ahk_class #32770 ahk_exe dopus.exe
)"
常驻窗口窗口列表:=Var_Read("",默认常驻窗口窗口列表,"窗口列表1",A_ScriptDir "\个人配置.ini","是")

;----------------黑名单窗列表读取-----------
屏蔽xiaoyao窗口列表:=Var_Read("","ahk_exe IDMan.exe","窗口列表2",A_ScriptDir "\个人配置.ini","是")

;解析窗口列表到数组
windows2 := []
Loop, Parse, 屏蔽xiaoyao窗口列表, `n, `r
{
    if not (RegExMatch(A_LoopField, "^\s*$"))
        windows2.Push(Trim(A_LoopField))
}
Loop, Parse, 屏蔽xiaoyao程序列表, `,
{
    if not (RegExMatch(A_LoopField, "^\s*$"))
        windows2.Push(Trim("ahk_exe " A_LoopField))
}
;----------------黑名单窗列表读取-----------

窗口文本行距:=Var_Read("窗口文本行距","20","基础配置",A_ScriptDir "\个人配置.ini","是")
隐藏软件托盘图标:=Var_Read("隐藏软件托盘图标","关闭","基础配置",A_ScriptDir "\个人配置.ini","是")
手动弹出计数:=Var_Read("手动弹出计数","0","基础配置",A_ScriptDir "\个人配置.ini","是")
自动弹出菜单计数:=Var_Read("自动弹出菜单计数","0","基础配置",A_ScriptDir "\个人配置.ini","是")
给dc发送热键:=Var_Read("给dc发送热键","^+{F12}","基础配置",A_ScriptDir "\个人配置.ini","是")
global 不存在时新建:=Var_Read("不存在时新建","关闭","基础配置",A_ScriptDir "\个人配置.ini","是")

;【新增】常用路径统一由该标签读取：启动时读一次，每次弹菜单前再读一次（保证实时生效）
Gosub, 重新读取常用路径配置

;------------------ 读取配置终止线 ----------------

if (隐藏软件托盘图标="开启"){
    Menu, Tray, NoIcon
}
if not FileExist(A_ScriptDir "\ICO\历史跳转.ini")
    FileAppend, ,%A_ScriptDir%\ICO\历史跳转.ini

if (开机自启="开启")
    开机自启:="1"
Else
    开机自启:="0"

Label_AutoRun(开机自启)
;------------------ 托盘右键菜单设置 ----------------
Menu,Tray,NoStandard
Menu,Tray,Icon ,ICO/程序图标.ico

GuiTitleContent := A_IsAdmin ? T("app.admin") : ""
Menu,Tray,Tip,% T("app.tray_tip", "admin", GuiTitleContent, "version", 软件版本号)

Menu,Tray,add,% T("menu.settings"),打开设置
Menu,Tray,add,% T("menu.switch_style"),切换界面风格
Menu,Tray,add,% T("menu.about"),关于
Menu,Tray,add,% T("menu.folder"),打开软件安装目录
Menu,Tray,add
Menu,Tray,add,% T("menu.restart"),Menu_Reload
Menu,Tray,add,% T("menu.suspend"),Menu_Suspend
Menu,Tray,add,% T("menu.exit"),Menu_Exit
;------------------ 快捷键弹出设置 ------------------
global processList2:="ahk_class Qt5QWindowIcon`n" 常驻窗口窗口列表

Hotkey, If,WinActiveList(屏蔽xiaoyao程序列表)
if not (菜单全局热键="" || 菜单全局热键="ERROR")
    Hotkey, %菜单全局热键%, ShowMenu2
if not (常驻窗口全局热键="" || 常驻窗口全局热键="ERROR")
    Hotkey, %常驻窗口全局热键%, 打开常驻搜索窗口2
Hotkey, If

Hotkey, If,WinActiveList2(屏蔽xiaoyao程序列表)
if not (热键="" || 热键="ERROR")
    Hotkey, %热键%, ShowMenu1
if not (一键跳转热键="" || 一键跳转热键="ERROR")
    Hotkey, %一键跳转热键%, 一键跳转路径
if not (常驻搜索窗口呼出热键="" || 常驻搜索窗口呼出热键="ERROR")
    Hotkey, %常驻搜索窗口呼出热键%, 打开常驻搜索窗口
Hotkey, If

;深色/浅色主题切换1【开始】---------------------------------
if (IsDarkMode() and 深浅主题切换="跟随系统") or (深浅主题切换="深色"){
    Menu_Dark(2)    ;菜单强制深色
    if (菜单背景颜色="")
        菜单背景颜色 := "0x202020" ; 深色背景
}
;深色/浅色主题切换1【结束】---------------------------------

;------------------ 自动弹出菜单设置 ------------------
FileDelete, %A_Temp%\跳转默认打开记录.txt
run,"%A_ScriptDir%\XiaoYao_快速跳转.exe" "%A_ScriptDir%\辅助\自动弹出常驻窗口.ahk"

If (自动弹出菜单="开启" or 自动跳转到文件管理器路径="开启"){
    windows := []
    Loop, Parse, 常驻窗口窗口列表, `n, `r
    {
        if not (RegExMatch(A_LoopField, "^\s*$"))
            windows.Push(Trim(A_LoopField))
    }
    WPS_AddFileDialogWindowRules(windows)
    SetTitleMatchMode, 2
    SetTimer, 检查窗口列表, 10
}
return

;------------------ 生成菜单 ------------------
ShowMenu:
    ;【新增】每次弹菜单都重读常用路径，常驻窗口里移除/添加后无需重启即可生效
    Gosub, 重新读取常用路径配置
    ; 【新增】每次弹出菜单前，初始化菜单名称与真实路径的映射表
    global MenuDisplayMap := {}
    global FolderNameCount := {}
    global RealPathMap := {}

    ;【新增】每次弹菜单前清空子菜单。加了编号前缀后条目名不再相同，
    ; 若不清空，AHK 会把上一次的条目累积到同一个子菜单里。
    ; UseErrorLevel 保证菜单不存在时也不会弹错误框（首次运行就是这种情况）。
    待清空菜单列表 := ["更多常用", "更多常用路径1", "更多常用路径2", "更多常用路径3", "更多常用路径4", "更多常用路径5", "此电脑子菜单", "历史打开1", "do收藏夹", "更多设置项"]
    For _, 菜单名 in 待清空菜单列表
    {
        Menu, %菜单名%, UseErrorLevel
        Menu, %菜单名%, DeleteAll
    }
    ErrorLevel := 0

    ExplorerPath:=""
    DirectoryOpuspath:=""
    TotalCommanderpath:=""
    xy所有路径:=XYplorer_Path()
    qdir所有路径:=Q_Dir_Path()
    dc所有路径:=DoubleCommander_path(给dc发送热键)
    arke所有路径:=Arke_Path()

    开头内容:=T("menu.hint")

    if (全局性菜单="开启"){
        if (全局性菜单项功能="直接打开")
            开头内容:=T("menu.global_open_hint")
        Else
            开头内容:=T("menu.global_copy_hint")
    }
    DetectHiddenWindows,Off
    $WinID := WinExist("A")

    Menu ContextMenu, Add,%开头内容% , Choice
    Menu ContextMenu, Disable, %开头内容%

    ; ------------------ File Explorer ------------------
    if WinExist("ahk_exe explorer.exe ahk_class CabinetWClass"){
        folder:=Explorer_Path()
        ExplorerPath:=folder
        DispFolder := FormatMenuName(folder)
        Menu ContextMenu, Add, %DispFolder%, Choice
        if (是否加载图标 !="关闭")
            Menu ContextMenu, Icon, %DispFolder%, shell32.dll, 5
        For $Exp in ComObjCreate("Shell.Application").Windows{
            try folder := $Exp.Document.Folder.Self.Path
            if(!folder){
                Continue
            }
            DispFolder := FormatMenuName(folder)
            Menu ContextMenu, Add, %DispFolder%, Choice
            if (是否加载图标 !="关闭")
                Menu ContextMenu, Icon, %DispFolder%, shell32.dll, 5
        }
        $Exp := ""
    }

    ; ------------------ Total Commander ------------------
    SetTitleMatchMode RegEx
    if WinExist("ahk_exe i)totalcmd.*\.exe"){
        TotalCommanderpath:=TotalCommander_path("1")
        If (TotalCommanderpath != "") {
            DispTC := FormatMenuName(TotalCommanderpath)
            Menu ContextMenu, Add, %DispTC%, Choice
            if (是否加载图标 !="关闭")
                Menu ContextMenu, Icon, %DispTC%, ICO/Totalcmd.ico
        }
        TotalCommanderpath2:=TotalCommander_path("2")
        If (TotalCommanderpath2 != "") {
            DispTC2 := FormatMenuName(TotalCommanderpath2)
            Menu ContextMenu, Add, %DispTC2%, Choice
            if (是否加载图标 !="关闭")
                Menu ContextMenu, Icon, %DispTC2%, ICO/Totalcmd.ico
        }
    }
    SetTitleMatchMode 1

    ; ------------------ XYplorer ------------------
    Loop, parse, xy所有路径, `n, `r
    {
        DispName := FormatMenuName(A_LoopField)
        Menu ContextMenu, Add, %DispName%, Choice
        if (是否加载图标 !="关闭")
            Menu ContextMenu, Icon, %DispName%, ICO/XYplorer.ico
    }

    ; ------------------ Q_Dir ------------------
    Loop, parse, qdir所有路径, `n, `r
    {
        DispName := FormatMenuName(A_LoopField)
        Menu ContextMenu, Add, %DispName%, Choice
        if (是否加载图标 !="关闭")
            Menu ContextMenu, Icon, %DispName%, ICO/Q-Dir.ico
    }

    ; ------------------ DoubleCommander ------------------
    Loop, parse, dc所有路径, `n, `r
    {
        DispName := FormatMenuName(A_LoopField)
        Menu ContextMenu, Add, %DispName%, Choice
        if (是否加载图标 !="关闭")
            Menu ContextMenu, Icon, %DispName%, ICO/DoubleCommander.ico
    }

    ; ------------------ Arke ------------------
    Loop, parse, arke所有路径, `n, `r
    {
        DispName := FormatMenuName(A_LoopField)
        Menu ContextMenu, Add, %DispName%, Choice
        if (是否加载图标 !="关闭")
            Menu ContextMenu, Icon, %DispName%, ICO/arke.ico
    }

    ; ------------------ Directory Opus ------------------
    if WinExist("ahk_exe dopus.exe"){
        do所有标签页:= DirectoryOpusgetinfo(0)
        Loop, Parse, do所有标签页, `n, `r
        {
            if (A_Index = "1")
                DirectoryOpuspath:= A_LoopField
        }

        If (DirectoryOpus全标签路径="开启")
            结果:= Trim(DirectoryOpusgetinfo(0),"`n")
        Else
            结果:= Trim(DirectoryOpusgetinfo(2),"`n")

        Loop, parse, 结果, `n, `r
        {
            geshihua:= RTrim(A_LoopField,"\")
            DispName := FormatMenuName(geshihua)
            Menu ContextMenu, Add, %DispName%, Choice
            if (是否加载图标 !="关闭")
                Menu ContextMenu, Icon,%DispName%, ICO/dopus.ico
        }
    }

    ;------------------ 常用路径 ------------------
    自定义常用路径:=程序专属路径筛选(自定义常用路径2,$WinID)
    if (深浅主题切换="浅色" or (深浅主题切换="跟随系统" and not IsDarkMode()))
        Menu ContextMenu, Add
    Menu ContextMenu, Add, % T("menu.favorites_header"), Choice
    Menu ContextMenu, Disable, % T("menu.favorites_header")

    Menu ContextMenu, Add, % T("menu.add_current"), 添加到常用路径
    if (是否加载图标 !="关闭")
        Menu ContextMenu, Icon, % T("menu.add_current"), shell32.dll, 46

    ; 主菜单里已被固定条目占用的加速键：
    ; T加入常用 M更多常用 P此电脑 H历史打开 O收藏夹 S设置 C关闭菜单 A当前路径 B/D/E/F/G子分类
    主菜单保留键 := "TMPHOSCABDEFG"
    更多常用序号 := 0
    Loop, parse, 自定义常用路径, `n, `r
    {
        ; --- 【新增】解析 "真实路径=自定义名称" 格式 ---
        LoopPath := A_LoopField
        CustomName := ""
        if RegExMatch(LoopPath, "(.*)\?([^\?]+)$", m) {
            LoopPath := m1
            CustomName := m2
        }
        DispName := FormatMenuName(LoopPath, CustomName)
        ; -----------------------------------------------
        ; 超过上限时建立"更多常用"子菜单（无论该项是否可显示）
        if (A_Index = (常用路径最多显示数量 + 1)){
            Menu, 更多常用, Add,% T("menu.more_favorites_header"), Choice
            Menu, 更多常用, Disable,% T("menu.more_favorites_header")
            Menu ContextMenu, Add, % T("menu.more_favorites"), :更多常用
            if (是否加载图标 !="关闭")
                Menu ContextMenu, Icon,% T("menu.more_favorites"), shell32.dll, 44
        }
        if !((失效路径显示设置 !="关闭") or (失效路径显示设置 ="关闭" and FileExist(LoopPath)))
            Continue

        if (A_Index > 常用路径最多显示数量){
            ; 【新增】折叠进"更多常用"的条目同样带 1-9/0/A-Z 加速键（子菜单内独立编号）
            更多常用序号++
            菜单项名 := 带加速键的菜单名(DispName, 更多常用序号)
            Menu, 更多常用, Add, %菜单项名%, Choice
            if (是否加载图标 !="关闭")
                Menu, 更多常用, Icon, %菜单项名%, shell32.dll, 44
        }Else{
            菜单项名 := 带加速键的菜单名(DispName, A_Index, 主菜单保留键)
            Menu ContextMenu, Add, %菜单项名%, Choice
            if (是否加载图标 !="关闭")
                Menu ContextMenu, Icon, %菜单项名%, shell32.dll, 44
        }
    }

    ; 子分类入口统一用 B/D/E/F/G 打开（这 5 个字母已从上方的常用路径编号里排除）
    子分类快捷键表 := "BDEFG"
    Loop, 5
    {
        分类序号 := A_Index
        常用路径%A_Index%:= 程序专属路径筛选(常用路径%A_Index%, $WinID)
        if (常用路径开关%A_Index%="1" and 常用路径%A_Index%!="" and 常用路径名称%A_Index%!=""){
            常用路径名称:= 常用路径名称%A_Index%
            更多常用路径:="更多常用路径" A_Index
            分类键 := SubStr(子分类快捷键表, 分类序号, 1)
            分类菜单名 := (分类键 != "" and !InStr(常用路径名称, "&")) ? "(&" 分类键 ")" 常用路径名称 : 常用路径名称
            子项序号 := 0
            Loop, parse, 常用路径%A_Index%, `n, `r
            {
                ; --- 【新增】解析 "真实路径=自定义名称" 格式 ---
                LoopPath := A_LoopField
                CustomName := ""
                if RegExMatch(LoopPath, "(.*)\?([^\?]+)$", m) {
                    LoopPath := m1
                    CustomName := m2
                }
                ; 注意下方的 A_LoopField 已被替换为 LoopPath
                if (失效路径显示设置 !="关闭") or (失效路径显示设置 ="关闭" and FileExist(LoopPath)){
                    DispName := FormatMenuName(LoopPath, CustomName)
                    ; 【新增】用户自建子分类里的条目也带独立编号的加速键
                    子项序号++
                    菜单项名 := 带加速键的菜单名(DispName, 子项序号)
                    Menu, %更多常用路径%, Add, %菜单项名%, Choice
                    if (是否加载图标 !="关闭")
                        Menu, %更多常用路径%, Icon, %菜单项名%, shell32.dll, 4
                }
            }

            Menu ContextMenu, Add, %分类菜单名%, :%更多常用路径%
            if (是否加载图标 !="关闭")
                Menu ContextMenu, Icon, %分类菜单名%, shell32.dll, 44
        }
    }
    ; ------------------ 此电脑子菜单 ------------------
    if (显示此电脑子菜单 = "开启") {
        ; 1. 获取并添加所有磁盘盘符
        DriveGet, driveList, List
        此电脑序号 := 0
        Loop, Parse, driveList
        {
            DrivePath := A_LoopField ":\"
            DispName := FormatMenuName(DrivePath)
            此电脑序号++
            菜单项名 := 带加速键的菜单名(DispName, 此电脑序号)
            Menu, 此电脑子菜单, Add, %菜单项名%, Choice
            if (是否加载图标 !="关闭")
                Menu, 此电脑子菜单, Icon, %菜单项名%, shell32.dll, 9
        }

        Menu, 此电脑子菜单, Add ; 分隔线

        ; 2. 添加常用的系统级路径
        EnvGet, UserProfile, USERPROFILE
        ; 数据格式：绝对路径 | 菜单显示名称 | 图标所在DLL | 图标索引号
        SysPaths := A_Desktop "|桌面|shell32.dll|35`n" A_AppData "\Microsoft\Windows\Recent|最近|imageres.dll|113`n" A_MyDocuments "|文档|imageres.dll|112`n" UserProfile "\Pictures|图片|imageres.dll|117`n" UserProfile "\Music|音乐|imageres.dll|108`n" UserProfile "\Videos|视频|imageres.dll|189`n" UserProfile "\Downloads|下载|imageres.dll|184"

        Loop, Parse, SysPaths, `n
        {
            if (A_LoopField = "")
                Continue
            pArr := StrSplit(A_LoopField, "|")
            SysPath := pArr[1]
            SysName := pArr[2]
            IconDll := pArr[3]
            IconNum := pArr[4]

            ; 强制加入字典，确保不管“精简文件夹名”是否开启，系统路径都能被正确识别
            MenuDisplayMap[SysPath] := SysName
            RealPathMap[SysName] := SysPath

            此电脑序号++
            菜单项名 := 带加速键的菜单名(SysName, 此电脑序号)
            Menu, 此电脑子菜单, Add, %菜单项名%, Choice
            if (是否加载图标 !="关闭")
                Menu, 此电脑子菜单, Icon, %菜单项名%, %IconDll%, %IconNum%
        }

        ; 3. 挂载到主菜单
        Menu ContextMenu, Add, % T("menu.this_pc"), :此电脑子菜单
        if (是否加载图标 !="关闭")
            Menu ContextMenu, Icon, % T("menu.this_pc"), shell32.dll, 16
    }
    ; ---------------------------------------------------
    ;------------------ 历史打开 ------------------
    if (深浅主题切换="浅色" or (深浅主题切换="跟随系统" and not IsDarkMode()))
        Menu ContextMenu, Add

    Menu, 历史打开1, Add, % T("menu.paths_header"), Choice
    Menu, 历史打开1, Disable, % T("menu.paths_header")
    Menu ContextMenu, Add, % T("menu.history"), :历史打开1
    if (是否加载图标 !="关闭")
        Menu ContextMenu, Icon,% T("menu.history"), shell32.dll, 20
    历史序号 := 0
    if FileExist(A_ScriptDir "\ICO\历史跳转.ini"){
        历史跳转:=""
        历史跳转:=全局历史跳转
        if (历史跳转 !=""){
            Loop, parse, 历史跳转, `n, `r
            {
                if !(RegExMatch(A_LoopField, "^\s*$")){
                    if (失效路径显示设置 !="关闭") or (失效路径显示设置 ="关闭" and FileExist(A_LoopField)){
                        DispName := FormatMenuName(A_LoopField)
                        历史序号++
                        菜单项名 := 带加速键的菜单名(DispName, 历史序号)
                        Menu, 历史打开1, Add, %菜单项名%, Choice
                        if (是否加载图标 !="关闭")
                            Menu, 历史打开1, Icon, %菜单项名%, shell32.dll, 4
                    }
                }
            }
        }
    }

    ;------------------ do收藏夹 ------------------
    if (DO的收藏夹="开启") and (do收藏夹所有路径 !=""){
        Menu, do收藏夹, Add,% T("menu.dopus_hint"), Choice
        Menu, do收藏夹, Disable,% T("menu.dopus_hint")
        ; 原来与"历史打开"重复占用 H，实际永远按不到，这里改为 O
        Menu ContextMenu, Add, % T("menu.dopus"), :do收藏夹
        if (是否加载图标 !="关闭")
            Menu ContextMenu, Icon,% T("menu.dopus"), shell32.dll, 20
        收藏夹序号 := 0
        if (do收藏夹所有路径 !=""){
            Loop, parse, do收藏夹所有路径, `n, `r
            {
                if !(RegExMatch(A_LoopField, "^\s*$")){
                    if (失效路径显示设置 !="关闭") or (失效路径显示设置 ="关闭" and FileExist(A_LoopField)){
                        DispName := FormatMenuName(A_LoopField)
                        收藏夹序号++
                        菜单项名 := 带加速键的菜单名(DispName, 收藏夹序号)
                        Menu, do收藏夹, Add, %菜单项名%, Choice
                        if (是否加载图标 !="关闭")
                            Menu, do收藏夹, Icon, %菜单项名%, shell32.dll, 4
                    }
                }
            }
        }
    }

    ; ------------------ 设置 ------------------
    Gosub, 读取默认路径配置

    ;if (自动跳转到默认路径="关闭")
    ;Menu, 更多设置项, Add, 开启 自动跳默认路径, 开启自动跳默认路径
    ;if (自动跳转到默认路径="开启"){
    ;Menu, 更多设置项, Add, 自动跳默认路径, 关闭自动跳默认路径
    ;Menu, 更多设置项, Icon, 自动跳默认路径, shell32.dll, 145
    ;}

    ;【新增】设置子菜单里原本没有加速键的条目也编号；
    ; 末尾"设置(&D)/重启(&R)/退出(&E)"保持原有字母键，不重复加前缀
    设置序号 := 0
    if (历史路径设为默认路径="关闭"){
        设置序号++
        设置项1 := 带加速键的菜单名(T("menu.enable_recent_default"), 设置序号)
        Menu, 更多设置项, Add, %设置项1%, 开启历史路径设为默认
        if (自动跳转到默认路径="关闭")
            Menu, 更多设置项, Disable, %设置项1%
    }
    if (历史路径设为默认路径="开启"){
        设置序号++
        设置项2 := 带加速键的菜单名(T("menu.recent_default"), 设置序号)
        Menu, 更多设置项, Add, %设置项2%, 关闭历史路径设为默认
        Menu, 更多设置项, Icon, %设置项2%, shell32.dll, 145
        if (自动跳转到默认路径="关闭")
            Menu, 更多设置项, Disable, %设置项2%
    }

    设置序号++
    设置项3 := 带加速键的菜单名(T("menu.set_default"), 设置序号)
    设置序号++
    设置项4 := 带加速键的菜单名(T("menu.view_default"), 设置序号)
    Menu, 更多设置项, Add, %设置项3%, 设置默认路径
    Menu, 更多设置项, Add, %设置项4%, 查看默认路径
    if (自动跳转到默认路径="关闭") or (自动跳转到默认路径="开启" and 历史路径设为默认路径="开启"){
        Menu, 更多设置项, Disable, %设置项3%
        Menu, 更多设置项, Disable, %设置项4%
    }
    Menu, 更多设置项, Add
    设置序号++
    设置项5 := 带加速键的菜单名(T("menu.disable_app"), 设置序号)
    Menu, 更多设置项, Add, %设置项5%, 在该程序中禁用xiaoyao

    Menu, 更多设置项, Add
    Menu, 更多设置项, Add, % T("menu.settings"), 打开设置
    Menu, 更多设置项, Add, % T("menu.restart"), Menu_Reload
    Menu, 更多设置项, Add, % T("menu.exit"), Menu_Exit

    Menu ContextMenu, Add, % T("menu.settings_submenu"), :更多设置项
    if (是否加载图标 !="关闭")
        Menu ContextMenu, Icon,% T("menu.settings_submenu"), shell32.dll, 163
    ;------------------------------------------
    Menu ContextMenu, Add, % T("menu.close"), 关闭菜单
    if (是否加载图标 !="关闭")
        Menu ContextMenu, Icon,% T("menu.close"), shell32.dll, 28
    ;------------------------------------------
    Menu ContextMenu, UseErrorLevel
    Menu ContextMenu, Color, %菜单背景颜色%

    弹出位置X坐标2:= Calculate(字符坐标替换(弹出位置X坐标))
    弹出位置Y坐标2:= Calculate(字符坐标替换(弹出位置Y坐标))

    if (弹出位置X坐标2="" || 弹出位置X坐标2="ERROR")
        弹出位置X坐标2:=100
    if (弹出位置Y坐标2="" || 弹出位置Y坐标2="ERROR")
        弹出位置Y坐标2:=100

    ;高亮当前活动标签
    当前活动标签:=""
    Firstpath:=Trim(ExplorerPath "`n" DirectoryOpuspath "`n" TotalCommanderpath,"`n")
    Loop, parse, Firstpath, `n, `r
    {
        当前活动标签:=RegExReplace(A_LoopField, "^\((.*?)\)")
        当前活动标签:=RTrim(A_LoopField,"\")
        if FileExist(当前活动标签){
            ; 【修改】通过字典查找它的菜单名称，以支持高亮简称
            RenameTarget := (只显示文件夹名 = "开启" && MenuDisplayMap.HasKey(当前活动标签)) ? MenuDisplayMap[当前活动标签] : 当前活动标签
            Menu, ContextMenu, Rename, %RenameTarget% , (&A)%RenameTarget%
            Break
        }
    }

    if (弹出位置X坐标2="0" and 弹出位置Y坐标2="0")
        Menu ContextMenu, Show
    Else
        Menu ContextMenu, Show, %弹出位置X坐标2%,%弹出位置Y坐标2%

    Menu ContextMenu, Delete
    Menu 历史打开1, Delete
    if (显示此电脑子菜单="开启")
        Menu 此电脑子菜单, Delete
    if (DO的收藏夹="开启")
        Menu do收藏夹, Delete
    Menu 更多设置项, Delete

    全局性菜单:=""

    if (DO的收藏夹="开启")
        do收藏夹所有路径:=DirectoryOpusgetfa()
Return

ShowMenu2:
    全局性菜单:="开启"
    Gosub, ShowMenu
    Gosub,手动弹出计数
Return

ShowMenu1:
    Gosub, ShowMenu
    Gosub,手动弹出计数
Return
;-------------------------------------------------------------------
Choice:
    $FolderPath:=RegExReplace(A_ThisMenuItem, "^\((.*?)\)")

    ; 【新增】如果开启了精简显示，将短名称还原回真实的绝对路径
    global 只显示文件夹名, RealPathMap
    if (RealPathMap.HasKey($FolderPath)){
        $FolderPath := RealPathMap[$FolderPath]
    }

    if GetKeyState("shift"){
        Clipboard:=$FolderPath
        ttip(T("message.copied", "path", Clipboard),2000)
        Return
    }

    if GetKeyState("ctrl"){
        runtry($FolderPath,不存在时新建)
        Return
    }

    if (全局性菜单="开启"){
        if (全局性菜单项功能="直接打开"){
            runtry($FolderPath,不存在时新建)
        }Else{
            Clipboard:=$FolderPath
            ttip(T("message.copied", "path", Clipboard),2000)
        }
        Return
    }

    Gosub FeedExplorerOpenSave
    if  FileExist($FolderPath){
        写入文本到($FolderPath,A_ScriptDir "\ICO\历史跳转.ini",保留个数)
    }
    FileRead, 全局历史跳转, %A_ScriptDir%\ICO\历史跳转.ini
return
;-------------------------------------------------------------------
打开设置:
    Gosub, 设置可视化
return
;-------------------------------------------------------------------
一键跳转路径:
    Gosub,手动弹出计数
    $WinID := WinExist("A")
    $FolderPath := 获取最近文件管理器路径(给dc发送热键)

    if ($FolderPath="")
        return
    if  FileExist($FolderPath){
        写入文本到($FolderPath,A_ScriptDir "\ICO\历史跳转.ini",保留个数)
    }
    FileRead, 全局历史跳转, %A_ScriptDir%\ICO\历史跳转.ini
    Gosub FeedExplorerOpenSave
return
;-------------------------------------------------------------------
FeedExplorerOpenSave:
    另存为窗口id值:=$WinID
    跳转目标路径:=$FolderPath
    run,"%A_AhkPath%" "%A_ScriptDir%\辅助\常驻跟随窗口.ahk" -跳转事件 %另存为窗口id值% "%跳转目标路径%"
Return
;-------------------------------------------
关闭菜单:
Return
关于:
    Gui,guanyu:font, s10
    Gui,guanyu:Add, Edit,r9 w380,% T("app.about_body")
    Gui,guanyu:Show,,% T("app.about_title", "version", 软件版本号)
Return
;================ 一键在「经典 / 现代」界面之间切换 ================
切换界面风格:
    ; 兜底默认 = 现代：ini 里没有这一项时，认为当前就是现代，切换后得到经典
    IniRead, 当前界面风格, %A_ScriptDir%\个人配置.ini, 基础配置, 界面风格, 现代
    if (当前界面风格 = "现代"){
        IniWrite, 经典, %A_ScriptDir%\个人配置.ini,基础配置,界面风格
        ttip(T("message.classic_restart"), 2500)
    }Else{
        IniWrite, 现代, %A_ScriptDir%\个人配置.ini,基础配置,界面风格
        ttip(T("message.modern_restart"), 2500)
    }
    Gosub, Menu_Reload
return

Menu_Reload:
    Critical
    FileDelete, %A_Temp%\常驻窗口关闭记录.txt
    FileDelete, %A_Temp%\跳转默认打开记录.txt
    Run,%A_AhkPath% /force /restart "%A_ScriptFullPath%"
ExitApp
return
Menu_Suspend:
    Menu,tray,ToggleCheck,% T("menu.suspend")
    Suspend
return
Menu_Exit:
    FileDelete, %A_Temp%\常驻窗口关闭记录.txt
    FileDelete, %A_Temp%\跳转默认打开记录.txt
    ; 用户是真的要退出软件：清掉常驻窗口恢复记录，避免下次启动又把窗口冒出来
    FileDelete, %A_Temp%\XY_常驻恢复\*.txt
    FileDelete, %A_Temp%\XY_常驻恢复\重载中.mark
    run,%comSpec% /c taskkill /f /im XiaoYao_快速跳转.exe,,Hide
ExitApp
return

打开软件安装目录:
    runtry(A_ScriptDir)
return

;字符坐标替换------------------------------------------------------------------------------
字符坐标替换(str){
    hwnd := WinExist("A")
    WinGetPos, 父窗口X, 父窗口Y, 父窗口W, 父窗口H, A
    GetClientSize(hwnd, 父窗口W, 父窗口H)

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

RemoveToolTip:
    ToolTip
return

Label_AutoRun(Auto_Launch:="0"){
    RegDelete, HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run, 主程序
    RegRead, Auto_Launch_reg, HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run, XiaoYao_快速跳转
    Auto_Launch_reg := Auto_Launch_reg=A_ScriptDir "\XiaoYao_快速跳转.exe" ? 1 : 0
    If(Auto_Launch!=Auto_Launch_reg){
        Auto_Launch_reg:=Auto_Launch
        If(Auto_Launch){
            RegWrite, REG_SZ, HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run, XiaoYao_快速跳转, %A_ScriptDir%\XiaoYao_快速跳转.exe
        }Else{
            RegDelete, HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run, XiaoYao_快速跳转
        }
    }
}
设置可视化:
    run,"%A_AhkPath%" "%A_ScriptDir%\辅助\用户设置GUI.ahk"
Return

;==================================================================================================

打开常驻搜索窗口:
    if WinActive("常用路径跳转 ahk_class AutoHotkeyGUI ahk_exe XiaoYao_快速跳转.exe"){
        ControlFocus,Edit1,A
        return
    }
    获取窗口id:=WinExist("A")
    Gosub,手动弹出计数
    run,"%A_AhkPath%" "%A_ScriptDir%\辅助\常驻跟随窗口.ahk" -常驻窗口跟随 %获取窗口id%
    WinActivate,常用路径跳转%获取窗口id% ahk_class AutoHotkeyGUI
    ControlFocus,Edit1,常用路径跳转%获取窗口id% ahk_class AutoHotkeyGUI
return

打开常驻搜索窗口2:

    if WinActive("常用路径跳转 ahk_class AutoHotkeyGUI ahk_exe XiaoYao_快速跳转.exe"){
        ControlFocus,Edit1,A
        return
    }
    获取窗口id:=WinExist("A")
    Gosub,手动弹出计数
    run,"%A_AhkPath%" "%A_ScriptDir%\辅助\常驻跟随窗口.ahk" -常驻窗口跟随 %获取窗口id% 全局版
    WinActivate,常用路径跳转%获取窗口id% ahk_class AutoHotkeyGUI
    ControlFocus,Edit1,常用路径跳转%获取窗口id% ahk_class AutoHotkeyGUI
return

;【常驻窗口自动恢复·第 2 步】按记录把常驻跟随窗口重新拉起来。
;  场景：设置里点保存、托盘切换界面风格 → 主程序整体重启 → 刚打开着的「另存为/打开」
;  对话框旁边的常驻窗口被清掉，而对话框不会再次弹事件，所以必须由这里补开。
恢复常驻跟随窗口:
    常驻恢复_执行(A_ScriptDir "\辅助")
Return

检查窗口列表:
    ; === 新增：记录焦点切换轨迹，拦截从常驻窗口切回时的重复弹窗 ===
    WinGet, 当前焦点ID, ID, A
    if (当前焦点ID != "" && 当前焦点ID != 全局_上次焦点ID) {
        全局_上上次焦点ID := 全局_上次焦点ID
        全局_上次焦点ID := 当前焦点ID
    }

    ; 判断焦点是否刚刚从常驻跟随窗口转移过来
    WinGetClass, 来源类名, ahk_id %全局_上上次焦点ID%
    WinGetTitle, 来源标题, ahk_id %全局_上上次焦点ID%
    是否从常驻窗口切回 := (来源类名 = "AutoHotkeyGUI" && InStr(来源标题, "常用路径跳转")) ? 1 : 0
    ; ==============================================================

    for index, winTitle2 in windows2
    {
        if WinActive(winTitle2)
            Return
    }

    for index, winTitle in windows
    {
        if WinActive(winTitle){
            WinID2 := WinExist("A")
            DialogType := SmellsLikeAFileDialog(WinID2)
            if (WPS_IsSupportedProcess(WinID2) && (DialogType != "WPS"))
                Continue
            if (全局变量11="0"){
                自动跳转到文件管理器路径:=Var_Read("自动跳转到文件管理器路径","关闭","基础配置",A_ScriptDir "\个人配置.ini","否")
                给dc发送热键:=Var_Read("给dc发送热键","^+{F12}","基础配置",A_ScriptDir "\个人配置.ini","否")

                If (自动跳转到文件管理器路径 = "开启"){
                    FolderPath222 := 获取最近文件管理器路径(给dc发送热键)

                    if (FolderPath222 !=""){
                        Sleep, 100
                        DialogType := SmellsLikeAFileDialog(WinID2)
                        If DialogType{
                            run,"%A_AhkPath%" "%A_ScriptDir%\辅助\常驻跟随窗口.ahk" -跳转事件 %WinID2% "%FolderPath222%"
                            FileAppend,%WinID2%`n,%A_Temp%\跳转默认打开记录.txt
                            DialogType := ""
                        }
                    }
                }

                ; 【修改此行】加入拦截判断，确保不是从 GUI 切回来的
                if (自动弹出菜单="开启" && 是否从常驻窗口切回=0){
                    If (自动跳转到文件管理器路径 = "开启")
                        Sleep, 200
                    DialogType := SmellsLikeAFileDialog(WinID2)
                    If DialogType{
                        sleep, %延迟自动弹出时间%
                        Gosub, ShowMenu
                        Gosub,自动弹出菜单计数
                        DialogType := ""
                    }
                }

                WinWaitNotActive, ahk_id %WinID2%
            }
            global 全局变量11 :="1"
            Return
        }
    }
    if WinActive("ahk_class #32770"){
        WinID2 := WinExist("A")
        if (全局变量11="0"){

            自动跳转到文件管理器路径:=Var_Read("自动跳转到文件管理器路径","关闭","基础配置",A_ScriptDir "\个人配置.ini","否")
            给dc发送热键:=Var_Read("给dc发送热键","^+{F12}","基础配置",A_ScriptDir "\个人配置.ini","否")

            If (自动跳转到文件管理器路径 = "开启"){
                FolderPath222 := 获取最近文件管理器路径(给dc发送热键)

                if (FolderPath222 !=""){
                    Sleep, 100
                    DialogType := SmellsLikeAFileDialog(WinID2)
                    If DialogType{
                        run,"%A_AhkPath%" "%A_ScriptDir%\辅助\常驻跟随窗口.ahk" -跳转事件 %WinID2% "%FolderPath222%"
                        FileAppend,%WinID2%`n,%A_Temp%\跳转默认打开记录.txt
                        DialogType := ""
                    }
                }
            }

            ; 【修改此行】同样加入拦截判断
            if (自动弹出菜单="开启" && 是否从常驻窗口切回=0){
                If (自动跳转到文件管理器路径 = "开启")
                    Sleep, 200
                DialogType := SmellsLikeAFileDialog(WinID2)
                If DialogType{
                    sleep, %延迟自动弹出时间%
                    Gosub, ShowMenu
                    Gosub,自动弹出菜单计数
                    DialogType := ""
                }
            }
            WinWaitNotActive, ahk_id %WinID2%
        }
        全局变量11 :="1"
        Return
    }
    窗口列表123:="常用路径跳转 ahk_class AutoHotkeyGUI ahk_exe XiaoYao_快速跳转.exe`nahk_class #32770`n" . 常驻窗口窗口列表
    文件管理器窗口列表:="ahk_class i)^ATL: ahk_exe Q-Dir.*\.exe`nahk_class TTOTAL_CMD ahk_exe i)totalcmd.*\.exe`nahk_exe explorer.exe ahk_class CabinetWClass`nahk_class ThunderRT6FormDC ahk_exe XYplorer.exe`nahk_class TTOTAL_CMD ahk_exe doublecmd.exe`nahk_exe dopus.exe`nahk_class ArkeWindow ahk_exe arke.exe"
    result2 := CheckStringInFile(A_Temp "\跳转默认打开记录.txt",WinID2)

    if ((not 检测窗口列表的窗口是否激活(窗口列表123)) and (检测窗口列表的窗口是否激活(文件管理器窗口列表))) or (result2 = "" or result2 = "FILE_ERROR")
        全局变量11 :="0"
return

自动弹出菜单计数:
    if not FileExist(A_ScriptDir "\个人配置.ini")
        FileCopy,%A_ScriptDir%\ICO\默认.ini, %A_ScriptDir%\个人配置.ini
    自动弹出菜单计数++
    IniWrite, %自动弹出菜单计数%, %A_ScriptDir%\个人配置.ini,基础配置,自动弹出菜单计数
Return

手动弹出计数:
    if not FileExist(A_ScriptDir "\个人配置.ini")
        FileCopy,%A_ScriptDir%\ICO\默认.ini, %A_ScriptDir%\个人配置.ini
    手动弹出计数++
    IniWrite, %手动弹出计数%, %A_ScriptDir%\个人配置.ini,基础配置,手动弹出计数
Return

开启自动跳默认路径:
    IniWrite, 开启, %A_ScriptDir%\个人配置.ini,基础配置,自动跳转到默认路径
    if (默认路径="" || 默认路径="ERROR" || !FileExist(默认路径)){
        gosub,设置默认路径
    }
return
关闭自动跳默认路径:
    IniWrite, 关闭, %A_ScriptDir%\个人配置.ini,基础配置,自动跳转到默认路径
return
开启历史路径设为默认:
    IniWrite, 开启, %A_ScriptDir%\个人配置.ini,基础配置,历史路径设为默认路径
return
关闭历史路径设为默认:
    IniWrite, 关闭, %A_ScriptDir%\个人配置.ini,基础配置,历史路径设为默认路径
return
查看默认路径:
    ttip(T("message.current_default", "path", 默认路径), 3000)
return

设置默认路径:
    run,"%A_AhkPath%" "%A_ScriptDir%\辅助\设置默认路径.ahk"
return

读取默认路径配置:
    自动跳转到默认路径:=Var_Read("自动跳转到默认路径","关闭","基础配置",A_ScriptDir "\个人配置.ini","是")
    历史路径设为默认路径:=Var_Read("历史路径设为默认路径","关闭","基础配置",A_ScriptDir "\个人配置.ini","是")
    默认路径:=ReplaceVars(Var_Read("默认路径","","基础配置",A_ScriptDir "\个人配置.ini","是"))
return

WinActiveList(窗口列表1111){
    excludedProcesses := StrSplit(窗口列表1111, "`,")
    for index, process in excludedProcesses {
        if WinActive("ahk_exe " process)
            return false
    }

    窗口列表2222:=processList "`n" processList2
    SetTitleMatchMode, 2
    excludedProcesses2 := StrSplit(窗口列表2222, "`n")
    for index, process in excludedProcesses2 {
        if WinActive(process){
            return false
        }
    }
    return true
}

WinActiveList2(窗口列表1111){
    屏蔽程序:=""
    窗口列表2222:=processList "`n" processList2
    excludedProcesses := StrSplit(窗口列表1111, "`,")
    for index, process in excludedProcesses {
        if WinActive("ahk_exe " process)
            屏蔽程序:="是"
        Break
    }

    if (屏蔽程序 !="是"){
        SetTitleMatchMode, 2
        excludedProcesses2 := StrSplit(窗口列表2222, "`n")
        for index, process in excludedProcesses2 {
            if (hwnd := WinActive(process)) {
                if (WinExist("ahk_class Qt5QWindowIcon ahk_id " hwnd) && WPS_IsSupportedProcess(hwnd))
                    return WPS_IsFileDialog(hwnd)
                return true
            }
        }
    }
    return false
}

#if WinActiveList(屏蔽xiaoyao程序列表)

#if

#if WinActiveList2(屏蔽xiaoyao程序列表)

#if

在该程序中禁用xiaoyao:
    WinGet, WinExe22, ProcessName, ahk_id %$WinID%
    NewList2 := RemoveDuplicateLines(屏蔽xiaoyao程序列表 "`," WinExe22,jiangeci:="`,")
    IniWrite, %NewList2%, %A_ScriptDir%\个人配置.ini,基础配置,屏蔽xiaoyao程序列表
    run,"%A_ScriptDir%\XiaoYao_快速跳转.exe" "%A_ScriptDir%\主程序.ahk"
return

Label_AdminLaunch:
    管理员启动:=Var_Read("管理员启动","开启","基础配置",A_ScriptDir "\个人配置.ini","是")
    if (!A_IsAdmin && 管理员启动="开启")
    {
        try
        {
            if A_IsCompiled
                Run *RunAs "%A_ScriptFullPath%" /restart
            else
                Run *RunAs "%A_AhkPath%" /restart "%A_ScriptFullPath%"
        }catch{
            MsgBox, 1,, % T("message.admin_failed")
            IfMsgBox OK
            {
                if A_IsCompiled
                    Run "%A_ScriptFullPath%" /restart
                else
                    Run "%A_AhkPath%" /restart "%A_ScriptFullPath%"
            }
        }
        ExitApp
    }
return

;-------------------------------------------------------------------
;【新增】菜单加速键分配 -------------------------------------------------
; Windows 菜单的加速键按「每个弹出菜单」独立生效，子菜单与父菜单用相同的数字
; 也不会串（已实测）。所以每个子菜单都从 1 开始编号：1-9 → 0 → A-Z。
; 排除键用于避开同一菜单里已经被固定占用的字母（如主菜单的 T/M/P/H/S/C 等）。
; 注意：这里刻意不用 Loop，避免污染调用方解析循环里的 A_Index / A_LoopField。
菜单加速键前缀(序号, 排除键:="") {
    static 键表 := "1234567890ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    if (序号 < 1)
        序号 := 1
    if (排除键 = "")
        return (序号 <= StrLen(键表)) ? "(&" SubStr(键表, 序号, 1) ")" : "(" 序号 ")"

    计数 := 0
    位置 := 0
    表长 := StrLen(键表)
    While (位置 < 表长)
    {
        位置++
        字符 := SubStr(键表, 位置, 1)
        if InStr(排除键, 字符)
            Continue
        计数++
        if (计数 = 序号)
            return "(&" 字符 ")"
    }
    return "(" 序号 ")"   ; 键位用尽：只给编号，不再占用加速键（Choice 仍会剥掉这个前缀）
}

; 已经自带 & 的条目（如"设置(&D)"）原样返回，避免一个条目出现两个加速键
带加速键的菜单名(名称, 序号, 排除键:="") {
    if InStr(名称, "&")
        return 名称
    return 菜单加速键前缀(序号, 排除键) 名称
}

;-------------------------------------------------------------------
; 【新增】处理路径精简及同名计数的专门函数
FormatMenuName(FullPath, CustomAlias:="") {
    global 只显示文件夹名, MenuDisplayMap, FolderNameCount, RealPathMap
    FullPath := RTrim(FullPath, "\")
    if (FullPath = "")
        return " " ; 返回空格避免 AHK Menu 崩溃

    ; 【新增】如果有自定义名称，强制映射并直接返回
    if (CustomAlias != "") {
        MenuDisplayMap[FullPath] := CustomAlias
        RealPathMap[CustomAlias] := FullPath
        return CustomAlias
    }

    if (只显示文件夹名 != "开启")
        return FullPath

    ; 如果已经映射过，直接返回缓存显示名（防止重复递增同名序号）
    if MenuDisplayMap.HasKey(FullPath)
        return MenuDisplayMap[FullPath]

    ; 提取文件夹名称
    RegExMatch(FullPath, "([^\\/]+)$", FolderName)
    if (FolderName = "")
        FolderName := FullPath

    ; 处理同名后缀逻辑
    if !FolderNameCount.HasKey(FolderName) {
        FolderNameCount[FolderName] := 1
        DisplayName := FolderName
    } else {
        FolderNameCount[FolderName]++
        DisplayName := FolderName . "[同名" . (FolderNameCount[FolderName] - 1) . "]"
    }

    ; 记录双向映射：绝对路径 -> 显示名称，显示名称 -> 绝对路径
    MenuDisplayMap[FullPath] := DisplayName
    RealPathMap[DisplayName] := FullPath

    return DisplayName
}

;-------------------------------------------------------------------
;【新增】重新读取常用路径配置（启动时 + 每次弹菜单前调用）
; 常驻窗口/设置界面修改 个人配置.ini 后，这里保证主菜单无需重启就能拿到最新内容
重新读取常用路径配置:
    自定义常用路径2 := Var_Read("","","常用路径",A_ScriptDir "\个人配置.ini","是")
    自定义常用路径2 := ReplaceVars(自定义常用路径2)
    if (替换双斜杠单反斜杠双引号="开启")
        自定义常用路径2 := RegExReplace(StrReplace(自定义常用路径2, """", ""), "\\\\|/", "\")

    loop 5
    {
        常用路径开关%A_Index% := Var_Read("常用路径开关" A_Index,"0","基础配置",A_ScriptDir "\个人配置.ini","是")
        if (常用路径开关%A_Index%="1"){
            常用路径名称%A_Index% := Var_Read("常用路径名称" A_Index,"常用" A_Index,"基础配置",A_ScriptDir "\个人配置.ini","是")
            常用路径%A_Index% := ReplaceVars(Var_Read("","","常用路径" A_Index,A_ScriptDir "\个人配置.ini","是"))
            if (替换双斜杠单反斜杠双引号="开启")
                常用路径%A_Index% := RegExReplace(StrReplace(常用路径%A_Index%, """", ""), "\\\\|/", "\")
        }Else{
            常用路径名称%A_Index% := ""
            常用路径%A_Index% := ""
        }
    }
Return

;-------------------------------------------------------------------
添加到常用路径:
    if InStr("`n" 自定义常用路径2 "`n", "`n" 当前活动标签 "`n") {
        ttip(T("message.already_favorite"))
        return
    }
    ConfigFile := A_ScriptDir "\个人配置.ini"
    FileRead, ConfigContent, %ConfigFile%
    if InStr(ConfigContent, "[常用路径]") {
        ConfigContent := RegExReplace(ConfigContent, "(\[常用路径\])", "$1`n" 当前活动标签, , 1)
        FileDelete, %ConfigFile%
        FileEncoding, UTF-16
        FileAppend, %ConfigContent%, %ConfigFile%
    } else {
        ; 原写法用了未定义变量 %NewPath%，且未设置 UTF-16 编码会写坏配置文件
        IniWrite, %当前活动标签%, %ConfigFile%, 常用路径
    }

    自定义常用路径2 := 当前活动标签 "`n" 自定义常用路径2
    ttip(T("message.favorite_added", "path", 当前活动标签), 2000)
return
;-------------------------------------------------------------------
