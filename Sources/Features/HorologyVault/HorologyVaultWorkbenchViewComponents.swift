import SwiftUI

/// 【职责说明】：渲染 Piece 6 典藏馆顶部的旗舰级“当前激活机芯陈列焦点舞台”（`HorologyActiveMechanismShowcaseBanner`），展示放大版预计算多边形几何转子、机芯编号与名称、复合拍比、声学材质律制及 `TEMPO / VOICES / BODY / DECAY` 四项紧凑等宽遥测读数。
/// 【设计模式】：焦点展示陈列卡组件（Active Mechanism Showcase Banner View）。
/// 【设计原则】：遵循单一职责原则（SRP）与 `Canvas` 零数学运算铁律，直接复用 `MechanismMicroPolygonBadgeCanvas` 并保持紧凑高度以确保首屏卡片列表与 `vault.loadButton.*` 依然清晰露出。
public struct HorologyActiveMechanismShowcaseBanner: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    private let item: HorologyVaultCardItem
    private let isCompact: Bool

    /// 【业务意图】：绑定当前激活或聚焦的机芯卡片条目构造主推机芯陈列焦点舞台。
    /// 【边界条件】：自动按 `isCompact` 调整放大转子尺寸与字号，双主题下均保持高对比可读性。
    /// 【副作用说明】：纯视图构造。
    public init(item: HorologyVaultCardItem, isCompact: Bool) {
        self.item = item
        self.isCompact = isCompact
    }

    /// 渲染自适应焦点展示台：iPhone 压缩为超紧凑激活遥测条，iPad 左右并排展示转子与四联遥测消除右半留白
    public var body: some View {
        let palette = themeFactory.palette
        let preset = item.preset
        let tempoValue = preset.parameterValues[.masterTempoBpm] ?? 96.0
        let rotorVoices = max(1, item.thumbnailSpec.rings.count)
        let bodyReadout = PolyParameterAddress.resonatorBodyKind
            .formattedReadout(for: preset.parameterValues[.resonatorBodyKind] ?? 1.0)
            .uppercased()
        let decaySeconds = preset.parameterValues[.modalDecaySeconds] ?? 2.40
        let catalogTag = item.isCustom ? "CUSTOM #\(preset.catalogNumber)" : String(format: "#%02d", preset.catalogNumber)

        Group {
            if isCompact {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(palette.accentCeladonPhosphor.swiftUIColor)
                            .frame(width: 6, height: 6)
                        Text("ACTIVE \(catalogTag) \(preset.englishTitle.uppercased())")
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.2, weight: .bold))
                            .foregroundStyle(palette.inkPrimary.swiftUIColor)
                            .lineLimit(1)
                            .minimumScaleFactor(0.78)
                        Spacer(minLength: 4)
                        Text(preset.polyrhythmRatioBadge)
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.6, weight: .bold))
                            .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                            .horologicalTelemetryPill(horizontalPadding: 6, verticalPadding: 2)
                    }

                    HStack(spacing: 5) {
                        compactInlineMetricPill(String(format: "%.0f BPM", tempoValue), accent: palette.accentTourbillonBrass.swiftUIColor)
                        compactInlineMetricPill("\(rotorVoices) ROTOR\(rotorVoices == 1 ? "" : "S")", accent: palette.accentCeladonPhosphor.swiftUIColor)
                        compactInlineMetricPill(bodyReadout, accent: palette.inkPrimary.swiftUIColor)
                        compactInlineMetricPill(String(format: "%.2fs", decaySeconds), accent: palette.accentCopperHarmonic.swiftUIColor)
                    }
                }
            } else {
                HStack(alignment: .center, spacing: 14) {
                    HStack(alignment: .center, spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(palette.chassisVoid.swiftUIColor)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(palette.accentTourbillonBrass.swiftUIColor.opacity(0.45), lineWidth: 1.1)
                                )
                            MechanismMicroPolygonBadgeCanvas(spec: item.thumbnailSpec, isActive: true)
                                .scaleEffect(1.18)
                        }
                        .frame(width: 64, height: 64)

                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                Text("ACTIVE MECHANISM")
                                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.2, weight: .bold))
                                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                                Text(catalogTag)
                                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.5, weight: .bold))
                                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                                Text(preset.polyrhythmRatioBadge)
                                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                                    .horologicalTelemetryPill(horizontalPadding: 7, verticalPadding: 2)
                            }

                            Text(preset.englishTitle)
                                .font(PolyLayoutTokens.instrumentTitleFont(size: 17.5))
                                .foregroundStyle(palette.inkPrimary.swiftUIColor)
                                .lineLimit(1)
                                .minimumScaleFactor(0.82)

                            Text("\(item.materialName) · \(item.temperamentBadge)")
                                .font(PolyLayoutTokens.controlLabelFont(size: 11.2, weight: .medium))
                                .foregroundStyle(palette.inkSecondary.swiftUIColor)
                                .lineLimit(1)
                                .minimumScaleFactor(0.84)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    HStack(spacing: 6) {
                        showcaseTelemetryCell(
                            label: "TEMPO",
                            value: String(format: "%.0f BPM", tempoValue),
                            accent: palette.accentTourbillonBrass.swiftUIColor,
                            palette: palette
                        )
                        showcaseTelemetryCell(
                            label: "VOICES",
                            value: "\(rotorVoices) ROTOR\(rotorVoices == 1 ? "" : "S")",
                            accent: palette.accentCeladonPhosphor.swiftUIColor,
                            palette: palette
                        )
                        showcaseTelemetryCell(
                            label: "BODY",
                            value: bodyReadout,
                            accent: palette.inkPrimary.swiftUIColor,
                            palette: palette
                        )
                        showcaseTelemetryCell(
                            label: "DECAY",
                            value: String(format: "%.2fs", decaySeconds),
                            accent: palette.accentCopperHarmonic.swiftUIColor,
                            palette: palette
                        )
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .horologicalBezel(
            isElevatedCard: true,
            cornerRadius: isCompact ? 12 : 14,
            innerPadding: isCompact ? 7 : 11
        )
        .phosphorGlow(
            accent: palette.accentTourbillonBrass,
            isIlluminated: true,
            cornerRadius: isCompact ? 12 : 14
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("vault.activeShowcaseBanner")
    }

    private func compactInlineMetricPill(_ value: String, accent: Color) -> some View {
        Text(value)
            .font(PolyLayoutTokens.telemetryReadoutFont(size: 9.2, weight: .bold))
            .foregroundStyle(accent)
            .lineLimit(1)
            .minimumScaleFactor(0.76)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 5)
            .padding(.vertical, 3)
            .horologicalChipSurface(
                isSelected: false,
                inactiveIsPanelSurface: true,
                cornerRadius: 6
            )
    }

    private func showcaseTelemetryCell(
        label: String,
        value: String,
        accent: Color,
        palette: PolyThemePalette
    ) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 8.4, weight: .bold))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)
                .lineLimit(1)
            Text(value)
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.2, weight: .bold))
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.76)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 7)
        .padding(.vertical, 6)
        .horologicalChipSurface(
            isSelected: false,
            inactiveIsPanelSurface: true,
            cornerRadius: 8
        )
    }
}

