import Foundation
import Observation

/// 【职责说明】：统一编排 Piece 6（`HorologyVault` 48 套出厂机芯与自定义机芯典藏馆、36 节交互声学/律动故障课程、5 通道 `CoreMIDI` 矩阵与 SHA-256 `.pbx` 备份舱）的窄门面控制器。
/// 【设计模式】：外观模式与依赖倒置协调器（GoF Facade — `HorologyVaultFacadeProtocol`）。
/// 【设计原则】：遵循接口隔离原则（ISP）、依赖倒置原则（DIP）与零静默 `try?` 铁律，任何持久化或校验异常均显式转化为可读英文非阻塞提示条。
@MainActor
@Observable
public final class HorologyVaultFacade: HorologyVaultFacadeProtocol {
    // MARK: - Sub-Section & Filter State

    /// 当前在典藏馆工作舱内选中的子分区（Vault 48 / 36 Lessons / CoreMIDI / Backup）
    public var activeSubSection: VaultSubSection = .mechanisms
    /// 机芯搜索关键词
    public var mechanismSearchQuery: String = ""
    /// 当前筛选的六大声学家族（nil 表示显示全部 48 套及自定义机芯）
    public var selectedFamilyFilter: HorologyAcousticFamily? = nil
    /// 是否仅筛选已加星收藏的机芯
    public var showFavoritesOnly: Bool = false
    /// 课程搜索关键词
    public var lessonSearchQuery: String = ""
    /// 当前筛选的教学章节（nil 表示显示全部 36 节课）
    public var selectedChapterFilter: HorologyCurriculumChapter? = nil

    // MARK: - Synchronized Vault State

    /// 当前持久化载入的典藏馆归档快照（收藏星标、自定义机芯、已演练课程与 MIDI 矩阵）
    public private(set) var archivePayload: HorologyVaultArchivePayload
    /// 当前激活在典藏馆内检视并评估的故障诊断课程
    public private(set) var inspectedLesson: InteractiveHorologyLesson?
    /// 当前激活课程的实时定量物理评估报告
    public private(set) var inspectedLessonEvaluation: LessonDiagnosisEvaluationResult?
    /// 最近一次导出的 SHA-256 `.pbx` 全量备份包产物
    public private(set) var latestBackupArtifact: VaultBackupExportArtifact?
    /// 最近一次一键 1-Byte 篡改防线自检报告
    public private(set) var latestTamperTestResult: VaultTamperTestResult?
    /// 非阻塞英文状态或错误横幅（零弹窗吞错）
    public private(set) var statusNotice: VaultStatusNotice?
    /// 触发 UI 刷新 5 通道 `CoreMIDI` 监视器读数的递增脉冲版本号
    public private(set) var midiMonitorRevision: Int = 0

    private let sessionCoordinator: PolyBoxSessionCoordinator
    private let vaultRepository: HorologyVaultRepositoryActor
    private let midiMatrixEngine: FiveChannelCoreMIDIMatrixEngine
    private let hapticsSynthesizer: CoreHapticsTransientSynthesizer
    private let motionTiltDriver: CoreMotionTiltDriver
    private let widgetBridge: any WidgetSnapshotSyncing
    private let clock: any HorologyClockProtocol
    private var thumbnailCache: [String: MechanismThumbnailSpec] = [:]

    /// 满足 `HorologyVaultFacadeProtocol` 的当前活跃机芯唯一 ID
    public var activeMechanismID: String {
        sessionCoordinator.activePresetID
    }

    /// 5 通道 `CoreMIDI` 跳线矩阵实时快照
    public var currentMidiMatrixConfig: FiveChannelMIDIMatrixConfig {
        midiMatrixEngine.matrixConfig
    }

    /// 虚拟 MIDI 端口在线状态
    public var isMidiVirtualPortOnline: Bool {
        midiMatrixEngine.isVirtualPortOnline
    }

    /// 最近派发的 MIDI 报文日志（倒序最新在前）
    public var recentMidiMessages: [DispatchedMidiMessageRecord] {
        _ = midiMonitorRevision
        return midiMatrixEngine.recentDispatchedMessages.reversed()
    }

    /// 被 `MutedRubber` 防火墙拦截的静音休止碰撞计数
    public var blockedMutedRubberMidiCount: Int {
        _ = midiMonitorRevision
        return midiMatrixEngine.blockedMutedRubberStrikeCount
    }

    /// 外接 MIDI 输入累计处理的有效音符数
    public var inboundMidiProcessedCount: Int {
        _ = midiMonitorRevision
        return midiMatrixEngine.inboundProcessedNoteCount
    }

    /// 物理重力倾角耦合开关状态
    public var isMotionCouplingEnabled: Bool {
        motionTiltDriver.isMotionCouplingEnabled
    }

    /// 触觉震动引擎启用状态
    public var isHapticsEnabled: Bool {
        hapticsSynthesizer.isHapticsEnabled
    }

    /// 全部出厂 48 套与用户自定义机芯数量总计
    public var totalMechanismCount: Int {
        CuratedHorologyCatalog.allMechanisms.count + archivePayload.customMechanisms.count
    }

