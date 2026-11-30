#SingleInstance,Off ;关闭自带互斥功能
#NoTrayIcon ;~不显示托盘图标
#Persistent ;~让脚本持久运行
#Include %A_ScriptDir%\公用函数.ahk
#Include %A_ScriptDir%\语言包.ahk

FileAppend,%A_ScriptHwnd%`n,%A_Temp%\后台隐藏运行脚本记录.txt
窗口标题名:="XiaoYao_快速跳转v4.6.7"
SplitPath, A_ScriptDir,, 软件配置路径
I18n_Init(软件配置路径)
;软件配置路径:="D:\RunAny\PortableSoft\XiaoYao_快速跳转\XiaoYao_快速跳转"

;避免重复打开
if (Single("456")) {  ;独一无二的字符串用于识别脚本,或者称为指纹?
    WinActivate, %窗口标题名% ahk_class AutoHotkeyGUI
    if not WinExist(窗口标题名 " ahk_class AutoHotkeyGUI")
        WinKill, %窗口标题名% ahk_class AutoHotkeyGUI
    Else
        ExitApp
}
Single("456")

Gosub, 读取配置
Gosub, 设置可视化

Return

读取配置:
    if not FileExist(软件配置路径 "\个人配置.ini")
        FileCopy,%软件配置路径%\ICO\默认.ini, %软件配置路径%\个人配置.ini

    if FileExist(软件配置路径 "\个人配置.ini"){
        热键:=Var_Read("热键","","基础配置",软件配置路径 "\个人配置.ini","否")
        自动弹出菜单:=Var_Read("自动弹出菜单","关闭","基础配置",软件配置路径 "\个人配置.ini","是")
        菜单背景颜色:=Var_Read("菜单背景颜色","","基础配置",软件配置路径 "\个人配置.ini","是")
        延迟自动弹出时间:=Var_Read("延迟自动弹出时间","100","基础配置",软件配置路径 "\个人配置.ini","是")

        自定义常用路径2:=Var_Read("","","常用路径",软件配置路径 "\个人配置.ini","是")
        自定义常用路径2:=ReplaceVars(自定义常用路径2)

        替换双斜杠单反斜杠双引号:=Var_Read("替换双斜杠单反斜杠双引号","关闭","基础配置",软件配置路径 "\个人配置.ini","是")
        DirectoryOpus全标签路径:=Var_Read("DirectoryOpus全标签路径","开启","基础配置",软件配置路径 "\个人配置.ini","是")
        弹出位置X坐标:=Var_Read("弹出位置X坐标","","基础配置",软件配置路径 "\个人配置.ini","是")
        弹出位置Y坐标:=Var_Read("弹出位置Y坐标","","基础配置",软件配置路径 "\个人配置.ini","是")

        一键跳转热键:=Var_Read("一键跳转热键","","基础配置",软件配置路径 "\个人配置.ini","否")
        跳转方式:=Var_Read("跳转方式","1","基础配置",软件配置路径 "\个人配置.ini","是")
        自动按修改时间排序:=Var_Read("自动按修改时间排序","关闭","基础配置",软件配置路径 "\个人配置.ini","否")
        修改时间排序方向:=Var_Read("修改时间排序方向","降序","基础配置",软件配置路径 "\个人配置.ini","否")
        保留个数:=Var_Read("历史跳转保留数","5","基础配置",软件配置路径 "\个人配置.ini","是")
        开机自启:=Var_Read("开机自启","关闭","基础配置",软件配置路径 "\个人配置.ini","是")

        DO的收藏夹:=Var_Read("DO的收藏夹","开启","基础配置",软件配置路径 "\个人配置.ini","是")

        自动弹出常驻窗口:=Var_Read("自动弹出常驻窗口","开启","基础配置",软件配置路径 "\个人配置.ini","是")
        常驻搜索窗口呼出热键:=Var_Read("常驻搜索窗口呼出热键","","基础配置",软件配置路径 "\个人配置.ini","否")
        窗口初始坐标x:=Var_Read("窗口初始坐标x","父窗口X + 父窗口W","基础配置",软件配置路径 "\个人配置.ini","是")
        窗口初始坐标y:=Var_Read("窗口初始坐标y","父窗口Y + 20","基础配置",软件配置路径 "\个人配置.ini","是")
        窗口初始宽度:=Var_Read("窗口初始宽度","300","基础配置",软件配置路径 "\个人配置.ini","是")
        窗口初始高度:=Var_Read("窗口初始高度","360","基础配置",软件配置路径 "\个人配置.ini","是")
        窗口背景颜色:=Var_Read("窗口背景颜色","","基础配置",软件配置路径 "\个人配置.ini","是")
        窗口字体颜色:=Var_Read("窗口字体颜色","","基础配置",软件配置路径 "\个人配置.ini","是")
        窗口字体名称:=Var_Read("窗口字体名称","","基础配置",软件配置路径 "\个人配置.ini","是")
        窗口字体大小:=Var_Read("窗口字体大小","9","基础配置",软件配置路径 "\个人配置.ini","是")
        窗口透明度:=Var_Read("窗口透明度","245","基础配置",软件配置路径 "\个人配置.ini","是")
        失效路径显示设置:=Var_Read("失效路径显示设置","开启","基础配置",软件配置路径 "\个人配置.ini","是")
        文件夹名显示在前:=Var_Read("文件夹名显示在前","关闭","基础配置",软件配置路径 "\个人配置.ini","是")
        菜单全局热键:=Var_Read("菜单全局热键","","基础配置",软件配置路径 "\个人配置.ini","否")
        常驻窗口全局热键:=Var_Read("常驻窗口全局热键","","基础配置",软件配置路径 "\个人配置.ini","否")
        全局性菜单项功能:=Var_Read("全局性菜单项功能","复制到剪切板","基础配置",软件配置路径 "\个人配置.ini","是")
        初始文本框内容:=Var_Read("初始文本框内容","当前打开","基础配置",软件配置路径 "\个人配置.ini","是")
        是否加载图标:=Var_Read("是否加载图标","开启","基础配置",软件配置路径 "\个人配置.ini","是")
        给dc发送热键:=Var_Read("给dc发送热键","^+{F12}","基础配置",软件配置路径 "\个人配置.ini","是")
        常用路径最多显示数量:=Var_Read("常用路径最多显示数量","9","基础配置",软件配置路径 "\个人配置.ini","是")
        自动跳转到文件管理器路径:=Var_Read("自动跳转到文件管理器路径","关闭","基础配置",软件配置路径 "\个人配置.ini","是")
        隐藏标题栏:=Var_Read("隐藏标题栏","关闭","基础配置",软件配置路径 "\个人配置.ini","否")
        ; 最后一位参数=「是否删除默认项」。这里必须是 否：
        ; Var_Read 的那套机制会把「值等于默认值」的键从 ini 里删掉，界面风格一旦被删，
        ; 配置文件里就看不到它了，用户改 ini 也找不到地方，容易误以为被重置。
        ; 界面风格是显式配置项，让它一直留在 ini 里。
        界面风格:=Var_Read("界面风格","现代","基础配置",软件配置路径 "\个人配置.ini","否")

        ; 【新增读取】只显示文件夹名配置
        只显示文件夹名:=Var_Read("只显示文件夹名","关闭","基础配置",软件配置路径 "\个人配置.ini","是")

        ; 【新增读取】显示此电脑子菜单配置
        显示此电脑子菜单:=Var_Read("显示此电脑子菜单","开启","基础配置",软件配置路径 "\个人配置.ini","是")

        默认常驻窗口窗口列表:="
(
选择解压路径 ahk_class #32770 ahk_exe Bandizip.exe
选择 ahk_class #32770 ahk_exe Bandizip.exe
解压路径和选项 ahk_class #32770 ahk_exe WinRAR.exe
选择目标文件夹 ahk_class #32770 ahk_exe dopus.exe
)"
        常驻窗口窗口列表:=Var_Read("",默认常驻窗口窗口列表,"窗口列表1",软件配置路径 "\个人配置.ini","是")
        屏蔽xiaoyao程序列表:=Var_Read("屏蔽xiaoyao程序列表","War3.exe,dota2.exe,League of Legends.exe","基础配置",软件配置路径 "\个人配置.ini","是")
        屏蔽xiaoyao窗口列表:=Var_Read("","ahk_exe IDMan.exe","窗口列表2",软件配置路径 "\个人配置.ini","是")
        深浅主题切换:=Var_Read("深浅主题切换","跟随系统","基础配置",软件配置路径 "\个人配置.ini","是")

        名称列最大宽度:=Var_Read("名称列最大宽度","200","基础配置",软件配置路径 "\个人配置.ini","是")
        隐藏软件托盘图标:=Var_Read("隐藏软件托盘图标","关闭","基础配置",软件配置路径 "\个人配置.ini","是")
        手动弹出计数:=Var_Read("手动弹出计数","0","基础配置",软件配置路径 "\个人配置.ini","是")
        自动弹出菜单计数:=Var_Read("自动弹出菜单计数","0","基础配置",软件配置路径 "\个人配置.ini","是")
        自动弹出常驻窗口次数:=Var_Read("自动弹出常驻窗口次数","0","基础配置",软件配置路径 "\个人配置.ini","是")

        自动跳转到默认路径:=Var_Read("自动跳转到默认路径","关闭","基础配置",软件配置路径 "\个人配置.ini","是")
        历史路径设为默认路径:=Var_Read("历史路径设为默认路径","关闭","基础配置",软件配置路径 "\个人配置.ini","是")
        默认路径:=ReplaceVars(Var_Read("默认路径","","基础配置",软件配置路径 "\个人配置.ini","是"))
        管理员启动:=Var_Read("管理员启动","开启","基础配置",软件配置路径 "\个人配置.ini","是")

        自定义_当前打开:=Var_Read("自定义_当前打开","1","基础配置",软件配置路径 "\个人配置.ini","是")
        自定义_常用路径:=Var_Read("自定义_常用路径","1","基础配置",软件配置路径 "\个人配置.ini","是")
        自定义_历史打开:=Var_Read("自定义_历史打开","1","基础配置",软件配置路径 "\个人配置.ini","是")
        自定义_全部路径:=Var_Read("自定义_全部路径","1","基础配置",软件配置路径 "\个人配置.ini","是")
        自定义_do收藏夹:=Var_Read("自定义_do收藏夹","1","基础配置",软件配置路径 "\个人配置.ini","是")
        自定义_粘贴:=Var_Read("自定义_粘贴","1","基础配置",软件配置路径 "\个人配置.ini","是")
        自定义_更多:=Var_Read("自定义_更多","1","基础配置",软件配置路径 "\个人配置.ini","是")

        自定义_当前打开_文本 :=Var_Read("自定义_当前打开_文本","当前","基础配置",软件配置路径 "\个人配置.ini","是")
        自定义_常用路径_文本 :=Var_Read("自定义_常用路径_文本","常用","基础配置",软件配置路径 "\个人配置.ini","是")
        自定义_历史打开_文本 :=Var_Read("自定义_历史打开_文本","历史","基础配置",软件配置路径 "\个人配置.ini","是")
        自定义_全部路径_文本 :=Var_Read("自定义_全部路径_文本","全部","基础配置",软件配置路径 "\个人配置.ini","是")
        自定义_do收藏夹_文本 :=Var_Read("自定义_do收藏夹_文本","dopus","基础配置",软件配置路径 "\个人配置.ini","是")
        自定义_粘贴_文本 :=Var_Read("自定义_粘贴_文本","粘贴","基础配置",软件配置路径 "\个人配置.ini","是")
        自定义_更多_文本 :=Var_Read("自定义_更多_文本","更多","基础配置",软件配置路径 "\个人配置.ini","是")

        单击运行跳转:=Var_Read("单击运行跳转","关闭","基础配置",软件配置路径 "\个人配置.ini","是")
        ev排除列表:=Var_Read("ev排除列表","!C:\Windows* !?:\$RECYCLE.BIN* !?:\Users\*\AppData\Local\Temp\* !?:\Users\*\AppData\Roaming\*","基础配置",软件配置路径 "\个人配置.ini","是")
        返回的最多结果次数:=Var_Read("返回的最多结果次数","150","基础配置",软件配置路径 "\个人配置.ini","是")
        启用ev进行搜索:=Var_Read("启用ev进行搜索","开启","基础配置",软件配置路径 "\个人配置.ini","是")
        搜索延迟:=Var_Read("搜索延迟","50","基础配置",软件配置路径 "\个人配置.ini","是")

        悬停提示状态:=Var_Read("悬停提示状态","1","基础配置",软件配置路径 "\个人配置.ini","是")
        延迟悬停显示:=Var_Read("延迟悬停显示","300","基础配置",软件配置路径 "\个人配置.ini","是")
        不存在时新建:=Var_Read("不存在时新建","关闭","基础配置",软件配置路径 "\个人配置.ini","是")
    }
Return

设置可视化:

    Auto_Launch:=开机自启
    Auto_Launch:= Auto_Launch="关闭"?0:1

    自动弹出:=自动弹出菜单
    自动弹出:= 自动弹出="关闭"?0:1

    ; 【新增初始化转换】
    只显示文件夹名:= 只显示文件夹名="关闭"?0:1

    ; 【新增显示此电脑子菜单初始化转换】
    显示此电脑子菜单:= 显示此电脑子菜单="关闭"?0:1

    ;自动弹出常驻窗口:=自动弹出常驻窗口
    自动弹出常驻窗口:= 自动弹出常驻窗口="关闭"?0:1

    隐藏软件托盘图标:= 隐藏软件托盘图标="关闭"?0:1

    文件夹名显示在前:= 文件夹名显示在前="关闭"?0:1

    是否加载图标:= 是否加载图标="关闭"?0:1

    全局性菜单项功能:= 全局性菜单项功能="直接打开"?0:1

    自动跳转到默认路径:= 自动跳转到默认路径="关闭"?0:1
    历史路径设为默认路径:= 历史路径设为默认路径="关闭"?0:1

    失效路径显示设置:= 失效路径显示设置="关闭"?0:1

    自动跳转到文件管理器路径:= 自动跳转到文件管理器路径="关闭"?0:1
    隐藏标题栏:= 隐藏标题栏="关闭"?0:1

    替换双斜杠单反斜杠双引号:= 替换双斜杠单反斜杠双引号="关闭"?0:1

    管理员启动:= 管理员启动="关闭"?0:1
    启用ev进行搜索:= 启用ev进行搜索="关闭"?0:1

    DO全标签:=DirectoryOpus全标签路径
    DO全标签:= DO全标签="关闭"?0:1
    跳转方式1:=跳转方式
    跳转方式1 := 跳转方式1="1"?0:跳转方式1="2"?1:跳转方式1="3"?2:跳转方式1="4"?3:跳转方式1="5"?4:3
    自动按修改时间排序:= 自动按修改时间排序="关闭"?0:1
    修改时间排序方向1:= 修改时间排序方向="升序"?1:0
    自动弹出时间:=延迟自动弹出时间
    X坐标:=弹出位置X坐标
    Y坐标:=弹出位置Y坐标
    历史打开数量:=保留个数
    菜单颜色:=菜单背景颜色
    热键1:=热键
    热键2:=一键跳转热键

    深浅主题切换1:=深浅主题切换
    深浅主题切换1 := 深浅主题切换1="跟随系统"?0:深浅主题切换1="浅色"?1:深浅主题切换1="深色"?2:1

    单击运行跳转:= 单击运行跳转="关闭"?0:1
    不存在时新建:= 不存在时新建="关闭"?0:1

    IniRead, 自定义常用路径2, %软件配置路径%\个人配置.ini,常用路径
    常用路径1:=自定义常用路径2

    DO收藏夹1:=DO的收藏夹
    DO收藏夹1:= DO收藏夹1="关闭"?0:1

    OnOffState := T("settings.off") "|" T("settings.on")
    OnOffState2 := T("settings.open_direct") "|" T("settings.copy")
    SettingsSwitch := ["关闭", "开启"]
    SettingsActions := ["直接打开", "复制到剪切板"]
    SettingsStyles := ["现代", "经典"]
    SettingsThemes := ["跟随系统", "浅色", "深色"]
    SettingsDirections := ["降序", "升序"]
    SettingsLocaleChoice := I18n_Choices(软件配置路径, SettingsLocales, SettingsLocaleNames)
    SettingsPresets := ["当前打开", "常用路径", "历史打开", "全部路径", "do收藏夹"]
    SettingsPresetLabels := [T("settings.preset_open"), T("settings.preset_fav"), T("settings.preset_history"), T("settings.preset_all"), T("settings.preset_dopus")]
    SettingsPresetList := SettingsPresetLabels[1] "|" SettingsPresetLabels[2] "|" SettingsPresetLabels[3] "|" SettingsPresetLabels[4] "|" SettingsPresetLabels[5]
    Gui_width_55 := I18n_Language() = "zh-CN" ? 610 : 700
    tab_width_55 := Gui_width_55-20
    group_width_55 := tab_width_55-20
    group_list_width_55 := group_width_55-20
    half_group_width := (group_width_55-10)//2
    right_panel_x := 40+half_group_width
    left_field_x := 155
    right_field_x := right_panel_x+110
    favorite_docs_x := group_width_55-46
    favorite_add_x := favorite_docs_x-119
    window_add_x := group_width_55-70
    action_x := (Gui_width_55-415)//2
    text_width := 110
    left_margin := 10

    Gui, 55:Destroy

    Gui, 55:Default
    Gui, 55:+HwndGui_winID
    FileAppend,%Gui_winID%`n,%A_Temp%\后台隐藏运行脚本记录.txt

    Gui,55:Add, Tab3, x0 w%Gui_width_55%, % T("settings.tab_general") "|" T("settings.tab_follow") "|" T("settings.tab_everything") "|" T("settings.tab_windows") "|" T("settings.tab_advanced") "|" T("settings.tab_about")

    Gui, 55:Margin, 20, 20
    Gui, 55:Font, W400, Microsoft YaHei

    Gui,55:Tab,1

    Gui, 55:Add, Text, xm+%left_margin% yp+55 cred, % T("settings.startup")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% AltSubmit vAuto_Launch, %OnOffState%
    GuiControl, Choose, Auto_Launch,% Auto_Launch+1

    Gui, 55:Add, Text, x+12 yp+2 cred, % T("settings.admin")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% AltSubmit v管理员启动, %OnOffState%
    GuiControl, Choose, 管理员启动, % 管理员启动+1

    Gui, 55:Add, Text, x+12 yp+2, % T("settings.language")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% AltSubmit vSettingsLocaleIndex, %SettingsLocaleNames%
    GuiControl, Choose, SettingsLocaleIndex, %SettingsLocaleChoice%

    Gui, 55:Add, GroupBox, xm y+10 w%group_width_55% h93, % T("settings.menu_hotkeys")
    Gui, 55:Add, Text, xm+%left_margin% yp+25, % T("settings.menu_show")
    Gui, 55:Add, Hotkey, x+5 yp+2 w%text_width% v热键1, %热键1%
    Gui, 55:Add, Text, x+65 yp-2, % T("settings.jump")
    Gui, 55:Add, Hotkey, x+5 yp+2 w%text_width% v热键2, %热键2%

    Gui, 55:Add, Text, xm+%left_margin% yp+35, % T("settings.menu_global")
    Gui, 55:Add, Hotkey, x+10 yp+2 w%text_width% v菜单全局热键, %菜单全局热键%

    Gui, 55:Add, GroupBox, xm y+10 w%group_width_55% h210, % T("settings.menu_options")

    Gui, 55:Add, Text, xm+%left_margin% yp+25, % T("settings.menu_delay")
    Gui, 55:Add, Edit, x+5 yp-2 w60 h25 v自动弹出时间, %自动弹出时间%
    Gui, 55:Add, Text, x+10 yp+2, % T("settings.ms")

    Gui, 55:Add, Text, x+58 yp+2, % T("settings.fav_limit")
    Gui, 55:Add, Edit, x+5 yp-2 w60 h25 v常用路径最多显示数量, %常用路径最多显示数量%
    Gui, 55:Add, Text, xm+%left_margin% yp+40, % T("settings.menu_color")
    Gui, 55:Add, Edit, x+5 yp-2 w60 h25 v菜单颜色, %菜单颜色%

    Gui, 55:Add, Text, x+45 yp+2, % T("settings.menu_x")
    Gui, 55:Add, Edit, x+5 yp-2 w60 h25 vX坐标, %X坐标%
    Gui, 55:Add, Text, x+5 yp, % T("settings.menu_y")
    Gui, 55:Add, Edit, x+5 yp-2 w60 h25 vY坐标, %Y坐标%

    Gui, 55:Add, Text, xm+%left_margin% yp+40, % T("settings.menu_auto")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% AltSubmit v自动弹出, %OnOffState%
    GuiControl, Choose, 自动弹出, % 自动弹出+1

    ; 【新增排版】放置在自动弹出菜单的右侧
    Gui, 55:Add, Text, x+10 yp+2, % T("settings.folder_only")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% AltSubmit v只显示文件夹名, %OnOffState%
    GuiControl, Choose, 只显示文件夹名, % 只显示文件夹名+1

    Gui, 55:Add, Text, xm+%left_margin% yp+40, % T("settings.icons")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% AltSubmit v是否加载图标, %OnOffState%
    GuiControl, Choose, 是否加载图标,% 是否加载图标+1

    ; 【新增排版】放置在是否加载图标的右侧
    Gui, 55:Add, Text, x+10 yp+2, % T("settings.this_pc")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% AltSubmit v显示此电脑子菜单, %OnOffState%
    GuiControl, Choose, 显示此电脑子菜单, % 显示此电脑子菜单+1

    Gui, 55:Add, GroupBox, xm y+50 w%group_width_55% h190, % T("settings.favorites")
    Gui, 55:Add, Button, x%favorite_add_x% yp-5 w108 g添加子分类, % T("settings.add_category")
    Gui, 55:Add, Text,Cblue x%favorite_docs_x% yp+5 w86 g打开使用文档, % T("settings.path_syntax")

    Gui, 55:Add, Edit, xm+%left_margin% yp+27 w%group_list_width_55% r8 HScroll -Wrap v常用路径1, %常用路径1%

    Gui, 55:Add, Button, Default w85 x%action_x% y620 G设置ok, % T("settings.ok")
    Gui, 55:Add, Button, w85 x+15 yp G取消ok, % T("settings.cancel")
    Gui, 55:Add, Button, w110 x+15 yp G重置ok, % T("settings.reset")
    Gui, 55:Add, Text, Cblue x+20 yp+5  G打开设置2, % T("settings.config")
    ;-------------------------------------------------------------------------
    Gui,55:Tab,2
    距离最左边的长度:="10"
    距离最上边的长度:="40"

    ;第一排
    Gui, 55:Add, Text, xm+%距离最左边的长度% ym+%距离最上边的长度% cred, % T("settings.follow_auto")
    Gui, 55:Add, DropDownList, x+5 ym+%距离最上边的长度% w%text_width% AltSubmit v自动弹出常驻窗口, %OnOffState%
    GuiControl, Choose, 自动弹出常驻窗口,% 自动弹出常驻窗口+1

    Gui, 55:Add, Text, x+20 yp+2 cred, % T("settings.folder_first")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% AltSubmit v文件夹名显示在前, %OnOffState%
    GuiControl, Choose, 文件夹名显示在前, % 文件夹名显示在前+1

    ;第二排
    Gui, 55:Add, GroupBox, xm y+10 w%group_width_55% h93, % T("settings.follow_hotkeys")
    Gui, 55:Add, Text, xm+%left_margin% yp+25, % T("settings.follow_show")
    Gui, 55:Add, Hotkey, x+5 yp+2 w%text_width% v常驻搜索窗口呼出热键2, %常驻搜索窗口呼出热键%
    Gui, 55:Add, Text, xm+%left_margin% yp+35, % T("settings.follow_global")
    Gui, 55:Add, Hotkey, x+5 yp+2 w%text_width% v常驻窗口全局热键, %常驻窗口全局热键%

    ;第三排
    Gui, 55:Add, GroupBox, xm y+10 w%group_width_55% h120, % T("settings.position")

    Gui, 55:Add, Text, xm+%left_margin% yp+25, % T("settings.tokens")

    Gui, 55:Add, Text, xm+%left_margin% yp+30, % T("settings.initial_x")
    Gui, 55:Add, Edit, x+5 yp-2 w200 h25 v窗口初始坐标x2, %窗口初始坐标x%

    Gui, 55:Add, Text, xm+%left_margin% yp+30, % T("settings.initial_y")
    Gui, 55:Add, Edit, x+5 yp-2 w200 h25 v窗口初始坐标y2, %窗口初始坐标y%

    Gui, 55:Add, GroupBox, xm y+20 w%half_group_width% h285, % T("settings.more")
    Gui, 55:Add, GroupBox, x+10 yp w%half_group_width% h285, % T("settings.buttons")

    Gui, 55:Add, Text, xm+%left_margin% yp+25, % T("settings.width")
    Gui, 55:Add, Edit, x%left_field_x% yp-2 w120 h25 v窗口初始宽度2, %窗口初始宽度%

    Gui, 55:Add, CheckBox,Checked%自定义_当前打开% x%right_panel_x% yp+2 v自定义_当前打开 gOnCheckBoxChange1, % T("settings.button_open")
    Gui, 55:Add, Edit, x%right_field_x% yp-2 w110 h25 v自定义_当前打开_文本 +Disabled, %自定义_当前打开_文本%

    Gui, 55:Add, Text, xm+%left_margin% yp+30, % T("settings.height")
    Gui, 55:Add, Edit, x%left_field_x% yp-2 w120 h25 v窗口初始高度2, %窗口初始高度%

    Gui, 55:Add, CheckBox,Checked%自定义_常用路径% x%right_panel_x% yp+2 v自定义_常用路径 gOnCheckBoxChange2, % T("settings.button_fav")
    Gui, 55:Add, Edit, x%right_field_x% yp-2 w110 h25 v自定义_常用路径_文本 +Disabled, %自定义_常用路径_文本%

    Gui, 55:Add, Text, xm+%left_margin% yp+30, % T("settings.background")
    Gui, 55:Add, Edit, x%left_field_x% yp-2 w120 h25 v窗口背景颜色2, %窗口背景颜色%

    Gui, 55:Add, CheckBox,Checked%自定义_历史打开% x%right_panel_x% yp+2 v自定义_历史打开 gOnCheckBoxChange3, % T("settings.button_history")
    Gui, 55:Add, Edit, x%right_field_x% yp-2 w110 h25 v自定义_历史打开_文本 +Disabled, %自定义_历史打开_文本%

    Gui, 55:Add, Text, xm+%left_margin% yp+30, % T("settings.font_color")
    Gui, 55:Add, Edit, x%left_field_x% yp-2 w120 h25 v窗口字体颜色2, %窗口字体颜色%

    Gui, 55:Add, CheckBox,Checked%自定义_全部路径% x%right_panel_x% yp+2 v自定义_全部路径 gOnCheckBoxChange4, % T("settings.button_all")
    Gui, 55:Add, Edit, x%right_field_x% yp-2 w110 h25 v自定义_全部路径_文本 +Disabled, %自定义_全部路径_文本%

    Gui, 55:Add, Text, xm+%left_margin% yp+30, % T("settings.font_name")
    Gui, 55:Add, Edit, x%left_field_x% yp-2 w120 h25 v窗口字体名称2, %窗口字体名称%

    Gui, 55:Add, CheckBox,Checked%自定义_do收藏夹% x%right_panel_x% yp+2 v自定义_do收藏夹 gOnCheckBoxChange5, % T("settings.button_dopus")
    Gui, 55:Add, Edit, x%right_field_x% yp-2 w110 h25 v自定义_do收藏夹_文本 +Disabled, %自定义_do收藏夹_文本%

    Gui, 55:Add, Text, xm+%left_margin% yp+30, % T("settings.font_size")
    Gui, 55:Add, Edit, x%left_field_x% yp-2 w120 h25 v窗口字体大小2, %窗口字体大小%

    Gui, 55:Add, CheckBox,Checked%自定义_粘贴% x%right_panel_x% yp+2 v自定义_粘贴 gOnCheckBoxChange6, % T("settings.button_paste")
    Gui, 55:Add, Edit, x%right_field_x% yp-2 w110 h25 v自定义_粘贴_文本 +Disabled, %自定义_粘贴_文本%

    Gui, 55:Add, Text, xm+%left_margin% yp+30, % T("settings.opacity")
    Gui, 55:Add, Edit, x%left_field_x% yp-2 w120 h25 v窗口透明度2, %窗口透明度%

    Gui, 55:Add, CheckBox,Checked%自定义_更多% x%right_panel_x% yp+2 v自定义_更多 gOnCheckBoxChange7, % T("settings.button_more")
    Gui, 55:Add, Edit, x%right_field_x% yp-2 w110 h25 v自定义_更多_文本 +Disabled, %自定义_更多_文本%

    Gui, 55:Add, Text, xm+%left_margin% yp+30 cred, % T("settings.name_width")
    Gui, 55:Add, Edit, x%left_field_x% yp-2 w120 h25 v名称列最大宽度, %名称列最大宽度%

    Gui, 55:Add, Text, x%right_panel_x% yp+2 cred, % T("settings.preset")
    if (初始文本框内容="" || 初始文本框内容="ERROR")
        初始文本框内容:="当前打开"
    Gui, 55:Add, ComboBox, x%right_field_x% yp-2 w130 vSettingsPresetText, %SettingsPresetList%
    SettingsPresetIndex := 0
    for index, value in SettingsPresets
        if (初始文本框内容 = value)
            SettingsPresetIndex := index
    if (SettingsPresetIndex)
        GuiControl, Choose, SettingsPresetText, %SettingsPresetIndex%
    else
        GuiControl, Text, SettingsPresetText, %初始文本框内容%

    Gui, 55:Add, Text, xm+%left_margin% yp+30 , % T("settings.hide_title")
    Gui, 55:Add, DropDownList, x%left_field_x% yp-2 w120 AltSubmit v隐藏标题栏, %OnOffState%
    GuiControl, Choose, 隐藏标题栏, % 隐藏标题栏+1
    Gui, 55:Add, Text, x%right_panel_x% yp+2, % T("settings.style")
    ; 现代排第一项：它是默认风格，打开设置第一眼看到的选中项就是它
    Gui, 55:Add, DropDownList, x%right_field_x% yp-2 w130 AltSubmit v界面风格, % T("settings.modern") "|" T("settings.classic")
    界面风格序号 := (界面风格="现代") ? 1 : 2
    GuiControl, Choose, 界面风格, %界面风格序号%

    Gui, 55:Add, Button, Default w85 x%action_x% y620 G设置ok, % T("settings.ok")
    Gui, 55:Add, Button, w85 x+15 yp G取消ok, % T("settings.cancel")
    Gui, 55:Add, Button, w110 x+15 yp G重置ok, % T("settings.reset")
    Gui, 55:Add, Text, Cblue x+20 yp+5  G打开设置2, % T("settings.config")
    ;----------------------------------------------
    Gui,55:Tab,3

    DetectHiddenWindows, On
    WinGet, evpath, ProcessPath,ahk_exe everything.exe
    if !(evpath)
        WinGet, evpath, ProcessPath,ahk_exe everything64.exe
    if !(evpath)
        evpath:=T("settings.ev_idle")
    Gui, 55:Add, Text, x20 ym+%距离最上边的长度% w%group_width_55% h34, % T("settings.ev_path", "path", evpath)

    Gui, 55:Add, Text, x20 yp+45, % T("settings.ev_search")
    Gui, 55:Add, DropDownList, x+5 yp-5 w%text_width% AltSubmit v启用ev进行搜索, %OnOffState%
    GuiControl, Choose, 启用ev进行搜索,% 启用ev进行搜索+1

    Gui, 55:Add, Text, x20 yp+40, % T("settings.ev_max")
    Gui, 55:Add, Edit, x+5 yp-5 w105 h25 v返回的最多结果次数, %返回的最多结果次数%

    Gui, 55:Add, Text, x+25 yp+2, % T("settings.ev_delay")
    Gui, 55:Add, Edit, x+5 yp-5 w60 h25 v搜索延迟, %搜索延迟%
    Gui, 55:Add, Text, x+5 yp+2, % T("settings.ms")

    Gui, 55:Add, GroupBox, x15 ym+143 w%group_width_55% h180, % T("settings.ev_exclude")
    Gui, 55:Add, Edit, xm yp+25 w%group_list_width_55% h150 vev排除列表, %ev排除列表%

    Gui, 55:Add, Button, Default w85 x%action_x% y620 G设置ok, % T("settings.ok")
    Gui, 55:Add, Button, w85 x+15 yp G取消ok, % T("settings.cancel")
    Gui, 55:Add, Button, w110 x+15 yp G重置ok, % T("settings.reset")
    Gui, 55:Add, Text, Cblue x+20 yp+5  G打开设置2, % T("settings.config")
    ;----------------------------------------------
    Gui,55:Tab,4
    Gui, 55:Add, GroupBox, x10 ym+%距离最上边的长度% cred w%group_width_55% h215, % T("settings.auto_windows")
    Gui, 55:Add, Button, x%window_add_x% ym+%距离最上边的长度% w80 g添加窗口到列表, % T("settings.add")

    Gui, 55:Add, Edit, xm yp+30 w%group_list_width_55% r9 HScroll -Wrap v常驻窗口窗口列表, %常驻窗口窗口列表%

    Gui, 55:Add, GroupBox, x10 ym+260 cred w%group_width_55% h215, % T("settings.excluded_windows")
    Gui, 55:Add, Button, x%window_add_x% ym+260 w80 g添加窗口到列表2, % T("settings.add")

    Gui, 55:Add, Edit, xm yp+30 w%group_list_width_55% r9 HScroll -Wrap v窗口列表2, %屏蔽xiaoyao窗口列表%

    Gui, 55:Add, GroupBox, x10 ym+475 cred w%group_width_55% h100, % T("settings.excluded_apps")
    Gui, 55:Add, Edit, xm yp+25 w%group_list_width_55% h70 v屏蔽xiaoyao程序列表, %屏蔽xiaoyao程序列表%

    Gui, 55:Add, Button, Default w85 x%action_x% y620 G设置ok, % T("settings.ok")
    Gui, 55:Add, Button, w85 x+15 yp G取消ok, % T("settings.cancel")
    Gui, 55:Add, Button, w110 x+15 yp G重置ok, % T("settings.reset")
    Gui, 55:Add, Text, Cblue x+20 yp+5  G打开设置2, % T("settings.config")

    Gui,55:Tab,5
    ;第一排
    Gui, 55:Add, GroupBox,  x20 ym+%距离最上边的长度% h122 w%group_width_55%, % T("settings.default_group")

    Gui, 55:Add, Text, xm+%left_margin% yp+25, % T("settings.auto_default")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% AltSubmit v自动跳转到默认路径, %OnOffState%
    GuiControl, Choose, 自动跳转到默认路径, % 自动跳转到默认路径+1

    Gui, 55:Add, Text, xm+%left_margin% yp+35, % T("settings.recent_default")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% AltSubmit v历史路径设为默认路径, %OnOffState%
    GuiControl, Choose, 历史路径设为默认路径, % 历史路径设为默认路径+1

    Gui, 55:Add, Text, xm+%left_margin% yp+35, % T("settings.default_path")
    Gui, 55:Add, Edit, x+5 yp-2 w310 h25 v默认路径, %默认路径%

    Gui, 55:Add, Text, xm+%left_margin% yp+45 , % T("settings.dopus_tabs")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% AltSubmit vDO全标签, %OnOffState%
    GuiControl, Choose, DO全标签, % DO全标签+1

    Gui, 55:Add, Text, xm+%left_margin% yp+35 , % T("settings.dopus_favorites")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% AltSubmit vDO收藏夹1, %OnOffState%
    GuiControl, Choose, DO收藏夹1, % DO收藏夹1+1

    Gui, 55:Add, Text, xm+%left_margin% yp+35 , % T("settings.dc")
    Gui, 55:Add, Edit, x+5 yp-2 w%text_width% v给dc发送热键, %给dc发送热键%

    Gui, 55:Add, Text, xm+%left_margin% yp+35 , % T("settings.history_limit")
    Gui, 55:Add, Edit, x+5 yp-2 w50 h25 v历史打开数量, %历史打开数量%

    Gui, 55:Add, Text, xm+%left_margin% yp+35 , % T("settings.hide_tray")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% AltSubmit v隐藏软件托盘图标, %OnOffState%
    GuiControl, Choose, 隐藏软件托盘图标,% 隐藏软件托盘图标+1

    Gui, 55:Add, Text, xm+%left_margin% yp+35 , % T("settings.invalid_paths")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% AltSubmit v失效路径显示设置, %OnOffState%
    GuiControl, Choose, 失效路径显示设置, % 失效路径显示设置+1

    Gui, 55:Add, Text, xm+%left_margin% yp+35 , % T("settings.normalize")
    Gui, 55:Add, DropDownList, x+5 yp-4 w%text_width% AltSubmit v替换双斜杠单反斜杠双引号, %OnOffState%
    GuiControl, Choose, 替换双斜杠单反斜杠双引号, % 替换双斜杠单反斜杠双引号+1

    Gui, 55:Add, Text, xm+%left_margin% yp+35, % T("settings.global_action")
    Gui, 55:Add, DropDownList, x+5 yp-4 w145 AltSubmit v全局性菜单项功能, %OnOffState2%
    GuiControl, Choose, 全局性菜单项功能,% 全局性菜单项功能+1

    Gui, 55:Add, Text, x+48 yp+2, % T("settings.jump_method")
    Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% v跳转方式1, 1|2|3|4|5
    GuiControl, Choose, 跳转方式1, % 跳转方式1+1

    Gui, 55:Add, Text, xm+%left_margin% yp+35, % T("settings.theme")
    Gui, 55:Add, DropDownList, x+5 yp-4 w%text_width% AltSubmit v深浅主题切换1, % T("settings.system") "|" T("settings.light") "|" T("settings.dark")
    GuiControl, Choose, 深浅主题切换1,% 深浅主题切换1+1

    Gui, 55:Add, Text, x+48 yp+2, % T("settings.single_click")
    Gui, 55:Add, DropDownList, x+5 yp-2 w86 AltSubmit v单击运行跳转, %OnOffState%
    GuiControl, Choose, 单击运行跳转, % 单击运行跳转+1

    Gui, 55:Add, CheckBox,Checked%悬停提示状态% xm+%left_margin% yp+35 v悬停提示状态, % T("settings.hover")
    Gui, 55:Add, Edit, x+1 yp-4 w52 v延迟悬停显示, %延迟悬停显示%
    Gui, 55:Add, Text, x+5 yp+4, % T("settings.ms")

    Gui, 55:Add, Text, x+48 yp+2, % T("settings.create_missing")
    Gui, 55:Add, DropDownList, x+5 yp-2 w86 AltSubmit v不存在时新建, %OnOffState%
    GuiControl, Choose, 不存在时新建, % 不存在时新建+1

    Gui, 55:Add, Text, xm+%left_margin% yp+35 , % T("settings.sort_modified")
    Gui, 55:Add, DropDownList, x+5 yp-2 w86 AltSubmit v自动按修改时间排序, %OnOffState%
    GuiControl, Choose, 自动按修改时间排序, % 自动按修改时间排序+1

    Gui, 55:Add, Text, x+22 yp+2, % T("settings.direction")
    Gui, 55:Add, DropDownList, x+5 yp-2 w105 AltSubmit v修改时间排序方向1, % T("settings.desc") "|" T("settings.asc")
    GuiControl, Choose, 修改时间排序方向1, % 修改时间排序方向1+1

    Gui, 55:Add, Text, xm+%left_margin% yp+35 , % T("settings.auto_manager")
    Gui, 55:Add, DropDownList, x+7 yp-2 w%text_width% AltSubmit v自动跳转到文件管理器路径, %OnOffState%
    GuiControl, Choose, 自动跳转到文件管理器路径, % 自动跳转到文件管理器路径+1

    Gui, 55:Add, Button, Default w85 x%action_x% y620 G设置ok, % T("settings.ok")
    Gui, 55:Add, Button, w85 x+15 yp G取消ok, % T("settings.cancel")
    Gui, 55:Add, Button, w110 x+15 yp G重置ok, % T("settings.reset")
    Gui, 55:Add, Text, Cblue x+20 yp+5  G打开设置2, % T("settings.config")

    Gui,55:Tab,6
    Gui, 55:Add, Text, xm+%距离最左边的长度% ym+%距离最上边的长度% cblue, % T("settings.author", "url", "https://github.com/lch319/XiaoYao_QuickJump")
    Gui, 55:Add, Text, xm+%距离最左边的长度% yp+40 cblue, % T("settings.summary")
    Gui, 55:Add, Text, xm+%距离最左边的长度% yp+25 cblue, % T("settings.managers")
    Gui, 55:Add, Text, xm+%距离最左边的长度% yp+40 cblue, % T("settings.qq")

    Gui, 55:Add, Text, xm+%距离最左边的长度% yp+40 cblue, % T("settings.credits")
    Gui, 55:Add, Text, xm+%距离最左边的长度% yp+20 cblue, https://github.com/hui-Zz/RunAny
    Gui, 55:Add, Text, xm+%距离最左边的长度% yp+20 cblue, https://github.com/gepruts/QuickSwitch
    Gui, 55:Add, Text, xm+%距离最左边的长度% yp+20 cblue, https://www.autohotkey.com/boards/viewtopic.php?f=6&t=124771

    Gui, 55:Add, Text, xm+%距离最左边的长度% y500 cgreen, % T("settings.usage")
    Gui, 55:Add, Text, xm+20 yp+20, % T("settings.count_auto_follow", "count", 自动弹出常驻窗口次数)
    Gui, 55:Add, Text, xm+20 yp+20, % T("settings.count_auto_menu", "count", 自动弹出菜单计数)
    Gui, 55:Add, Text, xm+20 yp+20, % T("settings.count_manual", "count", 手动弹出计数)
    总次数:=自动弹出常驻窗口次数+自动弹出菜单计数+手动弹出计数
    Gui, 55:Add, Text, xm+20 yp+20, % T("settings.count_total", "count", 总次数)

    gosub,OnCheckBoxChange1
    gosub,OnCheckBoxChange2
    gosub,OnCheckBoxChange3
    gosub,OnCheckBoxChange4
    gosub,OnCheckBoxChange5
    gosub,OnCheckBoxChange6
    gosub,OnCheckBoxChange7

    GuiTitleContent := A_IsAdmin ? T("settings.title_admin") : T("settings.title_standard")
    Gui,55: Show,w%Gui_width_55%,% 窗口标题名 " " GuiTitleContent