/// 【职责说明】：渲染 Piece 6 内的 5 通道 `CoreMIDI` 虚拟端口跳线矩阵、外接键盘路由切换器与实时十六进制报文防火墙监视面板。
/// 【设计模式】：子面板视图组件（5-Channel CoreMIDI Patch Matrix Subpanel）。
/// 【设计原则】：遵循单一职责原则（SRP）与响应式零截断准则，确保 393pt iPhone 与 iPad 双端按钮触控尺寸均 `>= 44×44pt`。
public struct HorologyVaultMidiMatrixPanel: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    @Bindable private var facade: HorologyVaultFacade
    private let isCompact: Bool

    /// 【业务意图】：绑定典藏馆门面构造 5 通道 `CoreMIDI` 矩阵控制面板。
    /// 【边界条件】：根据 `isCompact` 自动在单行与双行控制条之间自适应排布。
    /// 【副作用说明】：纯视图声明。
    public init(facade: HorologyVaultFacade, isCompact: Bool) {
        self.facade = facade
        self.isCompact = isCompact
    }

    /// 渲染虚拟 MIDI 端口状态、入站模式选择、5 转子通道矩阵行与实时监视器日志
    public var body: some View {
        let palette = themeFactory.palette
        let config = facade.currentMidiMatrixConfig

        VStack(alignment: .leading, spacing: 10) {
            virtualPortHeaderCard(config: config, palette: palette)

            ForEach(config.rotorRoutes) { route in
                rotorRouteRow(route: route, palette: palette)
            }

            midiMonitorLogCard(palette: palette)
        }
    }

    private func virtualPortHeaderCard(config: FiveChannelMIDIMatrixConfig, palette: PolyThemePalette) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text("5-CHANNEL COREMIDI PATCH MATRIX")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)

                Spacer(minLength: 4)

                Text(facade.isMidiVirtualPortOnline ? "PORT ONLINE" : "IN-MEMORY BUS")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                    .foregroundStyle(
                        facade.isMidiVirtualPortOnline
                            ? palette.accentCeladonPhosphor.swiftUIColor
                            : palette.accentTourbillonBrass.swiftUIColor
                    )
                    .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 3)
            }

            HorologyFlowLayout(horizontalSpacing: 6, verticalSpacing: 6) {
                ForEach(ExternalMidiInboundMode.allCases) { mode in
                    let isSelected = (config.inboundMode == mode)
                    Button {
                        Task {
                            await facade.setInboundMidiMode(mode)
                        }
                    } label: {
                        Text(mode.displayTitle)
                            .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: .semibold))
                            .foregroundStyle(isSelected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
                            .padding(.horizontal, 11)
                            .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                            .horologicalChipSurface(isSelected: isSelected, cornerRadius: 9)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("vault.midi.inboundMode.\(mode.rawValue)")
                }

                Button {
                    facade.dispatchAuditStrike(rotorIndex: 0, simulateMutedRubberEdge: false)
                } label: {
                    Text("Test R1 Strike")
                        .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: .semibold))
                        .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                        .padding(.horizontal, 11)
                        .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                        .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("vault.midi.auditionButton")

                Button {
                    facade.dispatchAuditStrike(rotorIndex: 0, simulateMutedRubberEdge: true)
                } label: {
                    Text("Test Muted Guard")
                        .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: .semibold))
                        .foregroundStyle(palette.accentCopperHarmonic.swiftUIColor)
                        .padding(.horizontal, 11)
                        .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                        .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                }
                .buttonStyle(.plain)
            }
        }
        .horologicalBezel(isElevatedCard: true, cornerRadius: 14, innerPadding: 10)
    }

    private func rotorRouteRow(route: RotorMIDIChannelRoute, palette: PolyThemePalette) -> some View {
        let rotorColor = themeFactory.accentToken(forRotorIndex: route.rotorIndex).swiftUIColor

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Button {
                    Task {
                        await facade.updateRotorMidiRoute(
                            rotorIndex: route.rotorIndex,
                            isEnabled: !route.isEnabled
                        )
                    }
                } label: {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(route.isEnabled ? rotorColor : palette.mutedRubberBumper.swiftUIColor)
                            .frame(width: 8, height: 8)
                        Text("ROTOR \(route.rotorIndex + 1)")
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.5, weight: .bold))
                        Text(route.isEnabled ? "ON" : "MUTE")
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                    }
                    .foregroundStyle(
                        route.isEnabled ? palette.inkPrimary.swiftUIColor : palette.inkDisabled.swiftUIColor
                    )
                    .padding(.horizontal, 10)
                    .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("vault.midi.rotorToggle.\(route.rotorIndex)")

                Spacer(minLength: 4)

                HStack(spacing: 4) {
                    Button {
                        let prevCh = max(1, route.midiChannel1Based - 1)
                        Task {
                            await facade.updateRotorMidiRoute(rotorIndex: route.rotorIndex, channel1Based: prevCh)
                        }
                    } label: {
                        Image(systemName: "minus")
                            .font(.system(size: 12.0, weight: .bold))
                            .foregroundStyle(palette.inkPrimary.swiftUIColor)
                            .frame(
                                width: PolyLayoutTokens.minimumHitTargetDimension,
                                height: PolyLayoutTokens.minimumHitTargetDimension
                            )
                            .horologicalChipSurface(isSelected: false, cornerRadius: 8)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("vault.midi.rotorChannelMinus.\(route.rotorIndex)")

                    Text("CH \(route.midiChannel1Based)")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 12.0, weight: .bold))
                        .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                        .frame(minWidth: 46)

                    Button {
                        let nextCh = min(16, route.midiChannel1Based + 1)
                        Task {
                            await facade.updateRotorMidiRoute(rotorIndex: route.rotorIndex, channel1Based: nextCh)
                        }
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 12.0, weight: .bold))
                            .foregroundStyle(palette.inkPrimary.swiftUIColor)
                            .frame(
                                width: PolyLayoutTokens.minimumHitTargetDimension,
                                height: PolyLayoutTokens.minimumHitTargetDimension
                            )
                            .horologicalChipSurface(isSelected: false, cornerRadius: 8)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("vault.midi.rotorChannelPlus.\(route.rotorIndex)")
                }
            }

            HStack(spacing: 6) {
                ForEach(MidiVelocityResponseCurve.allCases) { curve in
                    let isSelected = (route.velocityCurve == curve)
                    Button {
                        Task {
                            await facade.updateRotorMidiRoute(rotorIndex: route.rotorIndex, velocityCurve: curve)
                        }
                    } label: {
                        Text(curve.shortTitle)
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                            .foregroundStyle(isSelected ? palette.onBrassInk.swiftUIColor : palette.inkSecondary.swiftUIColor)
                            .frame(maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                            .horologicalChipSurface(isSelected: isSelected, cornerRadius: 8)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .horologicalBezel(isElevatedCard: true, cornerRadius: 12, innerPadding: 10)
    }

    private func midiMonitorLogCard(palette: PolyThemePalette) -> some View {
        let messages = Array(facade.recentMidiMessages.prefix(8))

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text("MIDI FIREWALL MONITOR")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)

                Spacer(minLength: 4)

                Text("MUTED BLOCKED: \(facade.blockedMutedRubberMidiCount)")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                    .foregroundStyle(palette.accentCopperHarmonic.swiftUIColor)
                    .horologicalTelemetryPill(horizontalPadding: 7, verticalPadding: 3)

                Button {
                    facade.clearMidiMonitorHistory()
                } label: {
                    Text("Clear")
                        .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: .semibold))
                        .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        .padding(.horizontal, 10)
                        .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                        .horologicalChipSurface(isSelected: false, cornerRadius: 8)
                }
                .buttonStyle(.plain)
            }

            if messages.isEmpty {
                Text("Tap Test R1 Strike or run Kinetic Arena to inspect 5-channel MIDI packets and MutedRubber zero-leak firewall counts.")
                    .font(PolyLayoutTokens.controlLabelFont(size: 11.5))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(messages) { msg in
                        Text(msg.hexMonitorReadout)
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .medium))
                            .foregroundStyle(
                                msg.isNoteOn
                                    ? palette.accentCeladonPhosphor.swiftUIColor
                                    : palette.inkSecondary.swiftUIColor
                            )
                            .lineLimit(1)
                    }
                }
            }
        }
        .horologicalBezel(isElevatedCard: false, cornerRadius: 12, innerPadding: 10)
    }
}

