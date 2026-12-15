import AppIntents
import SwiftUI

/// 【职责说明】：供系统快捷指令（Shortcuts）与 Spotlight 搜索使用的六大钟表工作舱枚举参数类型。
/// 【设计模式】：AppIntents 类型化路由枚举（AppEnum Intent Parameter）。
/// 【设计原则】：遵循开闭原则（OCP）与 100% 纯英文系统集成规范，与 `HorologyWorkbenchID` 严格双向映射。
public enum HorologyWorkbenchAppEnum: String, AppEnum, Sendable {
    case kineticArena = "arena"
    case modalLuthiery = "luthiery"
    case euclideanMicrotonal = "microtonal"
    case soundboxLooper = "soundbox"
    case polyrhythmDojo = "dojo"
    case horologyVault = "vault"

    /// 系统快捷指令选择器类型名称
    public static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Horology Workbench")

    /// 六大工作舱英文展示标题与副标题映射表
    public static let caseDisplayRepresentations: [HorologyWorkbenchAppEnum: DisplayRepresentation] = [
        .kineticArena: DisplayRepresentation(title: "Kinetic Gear Arena", subtitle: "Tourbillon and planetary polyrhythm stage"),
        .modalLuthiery: DisplayRepresentation(title: "Modal Luthiery Lab", subtitle: "Chladni nodal plates and Hertzian mallets"),
        .euclideanMicrotonal: DisplayRepresentation(title: "Microtonal & Forge", subtitle: "Euclidean cavities, Tonnetz, and dissonance curves"),
        .soundboxLooper: DisplayRepresentation(title: "Soundbox & Looper", subtitle: "Suikinkutsu chamber, XY morph, and seamless WAV/MIDI"),
        .polyrhythmDojo: DisplayRepresentation(title: "Polyrhythm Dojo", subtitle: "Two-hand phase calibration and FSRS recall"),
        .horologyVault: DisplayRepresentation(title: "Horology Vault", subtitle: "Curated mechanisms, SHA-256 backups, and CoreMIDI")
    ]
}

/// 【职责说明】：通过 Siri 或系统快捷指令一键唤醒 PolyBox 并直达指定声学工作舱的系统级意图。
/// 【设计模式】：命令意图模式（System AppIntent Command）。
/// 【设计原则】：遵循单一职责原则（SRP），通过主线程通知总线向活跃会话安全投递工作舱路由请求。
public struct OpenHorologyWorkbenchIntent: AppIntent {
    /// 快捷指令动作标题
    public static let title: LocalizedStringResource = "Open PolyBox Workbench"
    /// 快捷指令功能说明
    public static let description = IntentDescription("Launch PolyBox directly into a chosen acoustic or polyrhythm workbench.")
    /// 执行时自动唤醒前台主窗口
    public static let openAppWhenRun: Bool = true

    /// 用户在快捷指令中选定的目标声学工作舱
    @Parameter(title: "Target Workbench", default: .kineticArena)
    public var targetWorkbench: HorologyWorkbenchAppEnum

    /// 【业务意图】：构造默认打开陀飞轮主舞台的系统快捷指令意图。
    /// 【边界条件】：无外部状态前置依赖。
    /// 【副作用说明】：无。
    public init() {}

    /// 【业务意图】：在应用唤醒后向顶层主窗口广播深链工作舱切换通知。
    /// 【边界条件】：当 URL 构造合法时在主线程派发路由事件。
    /// 【副作用说明】：触发活跃窗口切换至目标工作舱。
    @MainActor
    public func perform() async throws -> some IntentResult {
        if let routeURL = URL(string: "polybox://open?workbench=\(targetWorkbench.rawValue)") {
            NotificationCenter.default.post(
                name: PolyBoxHostApp.intentRouteNotificationName,
                object: nil,
                userInfo: ["url": routeURL]
            )
        }
        return .result()
    }
}