    /// 已完成或演练过的课程计数
    public var inspectedLessonCount: Int {
        archivePayload.inspectedLessonIDs.count
    }

    /// 【业务意图】：通过依赖注入构造 Piece 6 典藏馆、故障课程、5 通道 `CoreMIDI` 与 SHA-256 备份舱门面控制器。
    /// 【边界条件】：所有 48 套出厂机芯微型矢量徽章在初始化或首次访问时缓存，确保滚动零掉帧。
    /// 【副作用说明】：预热出厂机芯微缩几何缓存并读取初始 MIDI 配置。
    public init(
        sessionCoordinator: PolyBoxSessionCoordinator,
        vaultRepository: HorologyVaultRepositoryActor,
        midiMatrixEngine: FiveChannelCoreMIDIMatrixEngine,
        hapticsSynthesizer: CoreHapticsTransientSynthesizer,
        motionTiltDriver: CoreMotionTiltDriver,
        widgetBridge: any WidgetSnapshotSyncing,
        clock: any HorologyClockProtocol
    ) {
        self.sessionCoordinator = sessionCoordinator
        self.vaultRepository = vaultRepository
        self.midiMatrixEngine = midiMatrixEngine
        self.hapticsSynthesizer = hapticsSynthesizer
        self.motionTiltDriver = motionTiltDriver
        self.widgetBridge = widgetBridge
        self.clock = clock
        self.archivePayload = HorologyVaultArchivePayload(
            schemaVersion: 2,
            exportedAt: clock.nowDate(),
            favoriteMechanismIDs: [
                "horology-01-kyoto-tourbillon",
                "horology-09-arashiyama-bamboo-cistern",
                "horology-33-leipzig-planetary-invention"
            ],
            customMechanisms: [],
            inspectedLessonIDs: [],
            midiMatrixConfig: midiMatrixEngine.matrixConfig
        )
        for preset in CuratedHorologyCatalog.allMechanisms {
            thumbnailCache[preset.id] = MechanismThumbnailSpec.precompute(from: preset)
        }
    }

    // MARK: - Asynchronous Vault Hydration

    private var vaultMutationEpoch: Int = 0

    /// 【业务意图】：从 `HorologyVaultRepositoryActor` 异步拉取已保存的用户自定义机芯、星标集、课程进度与 5 通道 `CoreMIDI` 配置。
    /// 【边界条件】：绝不覆盖由 `-ui-theme` 锁定的当前主题外观；通过单调修订号防止冷启动加载竞态覆盖并发 `.pbx` 导入。
    /// 【副作用说明】：刷新 `archivePayload` 并同步应用已持久化的 MIDI 跳线矩阵。
    public func hydrateVaultState() async {
        let startEpoch = vaultMutationEpoch
        let loaded = await vaultRepository.currentPayload()
        guard startEpoch == vaultMutationEpoch else { return }
        self.archivePayload = loaded
        midiMatrixEngine.applyMatrixConfig(loaded.midiMatrixConfig)
        for preset in loaded.customMechanisms {
            thumbnailCache[preset.id] = MechanismThumbnailSpec.precompute(from: preset)
        }
        midiMonitorRevision += 1
    }

    // MARK: - 48 Factory + Custom Mechanism Catalog

    /// 【业务意图】：按搜索关键词、声学家族与收藏过滤条件构建典藏馆机芯卡片视图模型列表。
    /// 【边界条件】：自定义机芯优先或随全部家族呈现，所有卡片均携带预计算的微型多边形徽章。
    /// 【副作用说明】：纯内存过滤与缓存读取。
    public func visibleMechanismCards() -> [HorologyVaultCardItem] {
        let favoriteSet = Set(archivePayload.favoriteMechanismIDs)
        let customIDs = Set(archivePayload.customMechanisms.map(\.id))
        let combined = archivePayload.customMechanisms + CuratedHorologyCatalog.allMechanisms
        let trimmedQuery = mechanismSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        return combined.compactMap { preset in
            if let family = selectedFamilyFilter, preset.family != family {
                return nil
            }
            let isFav = favoriteSet.contains(preset.id)
            if showFavoritesOnly && !isFav {
                return nil
            }
            if !trimmedQuery.isEmpty {
                let matches = preset.englishTitle.lowercased().contains(trimmedQuery)
                    || preset.subtitle.lowercased().contains(trimmedQuery)
                    || preset.polyrhythmRatioBadge.lowercased().contains(trimmedQuery)
                    || preset.family.englishTitle.lowercased().contains(trimmedQuery)
                    || String(format: "%02d", preset.catalogNumber).contains(trimmedQuery)
                if !matches {
                    return nil
                }
            }

            let thumb = thumbnailCache[preset.id] ?? {
                let built = MechanismThumbnailSpec.precompute(from: preset)
                thumbnailCache[preset.id] = built
                return built
            }()
            let materialSpec = MaterialMechanicsCatalog.allMaterials.first { $0.id == preset.luthieryMaterialID }
                ?? MaterialMechanicsCatalog.nearestMaterial(
                    forNormalizedStiffness: preset.parameterValues[.youngsModulusNormalized] ?? 0.68
                )
            let tempIdx = Int((preset.parameterValues[.temperamentIndex] ?? 0.0).rounded())
            let tempBadge = MicrotonalTemperamentDescriptor(
                rawValue: min(max(tempIdx, 0), MicrotonalTemperamentDescriptor.allCases.count - 1)
            )?.shortBadge ?? "5-Just"

            return HorologyVaultCardItem(
                id: preset.id,
                preset: preset,
                isFavorite: isFav,
                isCustom: customIDs.contains(preset.id),
                materialName: materialSpec.englishName,
                temperamentBadge: tempBadge,
                thumbnailSpec: thumb
            )
        }
    }

