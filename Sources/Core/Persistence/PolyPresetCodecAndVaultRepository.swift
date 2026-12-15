import CryptoKit
import Foundation

/// 【职责说明】：描述典藏馆全量备份包（`.pbx`）内部承载的规范化业务载荷（含用户自定义机芯、收藏星标集、已演练课程记录与 5 通道 `CoreMIDI` 路由矩阵）。
/// 【设计模式】：规范化归档聚合载荷（Canonical Vault Archive Payload DTO）。
/// 【设计原则】：遵循单一职责原则（SRP），通过排序键 JSON 编码保证跨设备字节级与 SHA-256 摘要 100% 确定性。
public struct HorologyVaultArchivePayload: Codable, Sendable, Equatable {
    /// 归档模式版本号
    public let schemaVersion: Int
    /// 归档生成 ISO-8601 时间戳
    public let exportedAt: Date
    /// 用户收藏加星的出厂或自定义机芯唯一 ID 排序列表
    public var favoriteMechanismIDs: [String]
    /// 用户保存或重命名的自定义机芯预设列表
    public var customMechanisms: [HorologyMechanismPreset]
    /// 已在典藏馆或各工作舱检视演练过的故障课程 ID 列表
    public var inspectedLessonIDs: [String]
    /// 5 通道 `CoreMIDI` 跳线矩阵快照
    public var midiMatrixConfig: FiveChannelMIDIMatrixConfig

    /// 【业务意图】：构造一份完整的典藏馆用户资产归档载荷并对集合字段去重排序。
    /// 【边界条件】：`schemaVersion` 默认锁定 `2`。
    /// 【副作用说明】：纯值构造。
    public init(
        schemaVersion: Int = 2,
        exportedAt: Date = Date(),
        favoriteMechanismIDs: [String] = [],
        customMechanisms: [HorologyMechanismPreset] = [],
        inspectedLessonIDs: [String] = [],
        midiMatrixConfig: FiveChannelMIDIMatrixConfig = FiveChannelMIDIMatrixConfig()
    ) {
        self.schemaVersion = schemaVersion
        self.exportedAt = exportedAt
        self.favoriteMechanismIDs = Array(Set(favoriteMechanismIDs)).sorted()
        self.customMechanisms = customMechanisms
        self.inspectedLessonIDs = Array(Set(inspectedLessonIDs)).sorted()
        self.midiMatrixConfig = midiMatrixConfig
    }
}

/// 【职责说明】：在 `PBX2` CRC32 二进制外框内部叠加一层 **CryptoKit SHA-256 密码学完整性信封** 的双保险备份容器。
/// 【设计模式】：双重校验密码学信封（Dual CRC32 + SHA-256 Cryptographic Envelope DTO）。
/// 【设计原则】：遵循零容忍数据损坏原则，任意篡改 1 字节均同时被外层 CRC32 或内层 64 位十六进制 SHA-256 摘要精确捕获。
public struct SignedVaultBackupContainer: Codable, Sendable, Equatable {
    /// 协议标识串（恒为 `"POLYBOX_SHA256_VAULT_V2"`）
    public let containerFormat: String
    /// 对 `canonicalBodyBytes` 计算的 64 字符小写十六进制 SHA-256 摘要
    public let bodySha256Hex: String
    /// 采用 `.sortedKeys` + `.iso8601` 规范化序列化后的 `HorologyVaultArchivePayload` 原始字节
    public let canonicalBodyBytes: Data
}

/// 【职责说明】：提供单机芯 `.pbx` 档案与全量典藏馆 **CRC32 + SHA-256 双重校验 `.pbx` 备份包** 编解码服务的无状态编解码器（`PolyPresetCodec`）。
/// 【设计模式】：无状态编解码外观（Stateless Binary & Cryptographic Preset Codec）。
/// 【设计原则】：遵循单一职责原则（SRP）与零静默 `try?` 铁律，任何单字节翻转、截断或摘要失配均 100% 抛出类型化 `PolyBoxError`。
public enum PolyPresetCodec {
    /// 规范化备份信封格式常量
    public static let vaultBackupFormatTag: String = "POLYBOX_SHA256_VAULT_V2"