Return

设置ok:
    Critical On
    Thread, NoTimers,True
    Gui,55:Submit
    IniWrite, % SettingsLocales[SettingsLocaleIndex], %软件配置路径%\个人配置.ini,基础配置,语言
    初始文本框内容 := SettingsPresetText
    for index, label in SettingsPresetLabels
        if (SettingsPresetText = label)
            初始文本框内容 := SettingsPresets[index]
    IniWrite, %热键1%, %软件配置路径%\个人配置.ini,基础配置,热键
    IniWrite, % SettingsSwitch[自动弹出], %软件配置路径%\个人配置.ini,基础配置,自动弹出菜单
    IniWrite, %菜单颜色%, %软件配置路径%\个人配置.ini,基础配置,菜单背景颜色
    IniWrite, %自动弹出时间%, %软件配置路径%\个人配置.ini,基础配置,延迟自动弹出时间
    IniDelete, %软件配置路径%\个人配置.ini,常用路径
    IniWrite, %常用路径1%, %软件配置路径%\个人配置.ini,常用路径
    IniWrite, % SettingsSwitch[DO全标签], %软件配置路径%\个人配置.ini,基础配置,DirectoryOpus全标签路径
    IniWrite, %X坐标%, %软件配置路径%\个人配置.ini,基础配置,弹出位置X坐标
    IniWrite, %Y坐标%, %软件配置路径%\个人配置.ini,基础配置,弹出位置Y坐标
    IniWrite, %热键2%, %软件配置路径%\个人配置.ini,基础配置,一键跳转热键
    IniWrite, %跳转方式1%, %软件配置路径%\个人配置.ini,基础配置,跳转方式
    IniWrite, % SettingsSwitch[自动按修改时间排序], %软件配置路径%\个人配置.ini,基础配置,自动按修改时间排序
    IniWrite, % SettingsDirections[修改时间排序方向1], %软件配置路径%\个人配置.ini,基础配置,修改时间排序方向
    IniWrite, %历史打开数量%, %软件配置路径%\个人配置.ini,基础配置,历史跳转保留数
    IniWrite, % SettingsSwitch[Auto_Launch], %软件配置路径%\个人配置.ini,基础配置,开机自启
    IniWrite, % SettingsSwitch[DO收藏夹1], %软件配置路径%\个人配置.ini,基础配置,DO的收藏夹

    IniWrite, % SettingsSwitch[自动弹出常驻窗口], %软件配置路径%\个人配置.ini,基础配置,自动弹出常驻窗口
    IniWrite, %常驻搜索窗口呼出热键2%, %软件配置路径%\个人配置.ini,基础配置,常驻搜索窗口呼出热键
    IniWrite, %窗口初始坐标x2%, %软件配置路径%\个人配置.ini,基础配置,窗口初始坐标x
    IniWrite, %窗口初始坐标y2%, %软件配置路径%\个人配置.ini,基础配置,窗口初始坐标y
    IniWrite, %窗口初始宽度2%, %软件配置路径%\个人配置.ini,基础配置,窗口初始宽度
    IniWrite, %窗口初始高度2%, %软件配置路径%\个人配置.ini,基础配置,窗口初始高度
    IniWrite, %窗口背景颜色2%, %软件配置路径%\个人配置.ini,基础配置,窗口背景颜色
    IniWrite, %窗口字体颜色2%, %软件配置路径%\个人配置.ini,基础配置,窗口字体颜色
    IniWrite, %窗口字体名称2%, %软件配置路径%\个人配置.ini,基础配置,窗口字体名称
    IniWrite, %窗口字体大小2%, %软件配置路径%\个人配置.ini,基础配置,窗口字体大小
    IniWrite, %窗口透明度2%, %软件配置路径%\个人配置.ini,基础配置,窗口透明度
    IniWrite, % SettingsSwitch[失效路径显示设置], %软件配置路径%\个人配置.ini,基础配置,失效路径显示设置
    IniWrite, % SettingsSwitch[自动跳转到文件管理器路径], %软件配置路径%\个人配置.ini,基础配置,自动跳转到文件管理器路径
    IniWrite, % SettingsSwitch[隐藏标题栏], %软件配置路径%\个人配置.ini,基础配置,隐藏标题栏
    IniWrite, % SettingsStyles[界面风格], %软件配置路径%\个人配置.ini,基础配置,界面风格

    IniWrite, % SettingsSwitch[文件夹名显示在前], %软件配置路径%\个人配置.ini,基础配置,文件夹名显示在前

    IniWrite, %菜单全局热键%, %软件配置路径%\个人配置.ini,基础配置,菜单全局热键
    IniWrite, %常驻窗口全局热键%, %软件配置路径%\个人配置.ini,基础配置,常驻窗口全局热键
    IniWrite, % SettingsActions[全局性菜单项功能], %软件配置路径%\个人配置.ini,基础配置,全局性菜单项功能
    IniWrite, %初始文本框内容%, %软件配置路径%\个人配置.ini,基础配置,初始文本框内容
    IniWrite, % SettingsSwitch[是否加载图标], %软件配置路径%\个人配置.ini,基础配置,是否加载图标

    ; 【新增保存】将只显示文件夹名的结果写入配置
    IniWrite, % SettingsSwitch[只显示文件夹名], %软件配置路径%\个人配置.ini,基础配置,只显示文件夹名

    ; 【新增保存】将显示此电脑子菜单的结果写入配置
    IniWrite, % SettingsSwitch[显示此电脑子菜单], %软件配置路径%\个人配置.ini,基础配置,显示此电脑子菜单

    IniWrite, %常用路径最多显示数量%, %软件配置路径%\个人配置.ini,基础配置,常用路径最多显示数量

    IniDelete, %软件配置路径%\个人配置.ini,窗口列表1
    IniWrite, %常驻窗口窗口列表%, %软件配置路径%\个人配置.ini,窗口列表1

    IniDelete, %软件配置路径%\个人配置.ini,窗口列表2
    IniWrite, %窗口列表2%, %软件配置路径%\个人配置.ini,窗口列表2

    IniWrite, %屏蔽xiaoyao程序列表%, %软件配置路径%\个人配置.ini,基础配置,屏蔽xiaoyao程序列表

    IniWrite, %名称列最大宽度%, %软件配置路径%\个人配置.ini,基础配置,名称列最大宽度
    IniWrite, % SettingsSwitch[隐藏软件托盘图标], %软件配置路径%\个人配置.ini,基础配置,隐藏软件托盘图标

    IniWrite, % SettingsSwitch[自动跳转到默认路径], %软件配置路径%\个人配置.ini,基础配置,自动跳转到默认路径
    IniWrite, % SettingsSwitch[历史路径设为默认路径], %软件配置路径%\个人配置.ini,基础配置,历史路径设为默认路径
    IniWrite, %默认路径%, %软件配置路径%\个人配置.ini,基础配置,默认路径
    IniWrite, % SettingsSwitch[替换双斜杠单反斜杠双引号], %软件配置路径%\个人配置.ini,基础配置,替换双斜杠单反斜杠双引号
    IniWrite, % SettingsSwitch[管理员启动], %软件配置路径%\个人配置.ini,基础配置,管理员启动
    IniWrite, %给dc发送热键%, %软件配置路径%\个人配置.ini,基础配置,给dc发送热键

    IniWrite, % SettingsThemes[深浅主题切换1], %软件配置路径%\个人配置.ini,基础配置,深浅主题切换

    IniWrite, %自定义_当前打开%, %软件配置路径%\个人配置.ini,基础配置,自定义_当前打开
    IniWrite, %自定义_常用路径%, %软件配置路径%\个人配置.ini,基础配置,自定义_常用路径
    IniWrite, %自定义_历史打开%, %软件配置路径%\个人配置.ini,基础配置,自定义_历史打开
    IniWrite, %自定义_全部路径%, %软件配置路径%\个人配置.ini,基础配置,自定义_全部路径
    IniWrite, %自定义_do收藏夹%, %软件配置路径%\个人配置.ini,基础配置,自定义_do收藏夹
    IniWrite, %自定义_粘贴%, %软件配置路径%\个人配置.ini,基础配置,自定义_粘贴
    IniWrite, %自定义_更多%, %软件配置路径%\个人配置.ini,基础配置,自定义_更多

    IniWrite, %自定义_当前打开_文本%, %软件配置路径%\个人配置.ini,基础配置,自定义_当前打开_文本
    IniWrite, %自定义_常用路径_文本%, %软件配置路径%\个人配置.ini,基础配置,自定义_常用路径_文本
    IniWrite, %自定义_历史打开_文本%, %软件配置路径%\个人配置.ini,基础配置,自定义_历史打开_文本
    IniWrite, %自定义_全部路径_文本%, %软件配置路径%\个人配置.ini,基础配置,自定义_全部路径_文本
    IniWrite, %自定义_do收藏夹_文本%, %软件配置路径%\个人配置.ini,基础配置,自定义_do收藏夹_文本
    IniWrite, %自定义_粘贴_文本%, %软件配置路径%\个人配置.ini,基础配置,自定义_粘贴_文本
    IniWrite, %自定义_更多_文本%, %软件配置路径%\个人配置.ini,基础配置,自定义_更多_文本

    IniWrite, % SettingsSwitch[单击运行跳转], %软件配置路径%\个人配置.ini,基础配置,单击运行跳转

    IniWrite, %ev排除列表%, %软件配置路径%\个人配置.ini,基础配置,ev排除列表
    IniWrite, %返回的最多结果次数%, %软件配置路径%\个人配置.ini,基础配置,返回的最多结果次数
    IniWrite, % SettingsSwitch[启用ev进行搜索], %软件配置路径%\个人配置.ini,基础配置,启用ev进行搜索
    IniWrite, %搜索延迟%, %软件配置路径%\个人配置.ini,基础配置,搜索延迟

    IniWrite, %悬停提示状态%, %软件配置路径%\个人配置.ini,基础配置,悬停提示状态
    IniWrite, %延迟悬停显示%, %软件配置路径%\个人配置.ini,基础配置,延迟悬停显示
    IniWrite, % SettingsSwitch[不存在时新建], %软件配置路径%\个人配置.ini,基础配置,不存在时新建

    gosub, Menu_Reload
