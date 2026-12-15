import Foundation

/// 【职责说明】：解析命令行启动覆盖参数（`-ui-theme`、`-ui-screen`）与 `polybox://` 深链 URL，锁定初始主题与工作舱状态。
/// 【设计模式】：不可变启动配置解析器（Immutable Launch Configuration Parser）。
/// 【设计原则】：遵循单一职责原则（SRP），防止后台异步配置加载覆盖 Gauntlet 盲评截图或 UI 测试锁定的外观状态。
public struct PolyBoxLaunchConfig: Sendable, Equatable {
    /// 命令行强制锁定的主题模式（非 nil 时禁止异步持久化回写覆盖）
    public let lockedThemeOverride: HorologyThemeMode?
    /// 命令行强制锁定的初始工作舱
    public let initialWorkbenchOverride: HorologyWorkbenchID?
    /// 是否运行在自动化 UI 测试与截图模式下（自动跳过非必要引导浮层）
    public let isUITestingSession: Bool
    /// 启动指定的初始机芯预设标识符
    public let initialPresetID: String?
    /// 启动时是否直接展开科学天文台全屏面板（由 `-ui-observatory` 或 `-ui-screen observatory` 触发）
    public let launchObservatoryPresented: Bool

    /// 【业务意图】：从给定命令行参数数组解析确定性启动配置。
    /// 【边界条件】：未匹配或非法参数值安全忽略并返回 nil 覆盖项，绝不崩溃。
    /// 【副作用说明】：纯值解析，不修改全局环境。
    public init(arguments: [String] = ProcessInfo.processInfo.arguments) {
        var parsedTheme: HorologyThemeMode?
        var parsedWorkbench: HorologyWorkbenchID?
        var parsedPreset: String?
        var uiTestFlag = false
        var observatoryFlag = false

        var idx = 0
        while idx < arguments.count {
            let arg = arguments[idx]
            if arg == "-ui-theme", (idx + 1) < arguments.count {
                let raw = arguments[idx + 1].lowercased()
                parsedTheme = HorologyThemeMode(rawValue: raw)
                uiTestFlag = true
                idx += 2
                continue
            }
            if arg == "-ui-screen", (idx + 1) < arguments.count {
                let raw = arguments[idx + 1].lowercased()
                if raw == "observatory" {
                    observatoryFlag = true
                } else {
                    parsedWorkbench = Self.resolveWorkbench(from: raw)
                }
                uiTestFlag = true
                idx += 2
                continue
            }
            if arg == "-ui-observatory" {
                observatoryFlag = true
                uiTestFlag = true
                idx += 1
                continue
            }
            if arg == "-ui-preset", (idx + 1) < arguments.count {
                parsedPreset = arguments[idx + 1]
                idx += 2
                continue
            }
            if arg == "-ui-testing" || arg == "-ui-onboarding-complete" {
                uiTestFlag = true
            }
            idx += 1
        }

        self.lockedThemeOverride = parsedTheme
        self.initialWorkbenchOverride = parsedWorkbench
        self.isUITestingSession = uiTestFlag
        self.initialPresetID = parsedPreset
        self.launchObservatoryPresented = observatoryFlag
    }

    /// 【业务意图】：解析 `polybox://open?workbench=<slug>&preset=<id>&theme=<dark|light>` 与路径式 `polybox://workbench/<slug>` 桌面小组件及快捷指令深链。
    /// 【边界条件】：非 `polybox` scheme 的 URL 安全返回 nil。
    /// 【副作用说明】：纯函数无状态解析。
    public static func parseDeepLink(_ url: URL) -> (workbench: HorologyWorkbenchID?, presetID: String?, theme: HorologyThemeMode?)? {
        guard url.scheme?.lowercased() == "polybox" else {
            return nil
        }
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return nil
        }
        let queryItems = components.queryItems ?? []
        var targetWorkbench: HorologyWorkbenchID?
        var targetPreset: String?
        var targetTheme: HorologyThemeMode?

        if url.host?.lowercased() == "workbench",
           let rawPathSlug = url.pathComponents.last?.trimmingCharacters(in: .whitespacesAndNewlines),
           !rawPathSlug.isEmpty,
           rawPathSlug != "/" {
            targetWorkbench = resolveWorkbench(from: rawPathSlug.lowercased())
        }

        for item in queryItems {
            let key = item.name.lowercased()
            let val = (item.value ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !val.isEmpty else { continue }

            switch key {
            case "workbench", "screen":
                targetWorkbench = resolveWorkbench(from: val.lowercased())
            case "preset", "id":
                targetPreset = val
            case "theme":
                targetTheme = HorologyThemeMode(rawValue: val.lowercased())
            default:
                break
            }
        }
        return (targetWorkbench, targetPreset, targetTheme)
    }

    private static func resolveWorkbench(from token: String) -> HorologyWorkbenchID? {
        if let direct = HorologyWorkbenchID(rawValue: token) {
            return direct
        }
        switch token {
        case "kinetic", "stage", "piece1": return .kineticArena
        case "modal", "chladni", "piece2": return .modalLuthiery
        case "euclidean", "tonnetz", "tuning", "piece3": return .euclideanMicrotonal
        case "chamber", "looper", "suikinkutsu", "piece4": return .soundboxLooper
        case "rhythm", "fsrs", "piece5", "polyrhythm-dojo": return .polyrhythmDojo
        case "library", "presets", "midi", "piece6": return .horologyVault
        default: return nil
        }
    }
}