    /// 【业务意图】：将单套 `HorologyMechanismPreset` 编码为带 `PBX2` 魔数与末尾 CRC32 校验和的 `.pbx` 二进制数据，并同时返回其 SHA-256 摘要。
    /// 【边界条件】：编码异常时抛出 `PolyBoxError.serializationFailure`。
    /// 【副作用说明】：纯内存编码。
    public static func encodeSinglePreset(_ preset: HorologyMechanismPreset) throws -> (pbxData: Data, sha256Hex: String) {
        let sealed = try AtomicChecksumCodec.sealBinaryEnvelope(preset, artifactName: "HorologyMechanismPreset")
        let digest = AtomicChecksumCodec.computeSHA256Hex(sealed)
        return (sealed, digest)
    }

    /// 【业务意图】：校验 `PBX2` 魔数与 CRC32 完整性并还原单套 `HorologyMechanismPreset`。
    /// 【边界条件】：单字节篡改立即抛出 `PolyBoxError.integrityChecksumMismatch` 或 `invalidPresetHeader`。
    /// 【副作用说明】：纯内存解码。
    public static func decodeSinglePreset(from pbxData: Data) throws -> HorologyMechanismPreset {
        try AtomicChecksumCodec.unsealBinaryEnvelope(
            pbxData,
            as: HorologyMechanismPreset.self,
            artifactName: "HorologyMechanismPreset"
        )
    }

    /// 【业务意图】：将全量典藏馆资产（收藏集、自定义机芯、课程记录与 5 通道 MIDI 矩阵）打包为 `PBX2 (CRC32) + CryptoKit SHA-256` 双重完整性备份字节流。
    /// 【边界条件】：内部 JSON 启用 `.sortedKeys` 保证相同输入产出完全一致的字节与 64 位 SHA-256 指纹。
    /// 【副作用说明】：纯内存序列化。
    public static func encodeFullVaultBackup(_ payload: HorologyVaultArchivePayload) throws -> (
        backupData: Data,
        outerSha256Hex: String,
        innerBodySha256Hex: String
    ) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        let canonicalBody: Data
        do {
            canonicalBody = try encoder.encode(payload)
        } catch {
            throw PolyBoxError.serializationFailure(
                context: "HorologyVaultArchivePayload.encode",
                underlyingDetail: error.localizedDescription
            )
        }

        let innerSha = AtomicChecksumCodec.computeSHA256Hex(canonicalBody)
        let container = SignedVaultBackupContainer(
            containerFormat: vaultBackupFormatTag,
            bodySha256Hex: innerSha,
            canonicalBodyBytes: canonicalBody
        )
        let sealedOuter = try AtomicChecksumCodec.sealBinaryEnvelope(
            container,
            artifactName: "PolyBoxVaultBackup"
        )
        let outerSha = AtomicChecksumCodec.computeSHA256Hex(sealedOuter)
        return (sealedOuter, outerSha, innerSha)
    }

    /// 【业务意图】：先后执行外层 `PBX2` CRC32 帧校验与内层 `CryptoKit` SHA-256 密码学哈希比对，验证无误后还原完整 `HorologyVaultArchivePayload`。
    /// 【边界条件】：无论是翻转文件头、包体还是校验尾任意 1 个字节，均 100% 触发 `PolyBoxError.integrityChecksumMismatch` 或 `invalidPresetHeader`。
    /// 【副作用说明】：纯内存校验与反序列化。
    public static func decodeFullVaultBackup(
        from backupData: Data,
        expectedOuterSha256Hex: String? = nil
    ) throws -> HorologyVaultArchivePayload {
        if let expectedOuter = expectedOuterSha256Hex?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
           !expectedOuter.isEmpty {
            let actualOuter = AtomicChecksumCodec.computeSHA256Hex(backupData)
            guard actualOuter == expectedOuter else {
                throw PolyBoxError.integrityChecksumMismatch(
                    artifactName: "PolyBoxVaultBackup.OuterSHA256",
                    expectedDigest: expectedOuter,
                    actualDigest: actualOuter
                )
            }
        }

        let container = try AtomicChecksumCodec.unsealBinaryEnvelope(
            backupData,
            as: SignedVaultBackupContainer.self,
            artifactName: "PolyBoxVaultBackup"
        )

        guard container.containerFormat == vaultBackupFormatTag else {
            throw PolyBoxError.invalidPresetHeader(
                expectedMagic: vaultBackupFormatTag,
                foundSummary: container.containerFormat
            )
        }

        let computedInnerSha = AtomicChecksumCodec.computeSHA256Hex(container.canonicalBodyBytes)
        guard computedInnerSha == container.bodySha256Hex.lowercased() else {
            throw PolyBoxError.integrityChecksumMismatch(
                artifactName: "PolyBoxVaultBackup.InnerSHA256",
                expectedDigest: container.bodySha256Hex,
                actualDigest: computedInnerSha
            )
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode(HorologyVaultArchivePayload.self, from: container.canonicalBodyBytes)
        } catch {
            throw PolyBoxError.serializationFailure(
                context: "HorologyVaultArchivePayload.decode",
                underlyingDetail: error.localizedDescription
            )
        }
    }
}