Return

重置ok:
    MsgBox, 49, % T("settings.reset_title"), % T("settings.reset_confirm")
    IfMsgBox Ok
    {
        Gui,Destroy
        FileDelete, %软件配置路径%\个人配置.ini
        FileCopy, %软件配置路径%\ICO\默认.ini, %软件配置路径%\个人配置.ini
        Sleep, 1000
        gosub, Menu_Reload
    }
return
打开设置2:
    if FileExist(软件配置路径 "\个人配置.ini")
        run,%软件配置路径%\个人配置.ini
    Else
        run,%软件路径%
return

打开使用文档:
    if FileExist(软件配置路径 "\ICO\常用路径写法说明.txt")
        run,%软件配置路径%\ICO\常用路径写法说明.txt
    Else
        run,%软件配置路径%
return

添加窗口到列表:
    gosub,添加窗口到列表公共部分
    ; 检查是否已存在相同条目
    GuiControlGet, CurrentList,, 常驻窗口窗口列表
    EntryExists := false
    Loop, Parse, CurrentList, `n
    {
        ; 比较忽略前后空格
        if (Trim(A_LoopField) = Trim(NewEntry)){
            EntryExists := true
            break
        }
    }
    Gui,55: show
    if (!EntryExists){
        ; 添加到编辑框
        NewList := CurrentList ? CurrentList "`n" NewEntry : NewEntry
        GuiControl,, 常驻窗口窗口列表, %NewList%
    }else{
        MsgBox, 64, % T("settings.notice"), % T("settings.duplicate"), 2
    }