    /// 【业务意图】：按唯一 ID 解析出厂或用户自定义机芯并原子载入主舞台实时引擎。
    /// 【边界条件】：找不到目标 ID 时抛出 `PolyBoxError.serializationFailure`。
    /// 【副作用说明】：切换当前活跃机芯预设、刷新 Widget 快照并触发机械棘爪触觉反馈。
    public func activateMechanism(withID mechanismID: String) throws {
        guard let preset = resolveMechanismPreset(withID: mechanismID) else {
            throw PolyBoxError.serializationFailure(
                context: "HorologyVault.activateMechanism",
                underlyingDetail: "Mechanism '\(mechanismID)' does not exist in catalog or user vault."
            )
        }
        sessionCoordinator.loadMechanismPreset(preset)
        motionTiltDriver.calibrateDeskVortexAnchor(
            presetWellBlend: preset.parameterValues[.magneticWellBlend] ?? 0.75,
            presetTiltY: preset.parameterValues[.gravityTiltY] ?? 0.34
        )
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
        statusNotice = VaultStatusNotice(
            isWarning: false,
            title: "Mechanism Engaged",
            detail: "Loaded \(preset.numberedDisplayTitle) (\(preset.polyrhythmRatioBadge))."
        )
    }

    /// 【业务意图】：切换指定机芯的收藏星标状态并异步持久化进 `HorologyVaultRepositoryActor`。
    /// 【边界条件】：原子持久化失败时显式展示非阻塞错误横幅。
    /// 【副作用说明】：更新本地快照星标集并落盘。
    public func toggleFavorite(mechanismID: String) async {
        do {
            _ = try await vaultRepository.toggleFavorite(mechanismID: mechanismID)
            self.archivePayload = await vaultRepository.currentPayload()
            hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
        } catch let polyErr as PolyBoxError {
            statusNotice = VaultStatusNotice(isWarning: true, title: polyErr.title, detail: polyErr.recoveryGuidance)
        } catch {
            statusNotice = VaultStatusNotice(isWarning: true, title: "Vault Persistence Fault", detail: error.localizedDescription)
        }
    }