/// 【职责说明】：渲染 Piece 6 内的 `PBX2 + CryptoKit SHA-256` 全量备份导出/导入验证舱、1-Byte 篡改防线自检台与双主题/传感器硬件偏好控制台。
/// 【设计模式】：子面板视图组件（SHA-256 Vault Backup & Hardware Preferences Subpanel）。
/// 【设计原则】：遵循单一职责原则（SRP）与隐私零收集准则，向用户与 App Review 审核员直观展示离线密码学完整性校验与无账户纯本地架构。
public struct HorologyVaultBackupAndPrefsPanel: View {
    @Environment(\.polyThemeFactory) private var themeFactory
    @Bindable private var coordinator: PolyBoxSessionCoordinator
    @Bindable private var facade: HorologyVaultFacade
    private let isCompact: Bool
    private let onRequestImportArchive: () -> Void

    /// 【业务意图】：构造 SHA-256 备份与全球外观/传感器偏好设置面板。
    /// 【边界条件】：所有交互按钮均锁定 `>= 44pt` 最小触控尺寸。
    /// 【副作用说明】：纯视图声明。
    public init(
        coordinator: PolyBoxSessionCoordinator,
        facade: HorologyVaultFacade,
        isCompact: Bool,
        onRequestImportArchive: @escaping () -> Void
    ) {
        self.coordinator = coordinator
        self.facade = facade
        self.isCompact = isCompact
        self.onRequestImportArchive = onRequestImportArchive
    }

