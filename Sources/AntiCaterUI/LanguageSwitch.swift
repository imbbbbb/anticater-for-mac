import SwiftUI
import AntiCaterCore

/// 界面语言。默认跟随系统；用户点过工具栏的旗帜后，选择记在本 app 的
/// `AppleLanguages` 里，之后每次启动都用它。
enum AppLanguage: String {
    case chinese = "zh-Hans"
    case english = "en"

    /// 这次启动实际生效的语言，由系统按 app 自带的译文表和用户偏好选出。
    static var current: AppLanguage {
        let code = Bundle.main.preferredLocalizations.first ?? ""
        return code.hasPrefix("en") ? .english : .chinese
    }

    var other: AppLanguage { self == .english ? .chinese : .english }

    var flag: String { self == .english ? "🇬🇧" : "🇨🇳" }

    /// 用**目标语言**写：看不懂当前界面的人也得认得出这颗按钮是干什么的。
    var switchHint: String { self == .english ? "Switch to English" : "切换到中文" }

    /// 语言在进程启动时就定了，窗口标题、菜单、系统对话框都跟着它走，
    /// 运行中换不干净，所以记下选择后重启一次。
    func activateAndRelaunch() {
        UserDefaults.standard.set([rawValue], forKey: "AppleLanguages")
        UserDefaults.standard.synchronize()

        let configuration = NSWorkspace.OpenConfiguration()
        configuration.createsNewApplicationInstance = true
        NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL,
                                           configuration: configuration) { _, error in
            // 新实例没起来就别退：选择已经记下，下次启动照样生效。
            guard error == nil else { return }
            DispatchQueue.main.async { NSApp.terminate(nil) }
        }
    }
}

/// 工具栏右上角的语言切换。旗帜显示的是**点了之后会换成的语言**。
struct LanguageToggle: View {
    /// 重启会丢掉编辑区里没写入的改动，有的话先问一句。
    let hasUnwrittenChanges: Bool
    @State private var confirming = false

    private let target = AppLanguage.current.other

    var body: some View {
        Button {
            if hasUnwrittenChanges { confirming = true } else { target.activateAndRelaunch() }
        } label: {
            Text(verbatim: target.flag).font(.system(size: 18))
        }
        .help(Text(verbatim: target.switchHint))
        .accessibilityLabel(Text(verbatim: target.switchHint))
        .confirmationDialog("切换语言需要重新启动", isPresented: $confirming) {
            Button("放弃改动并切换", role: .destructive) { target.activateAndRelaunch() }
            Button("取消", role: .cancel) {}
        } message: {
            Text("编辑区里还有没写入旋钮的改动，重新启动后会丢失。")
        }
    }
}