/// 【职责说明】：向 iOS 系统快捷指令中心注册开箱即用的 PolyBox 预设语音/点击捷径组。
/// 【设计模式】：系统捷径注册表（AppShortcutsProvider Registry）。
/// 【设计原则】：遵循接口隔离原则（ISP），提供地道简洁的英文触发短语。
public struct PolyBoxShortcutsProvider: AppShortcutsProvider {
    /// 注册至系统的默认快捷指令短语列表
    public static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenHorologyWorkbenchIntent(),
            phrases: [
                "Open \(\.$targetWorkbench) in \(.applicationName)",
                "Launch \(.applicationName) \(\.$targetWorkbench)"
            ],
            shortTitle: "Open Workbench",
            systemImageName: "gearshape.2.fill"
        )
    }
}

/// 【职责说明】：PolyBox 独立主应用进程入口，负责维护唯一 `PolyBoxDependencyContainer` 组合根、激活零 ARC 实时音频图、处理前后台快照同步与深链/AppIntent 路由。
/// 【设计模式】：应用程序组合根宿主（Application Composition Root Host）。
/// 【设计原则】：遵循单一职责原则（SRP）与依赖倒置原则（DIP），保持冷启动 0.3s 极速进入 120Hz 舞台。
@main
public struct PolyBoxHostApp: App {
    /// 系统 AppIntent 向主窗口投递路由 URL 的内部通知名
    public static let intentRouteNotificationName = Notification.Name("com.polybox.horology.intentRoute")

    @Environment(\.scenePhase) private var scenePhase
    @State private var container = PolyBoxDependencyContainer()

    /// 【业务意图】：初始化 PolyBox 主应用宿主并注册系统快捷指令。
    /// 【边界条件】：冷启动零网络请求、零麦克风/定位/相册权限阻塞。
    /// 【副作用说明】：构建无锁音频桥、120Hz 舞台门面与主线程协调器组合根。
    public init() {}

    /// 声明承载一体式工作站视口、实时音频生命周期、深链回调与后台小组件同步的主场景
    public var body: some Scene {
        WindowGroup {
            PolyStageViewport(
                coordinator: container.sessionCoordinator,
                kineticArenaFacade: container.kineticArenaFacade,
                modalLuthieryFacade: container.modalLuthieryFacade,
                microtonalForgeFacade: container.microtonalForgeFacade,
                soundboxLooperFacade: container.soundboxLooperFacade,
                polyrhythmDojoFacade: container.polyrhythmDojoFacade,
                horologyVaultFacade: container.horologyVaultFacade
            )
            .task {
                await container.horologyVaultFacade.hydrateVaultState()
                do {
                    try container.audioSessionDriver.startEngine(preferredSampleRate: 48_000.0)
                } catch {
                    // 无声卡模拟器或后台受限状态保留非阻塞遥测快照
                }
            }
            .onOpenURL { incomingURL in
                if incomingURL.isFileURL {
                    container.sessionCoordinator.selectWorkbench(.horologyVault)
                    Task {
                        await container.horologyVaultFacade.importPbxFileURL(incomingURL)
                    }
                } else {
                    container.sessionCoordinator.handleIncomingURL(incomingURL)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: Self.intentRouteNotificationName)) { note in
                if let url = note.userInfo?["url"] as? URL {
                    container.sessionCoordinator.handleIncomingURL(url)
                }
            }
            .onChange(of: scenePhase) { _, nextPhase in
                handleScenePhaseTransition(nextPhase)
            }
        }
    }

    @MainActor
    private func handleScenePhaseTransition(_ phase: ScenePhase) {
        switch phase {
        case .active:
            if !container.audioSessionDriver.status.isRunning {
                do {
                    try container.audioSessionDriver.startEngine(preferredSampleRate: 48_000.0)
                } catch {
                    // 音频激活异常已由驱动状态快照记录
                }
            }
        case .background:
            container.sessionCoordinator.syncWidgetSnapshotPreservingMetrics()
        case .inactive:
            break
        @unknown default:
            break
        }
    }
}