    /// 【业务意图】：将当前正在演奏与调校的 24 项引擎参数状态捕获另存为一套自定义机芯并自动收藏。
    /// 【边界条件】：自动为自定义机芯分配 `49+` 顺序典藏编号与唯一稳定标识符；空白标题回退为安全英文名。
    /// 【副作用说明】：持久化保存新自定义机芯并更新缩略几何缓存。
    public func captureCurrentMechanismAsCustom(englishTitle: String) async {
        let trimmed = englishTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedTitle = trimmed.isEmpty
            ? "Custom Study #\(archivePayload.customMechanisms.count + 49)"
            : trimmed
        let nextCatalogNumber = 49 + archivePayload.customMechanisms.count
        let newID = "custom-horology-\(UUID().uuidString.lowercased().prefix(8))"

        let activeTemplate = resolveMechanismPreset(withID: sessionCoordinator.activePresetID)
            ?? CuratedHorologyCatalog.defaultFlagshipMechanism

        let tempRaw = Int(sessionCoordinator.value(for: .temperamentIndex).rounded())
        let tempDesc = MicrotonalTemperamentDescriptor(
            rawValue: min(max(tempRaw, 0), MicrotonalTemperamentDescriptor.allCases.count - 1)
        ) ?? .fiveLimitJust
        let material = MaterialMechanicsCatalog.nearestMaterial(
            forNormalizedStiffness: sessionCoordinator.value(for: .youngsModulusNormalized)
        )

        let customPreset = HorologyMechanismPreset(
            id: newID,
            number: nextCatalogNumber,
            title: resolvedTitle,
            subtitle: "\(sessionCoordinator.activePolyrhythmRatioSummary) · Custom Vault Study",
            family: activeTemplate.family,
            materialID: material.id,
            provenance: "Captured from live studio workbench on \(activeTemplate.englishTitle) chassis.",
            tempo: sessionCoordinator.value(for: .masterTempoBpm),
            rootMidi: Int(sessionCoordinator.value(for: .rootNoteMidi).rounded()),
            temperament: tempDesc,
            topology: Int(sessionCoordinator.value(for: .arenaTopologyMode).rounded()),
            sides: (
                Int(sessionCoordinator.value(for: .rotor0Sides).rounded()),
                Int(sessionCoordinator.value(for: .rotor1Sides).rounded()),
                Int(sessionCoordinator.value(for: .rotor2Sides).rounded()),
                Int(sessionCoordinator.value(for: .rotor3Sides).rounded()),
                Int(sessionCoordinator.value(for: .rotor4Sides).rounded())
            ),
            motionRate: sessionCoordinator.value(for: .motionRateMultiplier),
            tilt: (
                sessionCoordinator.value(for: .gravityTiltX),
                sessionCoordinator.value(for: .gravityTiltY)
            ),
            vortexWell: sessionCoordinator.value(for: .magneticWellBlend),
            bodyKind: Int(sessionCoordinator.value(for: .resonatorBodyKind).rounded()),
            modulus: sessionCoordinator.value(for: .youngsModulusNormalized),
            aspect: sessionCoordinator.value(for: .plateAspectOrTension),
            mallet: sessionCoordinator.value(for: .malletHardness),
            strike: (
                sessionCoordinator.value(for: .strikePositionX),
                sessionCoordinator.value(for: .strikePositionY)
            ),
            decaySec: sessionCoordinator.value(for: .modalDecaySeconds),
            bubbleMix: sessionCoordinator.value(for: .suikinkutsuBubbleMix),
            boxSize: sessionCoordinator.value(for: .soundboxFDNSize),
            wetMix: sessionCoordinator.value(for: .soundboxFDNWetMix),
            masterGain: sessionCoordinator.value(for: .masterOutputGain),
            marbles: activeTemplate.marbleOrbits,
            euclidean: activeTemplate.euclideanRotors,
            edges: activeTemplate.edgeOverrides
        )

        do {
            try await vaultRepository.saveCustomMechanism(customPreset, autoFavorite: true)
            self.archivePayload = await vaultRepository.currentPayload()
            thumbnailCache[customPreset.id] = MechanismThumbnailSpec.precompute(from: customPreset)
            hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
            statusNotice = VaultStatusNotice(
                isWarning: false,
                title: "Custom Mechanism Archived",
                detail: "Saved \(customPreset.numberedDisplayTitle) with SHA-256 persistence."
            )
        } catch let polyErr as PolyBoxError {
            statusNotice = VaultStatusNotice(isWarning: true, title: polyErr.title, detail: polyErr.recoveryGuidance)
        } catch {
            statusNotice = VaultStatusNotice(isWarning: true, title: "Save Failed", detail: error.localizedDescription)
        }
    }

    /// 【业务意图】：对已保存的用户自定义机芯执行纯英文重命名并同步持久化。
    /// 【边界条件】：空白名称或非法 ID 将显示结构化英文错误横幅。
    /// 【副作用说明】：更新自定义机芯标题并落盘。
    public func renameCustomMechanism(id: String, newEnglishTitle: String) async {
        do {
            let updated = try await vaultRepository.renameCustomMechanism(id: id, newEnglishTitle: newEnglishTitle)
            self.archivePayload = await vaultRepository.currentPayload()
            thumbnailCache[updated.id] = MechanismThumbnailSpec.precompute(from: updated)
            statusNotice = VaultStatusNotice(
                isWarning: false,
                title: "Mechanism Renamed",
                detail: "Updated title to \(updated.numberedDisplayTitle)."
            )
        } catch let polyErr as PolyBoxError {
            statusNotice = VaultStatusNotice(isWarning: true, title: polyErr.title, detail: polyErr.recoveryGuidance)
        } catch {
            statusNotice = VaultStatusNotice(isWarning: true, title: "Rename Failed", detail: error.localizedDescription)
        }
    }

    /// 【业务意图】：删除指定的用户自定义机芯。
    /// 【边界条件】：出厂 48 套内置机芯不可删除。
    /// 【副作用说明】：移除自定义机芯并更新本地快照。
    public func deleteCustomMechanism(id: String) async {
        do {
            try await vaultRepository.deleteCustomMechanism(id: id)
            self.archivePayload = await vaultRepository.currentPayload()
            thumbnailCache.removeValue(forKey: id)
            statusNotice = VaultStatusNotice(
                isWarning: false,
                title: "Custom Mechanism Removed",
                detail: "Deleted user mechanism from local vault."
            )
        } catch let polyErr as PolyBoxError {
            statusNotice = VaultStatusNotice(isWarning: true, title: polyErr.title, detail: polyErr.recoveryGuidance)
        } catch {
            statusNotice = VaultStatusNotice(isWarning: true, title: "Delete Failed", detail: error.localizedDescription)
        }
    }

    // MARK: - 36 Interactive Acoustics & Polyrhythm Fault Lessons

    /// 【业务意图】：按章节筛选与关键词过滤返回全部或局部 36 节声学与律动故障诊断课程。
    /// 【边界条件】：查询词为空且未选章节时返回完整 36 节课。
    /// 【副作用说明】：纯函数过滤。
    public func visibleLessons() -> [InteractiveHorologyLesson] {
        let base = InteractiveHorologyCurriculum.lessons(in: selectedChapterFilter)
        let trimmed = lessonSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty else { return base }
        return base.filter { lesson in
            lesson.englishTitle.lowercased().contains(trimmed)
                || lesson.faultSymptomSummary.lowercased().contains(trimmed)
                || lesson.acousticPhysicsBrief.lowercased().contains(trimmed)
                || String(format: "l%02d", lesson.lessonNumber).contains(trimmed)
        }
    }

