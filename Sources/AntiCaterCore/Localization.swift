import Foundation

/// 界面文案的本地化入口。
///
/// 源码里的中文原文就是 key，译文放在 `Resources/<语言>.lproj/Localizable.strings`，
/// 由 make-app.sh 拷进 app 包。查不到译文（中文系统、命令行直接跑、单元测试）时
/// 原样返回中文，所以不带译文表也能照常工作。
///
/// 插值会变成格式占位符：字符串是 `%@`，整数是 `%lld`。
/// 例如 `L("已写入 \(total) 项")` 对应的 key 是 `"已写入 %lld 项"`。
public func L(_ key: String.LocalizationValue) -> String {
    String(localized: key)
}

/// 给「名字存在表里、同时被当成标识用」的条目（预设、鼠标动作、灯效、键名）翻译显示名。
/// 表里保持中文原文不动，只在显示的那一刻翻译，比较和查找不受语言影响。
public func L(name: String) -> String {
    String(localized: String.LocalizationValue(name))
}
