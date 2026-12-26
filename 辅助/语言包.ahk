I18n_Init(root) {
    global I18n_Messages := {}, I18n_ActiveLocale := "zh-CN"
    fallback := root "\locales\zh-CN.ini"
    I18n_Load(fallback)

    IniRead, locale, % root "\个人配置.ini", 基础配置, 语言, zh-CN
    if (locale = "zh-CN" || !I18n_IsLocale(locale))
        return

    pack := root "\locales\" locale ".ini"
    if FileExist(pack) {
        I18n_Load(pack)
        I18n_ActiveLocale := locale
    }
}

I18n_IsLocale(locale) {
    return RegExMatch(locale, "i)^[a-z]{2,8}(?:-[a-z0-9]{1,8})*$")
}

I18n_Choices(root, ByRef codes, ByRef names) {
    codes := [], names := "", selected := 1
    Loop, Files, % root "\locales\*.ini", F
    {
        SplitPath, A_LoopFileName,,,, code
        if !I18n_IsLocale(code)
            continue
        IniRead, name, %A_LoopFileFullPath%, app, language_name, %code%
        codes.Push(code)
        names .= (names = "" ? "" : "|") StrReplace(name, "|", " ")
        if (code = I18n_Language())
            selected := codes.Length()
    }
    return selected
}

I18n_Load(pack) {
    global I18n_Messages
    IniRead, sections, %pack%
    Loop, Parse, sections, `n, `r
    {
        section := A_LoopField
        if (section = "")
            continue
        IniRead, entries, %pack%, %section%
        Loop, Parse, entries, `n, `r
        {
            separator := InStr(A_LoopField, "=")
            if (separator > 1) {
                key := section "." Trim(SubStr(A_LoopField, 1, separator - 1))
                value := Trim(SubStr(A_LoopField, separator + 1))
                I18n_Messages[key] := StrReplace(value, "\n", "`n")
            }
        }
    }
}

I18n_Language() {
    global I18n_ActiveLocale
    return I18n_ActiveLocale
}

T(key, pairs*) {
    global I18n_Messages
    text := I18n_Messages.HasKey(key) ? I18n_Messages[key] : key
    Loop, % pairs.Length() // 2
    {
        index := A_Index * 2 - 1
        text := StrReplace(text, "{" pairs[index] "}", pairs[index + 1])
    }
    return text
}