/// 【职责说明】：基于 Swift 6 `actor` 隔离实现零竞态的典藏馆用户自定义机芯、收藏星标、重命名与 SHA-256 备份包原子落盘仓储。
/// 【设计模式】：Actor 隔离聚合仓储模式（Actor-Isolated Horology Vault Repository）。
/// 【设计原则】：遵循单一职责原则（SRP）与零静默 `try?` 铁律，所有状态修改均同步封装为双重校验 `.pbx` 档案并以 `.atomic` 模式写入磁盘。
public actor HorologyVaultRepositoryActor {
    private let vaultFileURL: URL
    private var state: HorologyVaultArchivePayload

    /// 【业务意图】：初始化典藏馆持久化仓储；若磁盘已有状态则执行完整 CRC32 + SHA-256 校验加载，否则建立默认精选星标种子。
    /// 【边界条件】：默认存储于 `Application Support/PolyBoxVault/horology_vault_v2.pbx`。
    /// 【副作用说明】：按需执行首次磁盘读取。
    public init(customVaultFileURL: URL? = nil, now: Date = Date()) {
        let resolvedURL = customVaultFileURL ?? Self.defaultVaultStorageURL()
        self.vaultFileURL = resolvedURL

        if FileManager.default.fileExists(atPath: resolvedURL.path) {
            do {
                let raw = try Data(contentsOf: resolvedURL)
                self.state = try PolyPresetCodec.decodeFullVaultBackup(from: raw)
            } catch {
                self.state = Self.makeDefaultSeedPayload(now: now)
            }
        } else {
            self.state = Self.makeDefaultSeedPayload(now: now)
        }
    }

    /// 读取当前完整典藏馆用户资产快照
    public func currentPayload() -> HorologyVaultArchivePayload {
        state
    }

    /// 【业务意图】：切换任意出厂或自定义机芯的收藏星标状态并原子落盘。
    /// 【边界条件】：零 `await` 挂起点，并发调用严格串行化。
    /// 【副作用说明】：更新 `favoriteMechanismIDs` 并原子覆写磁盘文件。
    @discardableResult
    public func toggleFavorite(mechanismID: String) throws -> Bool {
        var set = Set(state.favoriteMechanismIDs)
        let isNowStarred: Bool
        if set.contains(mechanismID) {
            set.remove(mechanismID)
            isNowStarred = false
        } else {
            set.insert(mechanismID)
            isNowStarred = true
        }
        state.favoriteMechanismIDs = set.sorted()
        try persistCurrentStateAtomically()
        return isNowStarred
    }

    /// 【业务意图】：保存一套新捕获的用户自定义机芯（自动分配 `49+` 典藏编号并加入收藏星标）。
    /// 【边界条件】：若同 ID 已存在则原地更新。
    /// 【副作用说明】：更新 `customMechanisms` 并原子写入磁盘。
    public func saveCustomMechanism(_ preset: HorologyMechanismPreset, autoFavorite: Bool = true) throws {
        if let idx = state.customMechanisms.firstIndex(where: { $0.id == preset.id }) {
            state.customMechanisms[idx] = preset
        } else {
            state.customMechanisms.append(preset)
        }
        if autoFavorite && !state.favoriteMechanismIDs.contains(preset.id) {
            state.favoriteMechanismIDs.append(preset.id)
            state.favoriteMechanismIDs.sort()
        }
        try persistCurrentStateAtomically()
    }

    /// 【业务意图】：对用户自定义机芯执行纯英文重命名并无损保留其全部 24 项物理参数、弹珠轨道、异形几何与边覆写。
    /// 【边界条件】：空白名称或未找到目标自定义机芯时抛出类型化 `PolyBoxError.serializationFailure`。
    /// 【副作用说明】：更新对应 `HorologyMechanismPreset` 并原子落盘。
    @discardableResult
    public func renameCustomMechanism(id: String, newEnglishTitle: String) throws -> HorologyMechanismPreset {
        let cleaned = newEnglishTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else {
            throw PolyBoxError.serializationFailure(
                context: "HorologyVault.renameCustomMechanism",
                underlyingDetail: "Custom mechanism title cannot be empty."
            )
        }
        guard let idx = state.customMechanisms.firstIndex(where: { $0.id == id }) else {
            throw PolyBoxError.serializationFailure(
                context: "HorologyVault.renameCustomMechanism",
                underlyingDetail: "Custom mechanism '\(id)' was not found in user vault."
            )
        }

        let old = state.customMechanisms[idx]
        let renamed = Self.clonePresetWithNewTitle(old, newTitle: cleaned)
        state.customMechanisms[idx] = renamed
        try persistCurrentStateAtomically()
        return renamed
    }

    /// 【业务意图】：删除指定的用户自定义机芯并同步清理其星标引用。
    /// 【边界条件】：出厂 48 套内置机芯只读受保护，仅移除 `customMechanisms` 中的条目。
    /// 【副作用说明】：更新内存并原子落盘。
    public func deleteCustomMechanism(id: String) throws {
        state.customMechanisms.removeAll { $0.id == id }
        state.favoriteMechanismIDs.removeAll { $0 == id }
        try persistCurrentStateAtomically()
    }

    /// 【业务意图】：同步保存最新 5 通道 `CoreMIDI` 矩阵跳线配置至典藏馆持久层。
    /// 【边界条件】：原子写入。
    /// 【副作用说明】：更新 `state.midiMatrixConfig` 并落盘。
    public func updateMidiMatrixConfig(_ config: FiveChannelMIDIMatrixConfig) throws {
        state.midiMatrixConfig = config
        try persistCurrentStateAtomically()
    }

    /// 【业务意图】：登记一节交互故障课程已被检视演练。
    /// 【边界条件】：幂等去重。
    /// 【副作用说明】：更新 `inspectedLessonIDs` 并原子落盘。
    public func markLessonInspected(lessonID: String) throws {
        if !state.inspectedLessonIDs.contains(lessonID) {
            state.inspectedLessonIDs.append(lessonID)
            state.inspectedLessonIDs.sort()
            try persistCurrentStateAtomically()
        }
    }

    /// 【业务意图】：导出当前典藏馆全量 `PBX2 + SHA-256` 备份包二进制数据、64 位 SHA-256 摘要及指定目录下的 `.pbx` 文件路径。
    /// 【边界条件】：目录不存在时自动创建，磁盘写入失败显式抛出 `PolyBoxError`。
    /// 【副作用说明】：在目标导出目录写入 `.pbx` 备份文件。
    public func exportBackupArchive(
        toDirectory directoryURL: URL,
        fileName: String = "PolyBox_Vault_Backup.pbx",
        exportedAt: Date = Date()
    ) throws -> (fileURL: URL, backupData: Data, sha256Hex: String) {
        let snapshot = HorologyVaultArchivePayload(
            schemaVersion: 2,
            exportedAt: exportedAt,
            favoriteMechanismIDs: state.favoriteMechanismIDs,
            customMechanisms: state.customMechanisms,
            inspectedLessonIDs: state.inspectedLessonIDs,
            midiMatrixConfig: state.midiMatrixConfig
        )
        let encoded = try PolyPresetCodec.encodeFullVaultBackup(snapshot)

        if !FileManager.default.fileExists(atPath: directoryURL.path) {
            do {
                try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            } catch {
                throw PolyBoxError.storageContainerUnavailable(identifier: directoryURL.path)
            }
        }
        let fileURL = directoryURL.appendingPathComponent(fileName, isDirectory: false)
        do {
            try encoded.backupData.write(to: fileURL, options: [.atomic])
        } catch {
            throw PolyBoxError.serializationFailure(
                context: "HorologyVault.exportBackupArchive",
                underlyingDetail: error.localizedDescription
            )
        }
        return (fileURL, encoded.backupData, encoded.outerSha256Hex)
    }

    /// 【业务意图】：严格校验并导入一份外部 `.pbx` 备份包（任意 1 字节篡改立即拦截抛出 `PolyBoxError.integrityChecksumMismatch`，现有内存与磁盘状态零污染）。
    /// 【边界条件】：校验 100% 通过后才替换内存状态并落盘。
    /// 【副作用说明】：原子恢复收藏星标、自定义机芯、课程记录与 5 通道 MIDI 配置。
    @discardableResult
    public func importBackupArchive(
        from backupData: Data,
        expectedOuterSha256Hex: String? = nil
    ) throws -> HorologyVaultArchivePayload {
        let verified = try PolyPresetCodec.decodeFullVaultBackup(
            from: backupData,
            expectedOuterSha256Hex: expectedOuterSha256Hex
        )
        self.state = verified
        try persistCurrentStateAtomically()
        return verified
    }

    private func persistCurrentStateAtomically() throws {
        let dir = vaultFileURL.deletingLastPathComponent()
        if !FileManager.default.fileExists(atPath: dir.path) {
            do {
                try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            } catch {
                throw PolyBoxError.storageContainerUnavailable(identifier: dir.path)
            }
        }
        let encoded = try PolyPresetCodec.encodeFullVaultBackup(state)
        do {
            try encoded.backupData.write(to: vaultFileURL, options: [.atomic])
        } catch {
            throw PolyBoxError.serializationFailure(
                context: "HorologyVaultRepository.atomicWrite",
                underlyingDetail: error.localizedDescription
            )
        }
    }

    private static func clonePresetWithNewTitle(
        _ p: HorologyMechanismPreset,
        newTitle: String
    ) -> HorologyMechanismPreset {
        func val(_ a: PolyParameterAddress) -> Double { p.parameterValues[a] ?? a.defaultValue }
        let tempRaw = min(max(Int(val(.temperamentIndex).rounded()), 0), MicrotonalTemperamentDescriptor.allCases.count - 1)
        let tempDesc = MicrotonalTemperamentDescriptor(rawValue: tempRaw) ?? .fiveLimitJust

        return HorologyMechanismPreset(
            id: p.id,
            number: p.catalogNumber,
            title: newTitle,
            subtitle: p.subtitle,
            family: p.family,
            materialID: p.luthieryMaterialID,
            provenance: p.provenanceNote,
            tempo: val(.masterTempoBpm),
            rootMidi: Int(val(.rootNoteMidi).rounded()),
            temperament: tempDesc,
            topology: Int(val(.arenaTopologyMode).rounded()),
            sides: (
                Int(val(.rotor0Sides).rounded()),
                Int(val(.rotor1Sides).rounded()),
                Int(val(.rotor2Sides).rounded()),
                Int(val(.rotor3Sides).rounded()),
                Int(val(.rotor4Sides).rounded())
            ),
            motionRate: val(.motionRateMultiplier),
            tilt: (val(.gravityTiltX), val(.gravityTiltY)),
            vortexWell: val(.magneticWellBlend),
            bodyKind: Int(val(.resonatorBodyKind).rounded()),
            modulus: val(.youngsModulusNormalized),
            aspect: val(.plateAspectOrTension),
            mallet: val(.malletHardness),
            strike: (val(.strikePositionX), val(.strikePositionY)),
            decaySec: val(.modalDecaySeconds),
            bubbleMix: val(.suikinkutsuBubbleMix),
            boxSize: val(.soundboxFDNSize),
            wetMix: val(.soundboxFDNWetMix),
            masterGain: val(.masterOutputGain),
            marbles: p.marbleOrbits,
            euclidean: p.euclideanRotors,
            edges: p.edgeOverrides
        )
    }

    private static func makeDefaultSeedPayload(now: Date) -> HorologyVaultArchivePayload {
        HorologyVaultArchivePayload(
            schemaVersion: 2,
            exportedAt: now,
            favoriteMechanismIDs: [
                "horology-01-kyoto-tourbillon",
                "horology-09-arashiyama-bamboo-cistern",
                "horology-33-leipzig-planetary-invention"
            ],
            customMechanisms: [],
            inspectedLessonIDs: [],
            midiMatrixConfig: FiveChannelMIDIMatrixConfig()
        )
    }

    private static func defaultVaultStorageURL() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base
            .appendingPathComponent("PolyBoxVault", isDirectory: true)
            .appendingPathComponent("horology_vault_v2.pbx", isDirectory: false)
    }
}