return

添加窗口到列表2:
    gosub,添加窗口到列表公共部分
    ; 检查是否已存在相同条目
    GuiControlGet, CurrentList,, 窗口列表2
    EntryExists := false
    Loop, Parse, CurrentList, `n
    {
        ; 比较忽略前后空格
        if (Trim(A_LoopField) = Trim(NewEntry)){
            EntryExists := true
            break
        }
    }
    Gui,55: show
    if (!EntryExists){
        ; 添加到编辑框
        NewList := CurrentList ? CurrentList "`n" NewEntry : NewEntry
        GuiControl,, 窗口列表2, %NewList%
    }else{
        MsgBox, 64, % T("settings.notice"), % T("settings.duplicate"), 2
    }
return

添加窗口到列表公共部分:
    ToolTip, % T("settings.select_window")
    Gui,55: Hide
    KeyWait, LButton, D
    MouseGetPos,,, 获取WinID
    WinGetTitle, WinTitle22, ahk_id %获取WinID%
    WinGetClass, WinClass22, ahk_id %获取WinID%
    WinGet, WinExe22, ProcessName, ahk_id %获取WinID%
    ToolTip
    ; 格式化窗口信息
    NewEntry := WinTitle22 " ahk_class " WinClass22 " ahk_exe " WinExe22