    /// 渲染 `.pbx` SHA-256 备份管理台、1-Byte 篡改拦截自检卡与双主题/传感器控制卡
    public var body: some View {
        let palette = themeFactory.palette

        VStack(alignment: .leading, spacing: 10) {
            sha256BackupCard(palette: palette)
            appearanceAndHardwareCard(palette: palette)
            offlinePrivacyCharterCard(palette: palette)
        }
    }

    private func sha256BackupCard(palette: PolyThemePalette) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("SHA-256 .PBX VAULT BACKUP")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
                Spacer(minLength: 4)
                Text("CRC32 + SHA-256")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .bold))
                    .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)
                    .horologicalTelemetryPill(horizontalPadding: 8, verticalPadding: 3)
            }

            HorologyFlowLayout(horizontalSpacing: 8, verticalSpacing: 8) {
                Button {
                    Task {
                        await facade.exportVaultBackupArchive()
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.up.doc.fill")
                        Text("Export .pbx Backup")
                    }
                    .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .semibold))
                    .foregroundStyle(palette.onBrassInk.swiftUIColor)
                    .padding(.horizontal, 12)
                    .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(isSelected: true, cornerRadius: 9)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("vault.backup.exportButton")

                Button(action: onRequestImportArchive) {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.down.doc.fill")
                        Text("Import .pbx")
                    }
                    .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .semibold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                    .padding(.horizontal, 12)
                    .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("vault.backup.importButton")

                Button {
                    facade.runOneByteTamperGuardSelfTest()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "checkmark.shield.fill")
                        Text("Verify 1-Byte Tamper Guard")
                    }
                    .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .semibold))
                    .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                    .padding(.horizontal, 12)
                    .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                    .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("vault.backup.tamperGuardButton")
            }

            if let artifact = facade.latestBackupArtifact {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("\(artifact.fileURL.lastPathComponent) · \(artifact.fileSizeBytes) B")
                            .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .semibold))
                            .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        Spacer(minLength: 4)
                        ShareLink(
                            item: artifact.fileURL,
                            subject: Text("PolyBox SHA-256 Vault Archive"),
                            message: Text("SHA-256: \(artifact.sha256Hex)")
                        ) {
                            HStack(spacing: 4) {
                                Image(systemName: "square.and.arrow.up")
                                Text("Share .pbx")
                            }
                            .font(PolyLayoutTokens.controlLabelFont(size: 11.5, weight: .semibold))
                            .foregroundStyle(palette.accentCeladonPhosphor.swiftUIColor)
                            .padding(.horizontal, 10)
                            .frame(minHeight: PolyLayoutTokens.minimumHitTargetDimension)
                            .horologicalChipSurface(isSelected: false, cornerRadius: 9)
                        }
                        .buttonStyle(.plain)
                    }

                    Text("SHA-256: \(artifact.sha256Hex)")
                        .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.0, weight: .medium))
                        .foregroundStyle(palette.inkSecondary.swiftUIColor)
                        .lineLimit(2)
                        .accessibilityIdentifier("vault.backup.sha256Readout")
                }
                .padding(8)
                .horologicalChipSurface(isSelected: false, cornerRadius: 10)
            }

            if let tamper = facade.latestTamperTestResult {
                HStack(spacing: 8) {
                    Image(systemName: tamper.didInterceptTamperedArchive ? "lock.shield.fill" : "exclamationmark.octagon.fill")
                        .foregroundStyle(
                            tamper.didInterceptTamperedArchive
                                ? palette.accentCeladonPhosphor.swiftUIColor
                                : palette.accentCopperHarmonic.swiftUIColor
                        )
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(tamper.errorTitle) (Flipped Byte #\(tamper.flippedByteOffset))")
                            .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .semibold))
                            .foregroundStyle(palette.inkPrimary.swiftUIColor)
                        Text(tamper.errorGuidance)
                            .font(PolyLayoutTokens.controlLabelFont(size: 11.0))
                            .foregroundStyle(palette.inkSecondary.swiftUIColor)
                            .lineLimit(2)
                    }
                }
                .padding(8)
                .horologicalChipSurface(isSelected: false, cornerRadius: 10)
            }
        }
        .horologicalBezel(isElevatedCard: true, cornerRadius: 14, innerPadding: 12)
    }

    private func appearanceAndHardwareCard(palette: PolyThemePalette) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("HOROLOGICAL CHASSIS & SENSORY PREFERENCES")
                .font(PolyLayoutTokens.telemetryReadoutFont(size: 10.5, weight: .bold))
                .foregroundStyle(palette.inkSecondary.swiftUIColor)

            HStack(spacing: 8) {
                themeChoiceButton(.smokedObsidian, id: "vault.prefs.themeDark", palette: palette)
                themeChoiceButton(.ceramicDaylight, id: "vault.prefs.themeLight", palette: palette)
            }

            HStack(spacing: 8) {
                hardwareToggleButton(
                    title: "Motion Gravity",
                    isEnabled: facade.isMotionCouplingEnabled,
                    symbol: "gyroscope",
                    palette: palette
                ) {
                    facade.toggleMotionCoupling()
                }

                hardwareToggleButton(
                    title: "CoreHaptics",
                    isEnabled: facade.isHapticsEnabled,
                    symbol: "hand.tap.fill",
                    palette: palette
                ) {
                    facade.toggleHapticsEnabled()
                }
            }
        }
        .horologicalBezel(isElevatedCard: true, cornerRadius: 14, innerPadding: 12)
    }

    private func themeChoiceButton(
        _ mode: HorologyThemeMode,
        id: String,
        palette: PolyThemePalette
    ) -> some View {
        let isSelected = (coordinator.themeMode == mode)
        return Button {
            coordinator.setThemeMode(mode, userInitiated: true)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: mode.symbolName)
                    .font(.system(size: 13.0, weight: .semibold))
                Text(mode.displayTitle)
                    .font(PolyLayoutTokens.controlLabelFont(size: 12.0, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .foregroundStyle(isSelected ? palette.onBrassInk.swiftUIColor : palette.inkPrimary.swiftUIColor)
            .frame(maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension)
            .horologicalChipSurface(isSelected: isSelected, cornerRadius: 10)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(id)
    }

    private func hardwareToggleButton(
        title: String,
        isEnabled: Bool,
        symbol: String,
        palette: PolyThemePalette,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.system(size: 13.0, weight: .semibold))
                Text("\(title): \(isEnabled ? "ON" : "OFF")")
                    .font(PolyLayoutTokens.telemetryReadoutFont(size: 11.0, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .foregroundStyle(
                isEnabled ? palette.accentCeladonPhosphor.swiftUIColor : palette.inkSecondary.swiftUIColor
            )
            .frame(maxWidth: .infinity, minHeight: PolyLayoutTokens.minimumHitTargetDimension)
            .horologicalChipSurface(isSelected: false, cornerRadius: 10)
        }
        .buttonStyle(.plain)
    }

    private func offlinePrivacyCharterCard(palette: PolyThemePalette) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "waveform.and.magnifyingglass")
                .font(.system(size: 18.0, weight: .semibold))
                .foregroundStyle(palette.accentTourbillonBrass.swiftUIColor)

            VStack(alignment: .leading, spacing: 2) {
                Text("100% Offline Studio · Zero Telemetry")
                    .font(PolyLayoutTokens.controlLabelFont(size: 12.5, weight: .semibold))
                    .foregroundStyle(palette.inkPrimary.swiftUIColor)
                Text("All C++17 modal acoustics, CoreMIDI routing, FSRS spaced recall, and .pbx archives execute strictly on-device with no network calls or account wall.")
                    .font(PolyLayoutTokens.controlLabelFont(size: 11.0))
                    .foregroundStyle(palette.inkSecondary.swiftUIColor)
            }
        }
        .horologicalBezel(isElevatedCard: false, cornerRadius: 12, innerPadding: 10)
    }
}