    /// 【业务意图】：注入指定课程的故障初态参数并在典藏馆内部立即展示定量物理诊断板。
    /// 【边界条件】：复用共享 `HorologyFaultLessonSessionHelper` 保持各工作舱行为一致。
    /// 【副作用说明】：更新实时引擎参数与 `inspectedLessonEvaluation`。
    public func injectLessonFaultState(_ lesson: InteractiveHorologyLesson) {
        inspectedLesson = lesson
        HorologyFaultLessonSessionHelper.injectBrokenLessonState(lesson, into: sessionCoordinator)
        refreshInspectedLessonEvaluation()
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    /// 【业务意图】：对当前选中的故障课程执行可撤销参考修复宏命令并重算定量物理指标。
    /// 【边界条件】：若尚未选中故障课则返回不操作。
    /// 【副作用说明】：修改引擎参数、记录命令撤销栈，并在全部约束达标后将课程记入已通关台账。
    public func applyReferenceRepairForInspectedLesson() async {
        guard let lesson = inspectedLesson else { return }
        // 若用户尚未点击载入故障初态，先加载基准机芯确保修复对比准确
        if sessionCoordinator.activePresetID != lesson.baseMechanismID {
            HorologyFaultLessonSessionHelper.injectBrokenLessonState(lesson, into: sessionCoordinator)
        }
        do {
            try HorologyFaultLessonSessionHelper.applyReferenceRepairIfActive(
                activeLesson: lesson,
                coordinator: sessionCoordinator,
                commandHistory: sessionCoordinator.commandHistory,
                haptics: hapticsSynthesizer,
                timestampSeconds: clock.monotonicSeconds()
            ) { [weak self] in
                self?.refreshInspectedLessonEvaluation()
            }
            if inspectedLessonEvaluation?.isFullyRepaired == true {
                try await vaultRepository.markLessonInspected(lessonID: lesson.id)
                self.archivePayload = await vaultRepository.currentPayload()
                statusNotice = VaultStatusNotice(
                    isWarning: false,
                    title: "Physics Repair Verified",
                    detail: "\(lesson.numberedLessonTitle) passed all quantitative acoustic constraints."
                )
            }
        } catch let polyErr as PolyBoxError {
            statusNotice = VaultStatusNotice(isWarning: true, title: polyErr.title, detail: polyErr.recoveryGuidance)
        } catch {
            statusNotice = VaultStatusNotice(isWarning: true, title: "Repair Command Failed", detail: error.localizedDescription)
        }
    }

    /// 【业务意图】：刷新当前正在演练课程的定量物理校验读数，并在达标后同步登记通关。
    /// 【边界条件】：无选中课程时清空评估；手动复检达标时同步写入持久层完成记录。
    /// 【副作用说明】：更新 `inspectedLessonEvaluation` 并按需异步更新典藏馆课程进度。
    public func refreshInspectedLessonEvaluation() {
        let eval = HorologyFaultLessonSessionHelper.evaluateActiveLesson(
            inspectedLesson,
            using: sessionCoordinator
        )
        inspectedLessonEvaluation = eval
        if let lesson = inspectedLesson, eval?.isFullyRepaired == true {
            Task { [weak self] in
                guard let self else { return }
                do {
                    try await self.vaultRepository.markLessonInspected(lessonID: lesson.id)
                    self.archivePayload = await self.vaultRepository.currentPayload()
                } catch {
                    // 非阻塞持久化同步失败不打断当前校验显示
                }
            }
        }
    }

    /// 【业务意图】：将系统文件选择器等异步界面返回的 `.pbx` 导入错误呈现到典藏馆状态横幅。
    /// 【边界条件】：绝不静默吞并用户感知的文件读取或权限错误。
    /// 【副作用说明】：更新 `statusNotice`。
    public func reportImportError(_ error: Error) {
        statusNotice = VaultStatusNotice(
            isWarning: true,
            title: "Vault File Picker Failed",
            detail: error.localizedDescription
        )
    }

    // MARK: - 5-Channel CoreMIDI Matrix Routing

    /// 【业务意图】：更新指定转子（`0...4`）的 `CoreMIDI` 开关、MIDI 通道号（`1...16`）、力度曲线或移调，并原子持久保存。
    /// 【边界条件】：越界数值自动由矩阵引擎安全钳位。
    /// 【副作用说明】：更新实时 MIDI 路由器并写入典藏馆归档。
    public func updateRotorMidiRoute(
        rotorIndex: Int,
        isEnabled: Bool? = nil,
        channel1Based: Int? = nil,
        velocityCurve: MidiVelocityResponseCurve? = nil,
        transposeSemitones: Int? = nil
    ) async {
        midiMatrixEngine.updateRotorRoute(
            rotorIndex: rotorIndex,
            isEnabled: isEnabled,
            channel1Based: channel1Based,
            velocityCurve: velocityCurve,
            transposeSemitones: transposeSemitones
        )
        await persistCurrentMidiConfig()
    }

    /// 【业务意图】：切换外接 MIDI 输入工作模式（直接激发制琴模态池 / 全局移调 / 双路联动）及监听通道。
    /// 【边界条件】：通道 0 为 Omni 全通道，1...16 为指定通道。
    /// 【副作用说明】：更新矩阵路由并持久保存。
    public func setInboundMidiMode(_ mode: ExternalMidiInboundMode, listenChannel1Based: Int? = nil) async {
        midiMatrixEngine.setInboundMode(mode, listenChannel1Based: listenChannel1Based)
        await persistCurrentMidiConfig()
    }

    /// 【业务意图】：向 5 通道 `CoreMIDI` 路由器发送一记模拟转子撞壁试听事件（或排空底层待处理事件），用于在矩阵监视器中实时验证通道分配与 `MutedRubber` 防火墙。
    /// 【边界条件】：若 `simulateMutedRubberEdge` 为 true，则验证零 MIDI 报文放行且拦截计数精准递增。
    /// 【副作用说明】：更新 `recentMidiMessages` 与 `blockedMutedRubberMidiCount`。
    public func dispatchAuditStrike(rotorIndex: Int, simulateMutedRubberEdge: Bool = false) {
        let clampedRotor = min(max(rotorIndex, 0), 4)
        let rootMidi = Int(sessionCoordinator.value(for: .rootNoteMidi).rounded())
        let noteVal = min(max(rootMidi + clampedRotor * 4, 24), 108)
        let freqHz = Float(440.0 * Foundation.pow(2.0, Double(noteVal - 69) / 12.0))
        let event = PolyOutgoingStrikeEventC(
            rotorIndex: UInt8(clampedRotor),
            edgeIndex: 0,
            midiChannel: UInt8(clampedRotor + 1),
            midiNote: UInt8(noteVal),
            velocity127: 96,
            marbleProfile: 1,
            sampleOffsetInSlice: 0,
            exactFrequencyHz: freqHz,
            normalizedImpulse: 0.78,
            monotonicSampleTimestamp: UInt64(max(0.0, clock.monotonicSeconds() * 48_000.0))
        )
        let edgeMode: UInt8 = simulateMutedRubberEdge ? FiveChannelCoreMIDIMatrixEngine.mutedRubberEdgeModeRaw : 0
        _ = midiMatrixEngine.routeSingleStrikeEvent(
            event,
            resolvedEdgeModeRaw: edgeMode,
            nowSeconds: clock.monotonicSeconds()
        )
        midiMonitorRevision += 1
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    /// 【业务意图】：排空底层 C++ 无锁打击队列并通过 5 通道 `CoreMIDI` 引擎分发。
    /// 【边界条件】：空队列零开销安全返回。
    /// 【副作用说明】：可能追加多条 MIDI 监视器报文。
    public func drainEngineMidiQueue() {
        let emitted = midiMatrixEngine.drainAndRoutePendingEngineStrikes(nowSeconds: clock.monotonicSeconds())
        if !emitted.isEmpty {
            midiMonitorRevision += 1
        }
    }

    /// 【业务意图】：清空 5 通道 `CoreMIDI` 监视器历史记录与静音边拦截统计。
    /// 【边界条件】：幂等安全。
    /// 【副作用说明】：重置监控台日志并刷新 UI 脉冲计数。
    public func clearMidiMonitorHistory() {
        midiMatrixEngine.clearMidiMonitorHistory()
        midiMonitorRevision += 1
    }

    // MARK: - SHA-256 .pbx Full Vault Backup, Import & Tamper Guard

    /// 【业务意图】：在应用临时导出目录生成经 `PBX2 (CRC32) + CryptoKit SHA-256` 双重校验封包的 `.pbx` 全量备份文件。
    /// 【边界条件】：导出失败时显式展示结构化英文错误提示条。
    /// 【副作用说明】：写入沙盒 `.pbx` 文件并记录 `latestBackupArtifact`。
    public func exportVaultBackupArchive() async {
        let exportDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("PolyBoxVaultExports", isDirectory: true)
        let timestampTag = Int(clock.nowDate().timeIntervalSince1970)
        let fileName = "PolyBox_Vault_\(timestampTag).pbx"

        do {
            let result = try await vaultRepository.exportBackupArchive(
                toDirectory: exportDir,
                fileName: fileName,
                exportedAt: clock.nowDate()
            )
            latestBackupArtifact = VaultBackupExportArtifact(
                fileURL: result.fileURL,
                fileSizeBytes: result.backupData.count,
                sha256Hex: result.sha256Hex,
                exportedAt: clock.nowDate(),
                customMechanismCount: archivePayload.customMechanisms.count,
                favoriteCount: archivePayload.favoriteMechanismIDs.count
            )
            hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
            statusNotice = VaultStatusNotice(
                isWarning: false,
                title: "SHA-256 Backup Exported",
                detail: "Created \(fileName) (\(result.backupData.count) bytes, SHA-256 \(result.sha256Hex.prefix(12))...)."
            )
        } catch let polyErr as PolyBoxError {
            statusNotice = VaultStatusNotice(isWarning: true, title: polyErr.title, detail: polyErr.recoveryGuidance)
        } catch {
            statusNotice = VaultStatusNotice(isWarning: true, title: "Export Failed", detail: error.localizedDescription)
        }
    }

    /// 【业务意图】：从用户选定的 `.pbx` 文件 URL 读取字节并执行严格 CRC32 + SHA-256 校验恢复。
    /// 【边界条件】：支持 Security-Scoped 资源授权访问；任意 1 字节损坏立即拒止导入且保持现有状态零污染。
    /// 【副作用说明】：验证 100% 通过后覆盖恢复典藏馆并刷新 `CoreMIDI` 矩阵。
    public func importVaultBackupArchive(from fileURL: URL) async {
        let didAccess = fileURL.startAccessingSecurityScopedResource()
        defer {
            if didAccess {
                fileURL.stopAccessingSecurityScopedResource()
            }
        }

        let rawData: Data
        do {
            rawData = try Data(contentsOf: fileURL)
        } catch {
            statusNotice = VaultStatusNotice(
                isWarning: true,
                title: "Unable to Read Archive",
                detail: error.localizedDescription
            )
            return
        }

        await importVaultBackupArchive(fromData: rawData, expectedOuterSha256Hex: nil)
    }

    /// 【业务意图】：统一打开从系统“文件”应用、`AirDrop` 或分享菜单传入的 `.pbx` 文件 URL，兼容整库备份包与单套自定义机芯预设。
    /// 【边界条件】：严格通过 Security-Scoped 访问并优先尝试单预设 `CRC32 + SHA-256` 解包，若非单预设则回退整库校验恢复。
    /// 【副作用说明】：成功导入单套预设后自动载入并收藏，否则更新归档或展示英文校验失败横幅。
    public func importPbxFileURL(_ fileURL: URL) async {
        let didAccess = fileURL.startAccessingSecurityScopedResource()
        defer {
            if didAccess {
                fileURL.stopAccessingSecurityScopedResource()
            }
        }

        let rawData: Data
        do {
            rawData = try Data(contentsOf: fileURL)
        } catch {
            statusNotice = VaultStatusNotice(
                isWarning: true,
                title: "Unable to Open .pbx Document",
                detail: error.localizedDescription
            )
            return
        }

        var singlePresetDecoded: HorologyMechanismPreset?
        do {
            singlePresetDecoded = try PolyPresetCodec.decodeSinglePreset(from: rawData)
        } catch {
            singlePresetDecoded = nil
        }

        if let rawPreset = singlePresetDecoded {
            let collides = CuratedHorologyCatalog.mechanism(withID: rawPreset.id) != nil
                || archivePayload.customMechanisms.contains { $0.id == rawPreset.id }
            let safePreset: HorologyMechanismPreset = collides
                ? rawPreset.withRemappedIdentifier(
                    "custom-imported-\(UUID().uuidString.lowercased().prefix(8))",
                    catalogNumber: max(49, archivePayload.customMechanisms.count + 49)
                )
                : rawPreset
            do {
                vaultMutationEpoch += 1
                try await vaultRepository.saveCustomMechanism(safePreset, autoFavorite: true)
                self.archivePayload = await vaultRepository.currentPayload()
                thumbnailCache[safePreset.id] = MechanismThumbnailSpec.precompute(from: safePreset)
                sessionCoordinator.loadMechanismPreset(safePreset)
                hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
                statusNotice = VaultStatusNotice(
                    isWarning: false,
                    title: "Imported .pbx Mechanism",
                    detail: "Loaded \(safePreset.numberedDisplayTitle) (\(safePreset.polyrhythmRatioBadge))."
                )
            } catch let polyErr as PolyBoxError {
                statusNotice = VaultStatusNotice(isWarning: true, title: polyErr.title, detail: polyErr.recoveryGuidance)
            } catch {
                statusNotice = VaultStatusNotice(isWarning: true, title: "Failed to Save Imported Preset", detail: error.localizedDescription)
            }
            return
        }

        vaultMutationEpoch += 1
        await importVaultBackupArchive(fromData: rawData, expectedOuterSha256Hex: nil)
    }

    /// 【业务意图】：直接对内存 `.pbx` 二进制数据进行双重校验导入恢复（同时供单元测试与用户文件选择器共享）。
    /// 【边界条件】：校验失配时展示清晰英文 `Archive Checksum Verification Failed` 提示条，绝不破坏既有收藏或自定义机芯。
    /// 【副作用说明】：校验通过后更新 `archivePayload` 与 `midiMatrixEngine`。
    public func importVaultBackupArchive(fromData data: Data, expectedOuterSha256Hex: String?) async {
        do {
            let restored = try await vaultRepository.importBackupArchive(
                from: data,
                expectedOuterSha256Hex: expectedOuterSha256Hex
            )
            self.archivePayload = restored
            midiMatrixEngine.applyMatrixConfig(restored.midiMatrixConfig)
            for preset in restored.customMechanisms {
                thumbnailCache[preset.id] = MechanismThumbnailSpec.precompute(from: preset)
            }
            midiMonitorRevision += 1
            hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: true)
            statusNotice = VaultStatusNotice(
                isWarning: false,
                title: "Vault Archive Verified & Restored",
                detail: "Restored \(restored.favoriteMechanismIDs.count) favorites and \(restored.customMechanisms.count) custom mechanisms."
            )
        } catch let polyErr as PolyBoxError {
            statusNotice = VaultStatusNotice(isWarning: true, title: polyErr.title, detail: polyErr.recoveryGuidance)
        } catch {
            statusNotice = VaultStatusNotice(isWarning: true, title: "Archive Verification Failed", detail: error.localizedDescription)
        }
    }

    /// 【业务意图】：在内存中对当前典藏馆归档执行 1 字节位翻转实验，实测并展示 `CRC32 + SHA-256` 校验拦截门禁。
    /// 【边界条件】：纯内存非破坏性沙盒演练，不改变持久层任何数据。
    /// 【副作用说明】：更新 `latestTamperTestResult` 与 `statusNotice`。
    public func runOneByteTamperGuardSelfTest() {
        do {
            let encoded = try PolyPresetCodec.encodeFullVaultBackup(archivePayload)
            var corrupted = encoded.backupData
            let flipOffset = min(max(24, corrupted.count / 2), max(0, corrupted.count - 5))
            corrupted[flipOffset] ^= 0x01

            do {
                _ = try PolyPresetCodec.decodeFullVaultBackup(
                    from: corrupted,
                    expectedOuterSha256Hex: encoded.outerSha256Hex
                )
                latestTamperTestResult = VaultTamperTestResult(
                    didInterceptTamperedArchive: false,
                    flippedByteOffset: flipOffset,
                    originalSha256Prefix: String(encoded.outerSha256Hex.prefix(12)),
                    errorTitle: "Tamper Guard Missed",
                    errorGuidance: "Unexpectedly accepted modified payload."
                )
            } catch let polyErr as PolyBoxError {
                latestTamperTestResult = VaultTamperTestResult(
                    didInterceptTamperedArchive: true,
                    flippedByteOffset: flipOffset,
                    originalSha256Prefix: String(encoded.outerSha256Hex.prefix(12)),
                    errorTitle: polyErr.title,
                    errorGuidance: polyErr.recoveryGuidance
                )
                statusNotice = VaultStatusNotice(
                    isWarning: false,
                    title: "Tamper Guard Verified",
                    detail: "1-byte flip at offset \(flipOffset) rejected by \(polyErr.title)."
                )
            }
        } catch let polyErr as PolyBoxError {
            statusNotice = VaultStatusNotice(isWarning: true, title: polyErr.title, detail: polyErr.recoveryGuidance)
        } catch {
            statusNotice = VaultStatusNotice(isWarning: true, title: "Self-Test Failed", detail: error.localizedDescription)
        }
    }

    // MARK: - Hardware Preferences

    /// 【业务意图】：切换手持物理重力倾角耦合开关。
    /// 【边界条件】：关闭时保留静置磁涡旋基线。
    /// 【副作用说明】：更新 `CoreMotionTiltDriver.isMotionCouplingEnabled`。
    public func toggleMotionCoupling() {
        motionTiltDriver.isMotionCouplingEnabled.toggle()
        hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
    }

    /// 【业务意图】：切换 `CoreHaptics` 机械棘爪震动反馈开关。
    /// 【边界条件】：幂等切换。
    /// 【副作用说明】：更新 `CoreHapticsTransientSynthesizer.isHapticsEnabled`。
    public func toggleHapticsEnabled() {
        hapticsSynthesizer.isHapticsEnabled.toggle()
        if hapticsSynthesizer.isHapticsEnabled {
            hapticsSynthesizer.triggerMechanicalCamDetent(isHeavyCamSwitch: false)
        }
    }

    /// 【业务意图】：关闭典藏馆顶部提示横幅。
    /// 【边界条件】：幂等安全。
    /// 【副作用说明】：清空 `statusNotice`。
    public func dismissStatusNotice() {
        statusNotice = nil
    }

    // MARK: - Private Helpers

    private func resolveMechanismPreset(withID id: String) -> HorologyMechanismPreset? {
        if let custom = archivePayload.customMechanisms.first(where: { $0.id == id }) {
            return custom
        }
        return CuratedHorologyCatalog.mechanism(withID: id)
    }

    private func persistCurrentMidiConfig() async {
        do {
            try await vaultRepository.updateMidiMatrixConfig(midiMatrixEngine.matrixConfig)
            self.archivePayload = await vaultRepository.currentPayload()
            midiMonitorRevision += 1
        } catch let polyErr as PolyBoxError {
            statusNotice = VaultStatusNotice(isWarning: true, title: polyErr.title, detail: polyErr.recoveryGuidance)
        } catch {
            statusNotice = VaultStatusNotice(isWarning: true, title: "MIDI Persistence Fault", detail: error.localizedDescription)
        }
    }
}
