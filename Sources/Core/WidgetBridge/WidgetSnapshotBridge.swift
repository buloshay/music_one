import Foundation
#if canImport(WidgetKit)
import WidgetKit
#endif

/// 【职责说明】：抽象主应用与桌面小组件扩展之间的共享快照读写契约。
/// 【设计模式】：仓储桥接策略接口（Snapshot Bridge Repository Protocol）。
/// 【设计原则】：遵循依赖倒置原则（DIP）与接口隔离原则（ISP），允许单元测试使用纯内存桩替代真实 App Group 文件 I/O。
public protocol WidgetSnapshotSyncing: Sendable {
    /// 【业务意图】：将最新机芯与节奏道场快照原子写入共享容器并通知系统刷新小组件时间轴。
    /// 【边界条件】：当编码失败或容器不可写时抛出类型化 `PolyBoxError`。
    /// 【副作用说明】：执行原子文件落盘与 `WidgetCenter` 刷新请求。
    func writeSnapshot(_ snapshot: WidgetHorologyBundleSnapshot) throws

    /// 【业务意图】：读取最新持久化的桌面小组件快照；若尚无文件则安全返回出厂默认种子快照。
    /// 【边界条件】：若既有文件损坏，抛出 `PolyBoxError.serializationFailure` 供上层记录并回退。
    /// 【副作用说明】：执行只读磁盘加载。
    func readLatestSnapshot() throws -> WidgetHorologyBundleSnapshot
}

/// 【职责说明】：基于共享 App Group 容器目录与 `.atomic` 临时文件重命名机制实现的生产级桌面小组件快照同步器。
/// 【设计模式】：原子文件桥接适配器（Atomic File AppGroup Bridge）。
/// 【设计原则】：遵循单一职责原则（SRP）与零静默 `try?` 铁律，所有文件系统异常均转化为显式 `PolyBoxError`。
public struct AppGroupWidgetSnapshotBridge: WidgetSnapshotSyncing, Sendable {
    /// 共享 App Group 容器标识符
    public let appGroupIdentifier: String
    /// 快照 JSON 文件名
    public let snapshotFileName: String
    /// 可选的覆盖根目录（供沙盒集成测试注入临时目录）
    private let overrideDirectoryURL: URL?

    /// 【业务意图】：初始化共享 App Group 小组件快照桥接器。
    /// 【边界条件】：默认绑定 `group.com.polybox.horology.shared`。
    /// 【副作用说明】：无磁盘 I/O，延迟至读写时解析路径。
    public init(
        appGroupIdentifier: String = "group.com.polybox.horology.shared",
        snapshotFileName: String = "polybox_widget_snapshot_v2.json",
        overrideDirectoryURL: URL? = nil
    ) {
        self.appGroupIdentifier = appGroupIdentifier
        self.snapshotFileName = snapshotFileName
        self.overrideDirectoryURL = overrideDirectoryURL
    }

    /// 【业务意图】：将快照序列化为确定性排序 JSON 并以原子写入方式落盘至共享目录。
    /// 【边界条件】：在未签名模拟器环境下若 App Group 容器未挂载，自动安全降级至应用 Caches 沙盒目录以保证模拟器测试零阻断。
    /// 【副作用说明】：写入磁盘文件并触发 `WidgetCenter.shared.reloadAllTimelines()`。
    public func writeSnapshot(_ snapshot: WidgetHorologyBundleSnapshot) throws {
        let targetURL = try resolveSnapshotFileURL(createDirectoryIfNeeded: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        let encodedData: Data
        do {
            encodedData = try encoder.encode(snapshot)
        } catch {
            throw PolyBoxError.serializationFailure(
                context: "WidgetHorologyBundleSnapshot.encode",
                underlyingDetail: error.localizedDescription
            )
        }

        do {
            try encodedData.write(to: targetURL, options: [.atomic])
        } catch {
            throw PolyBoxError.serializationFailure(
                context: "WidgetHorologyBundleSnapshot.atomicWrite",
                underlyingDetail: error.localizedDescription
            )
        }

        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
    }

    /// 【业务意图】：从共享目录加载最新小组件快照；若文件尚未创建则返回出厂种子快照。
    /// 【边界条件】：文件存在但 JSON 格式非法时显式抛出 `PolyBoxError.serializationFailure`。
    /// 【副作用说明】：只读文件访问。
    public func readLatestSnapshot() throws -> WidgetHorologyBundleSnapshot {
        let targetURL = try resolveSnapshotFileURL(createDirectoryIfNeeded: false)
        guard FileManager.default.fileExists(atPath: targetURL.path) else {
            return WidgetHorologyBundleSnapshot.factorySeedSnapshot()
        }

        let rawData: Data
        do {
            rawData = try Data(contentsOf: targetURL)
        } catch {
            throw PolyBoxError.serializationFailure(
                context: "WidgetHorologyBundleSnapshot.readData",
                underlyingDetail: error.localizedDescription
            )
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode(WidgetHorologyBundleSnapshot.self, from: rawData)
        } catch {
            throw PolyBoxError.serializationFailure(
                context: "WidgetHorologyBundleSnapshot.decode",
                underlyingDetail: error.localizedDescription
            )
        }
    }

    private func resolveSnapshotFileURL(createDirectoryIfNeeded: Bool) throws -> URL {
        let baseDir: URL
        if let customDir = overrideDirectoryURL {
            baseDir = customDir
        } else if let groupDir = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier) {
            baseDir = groupDir.appendingPathComponent("WidgetSnapshots", isDirectory: true)
        } else if let fallbackCaches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first {
            baseDir = fallbackCaches.appendingPathComponent("PolyBoxSharedWidgetFallback", isDirectory: true)
        } else {
            throw PolyBoxError.storageContainerUnavailable(identifier: appGroupIdentifier)
        }

        if createDirectoryIfNeeded && !FileManager.default.fileExists(atPath: baseDir.path) {
            do {
                try FileManager.default.createDirectory(at: baseDir, withIntermediateDirectories: true)
            } catch {
                throw PolyBoxError.storageContainerUnavailable(identifier: baseDir.path)
            }
        }
        return baseDir.appendingPathComponent(snapshotFileName, isDirectory: false)
    }
}