return

Menu_Reload:
    Critical
    FileDelete, %A_Temp%\常驻窗口关闭记录.txt
    FileDelete, %A_Temp%\跳转默认打开记录.txt
    ;Run,%A_AhkPath% /force /restart "%软件配置路径%"
    run,"%软件配置路径%\XiaoYao_快速跳转.exe" "%软件配置路径%\主程序.ahk"
ExitApp
return

55GuiClose:
取消ok:
ExitApp
return

RemoveToolTip:
    ToolTip
return

OnCheckBoxChange1:
    Gui,55:Submit, NoHide
    if (自定义_当前打开 = 1)
        GuiControl, Enable, 自定义_当前打开_文本
    else
        GuiControl, Disable, 自定义_当前打开_文本
return
OnCheckBoxChange2:
    Gui,55:Submit, NoHide
    if (自定义_常用路径 = 1)
        GuiControl, Enable, 自定义_常用路径_文本
    else
        GuiControl, Disable, 自定义_常用路径_文本
return
OnCheckBoxChange3:
    Gui,55:Submit, NoHide
    if (自定义_历史打开 = 1)
        GuiControl, Enable, 自定义_历史打开_文本
    else
        GuiControl, Disable, 自定义_历史打开_文本
return
OnCheckBoxChange4:
    Gui,55:Submit, NoHide
    if (自定义_全部路径 = 1)
        GuiControl, Enable, 自定义_全部路径_文本
    else
        GuiControl, Disable, 自定义_全部路径_文本
return
OnCheckBoxChange5:
    Gui,55:Submit, NoHide
    if (自定义_do收藏夹 = 1)
        GuiControl, Enable, 自定义_do收藏夹_文本
    else
        GuiControl, Disable, 自定义_do收藏夹_文本
return
OnCheckBoxChange6:
    Gui,55:Submit, NoHide
    if (自定义_粘贴 = 1)
        GuiControl, Enable, 自定义_粘贴_文本
    else
        GuiControl, Disable, 自定义_粘贴_文本
return
OnCheckBoxChange7:
    Gui,55:Submit, NoHide
    if (自定义_更多 = 1)
        GuiControl, Enable, 自定义_更多_文本
    else
        GuiControl, Disable, 自定义_更多_文本
return

添加子分类:
    run,"%A_AhkPath%" "%A_ScriptDir%\设置更多子分类常用路径.ahk"
return

#If WinActive("ahk_id" Gui_winID)
    ~Escape::
    ExitApp
    return
#If
