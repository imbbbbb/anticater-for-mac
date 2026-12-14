import XCTest
import Foundation
@testable import AntiCaterCore

final class LocalizationTests: XCTestCase {

    private func repoRoot() -> URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    private func loadStrings(_ relativePath: String) throws -> [String: String] {
        let url = repoRoot().appendingPathComponent(relativePath)
        let data = try Data(contentsOf: url)
        let plist = try PropertyListSerialization.propertyList(from: data, format: nil)
        return try XCTUnwrap(plist as? [String: String], "\(relativePath) 不是合法的 strings 字典")
    }

    /// `.strings` 只要漏一个分号或引号，运行时就会静默丢弃后续译文，用单测卡住语法和占位符。
    func testStringsFilesParseAndPlaceholdersMatch() throws {
        let en = try loadStrings("Resources/en.lproj/Localizable.strings")
        XCTAssertGreaterThan(en.count, 200)
        _ = try loadStrings("Resources/en.lproj/InfoPlist.strings")
        _ = try loadStrings("Resources/zh-Hans.lproj/InfoPlist.strings")

        let pattern = try NSRegularExpression(
            pattern: #"%(?:\d+\$)?[-+0 #]*(?:\d+)?(?:\.\d+)?(?:hh|h|l|ll|z|t|j)?[@dDuUxXoOfFeEgGcCsSp]"#)
        let stripPositional = try NSRegularExpression(pattern: #"^%\d+\$"#)

        func specifiers(_ text: String) -> [String] {
            let range = NSRange(text.startIndex..., in: text)
            return pattern.matches(in: text, range: range).map { match in
                let raw = String(text[Range(match.range, in: text)!])
                let r = NSRange(raw.startIndex..., in: raw)
                return stripPositional.stringByReplacingMatches(in: raw, range: r, withTemplate: "%")
            }.sorted()
        }

        for (key, value) in en {
            XCTAssertFalse(value.isEmpty, "空译文：\(key)")
            XCTAssertEqual(specifiers(key), specifiers(value), "占位符不匹配：\(key) -> \(value)")
        }
    }

    /// 表驱动的条目（预设、鼠标动作、灯效、多媒体、键盘分组）内部拿中文当标识，显示时才查表，逐条核对无漏译。
    func testTableDrivenEntriesHaveEnglishTranslations() throws {
        let en = try loadStrings("Resources/en.lproj/Localizable.strings")
        let names = Proto.procreatePresets.map(\.name)
            + Proto.mouseActions.map(\.name)
            + Proto.lightModes.map(\.name)
            + KeyNames.mediaChoices.map(\.name)
            + KeyNames.keyboardGroups.map(\.title)

        for name in names {
            XCTAssertNotNil(en[name], "缺少英文译文：\(name)")
        }
    }
}
