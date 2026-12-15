import SwiftUI

/// 【职责说明】：为 PolyBoxAUv3 插件 320pt 紧凑双栏主机窗口提供轻量级 8 槽位调制矩阵快速切换与 MIDI 2.0 UMP Q7.25 实时监视器。
/// 【设计模式】：AUv3 紧凑扩展监视面板（Compact AUv3 Host Inspector View）。
/// 【设计原则】：遵循单一职责原则（SRP）、严格纯英文界面规范与最小 `44×44pt` 触控热区要求，不依赖宿主应用专属视图。
public struct AuV3CompactModulationInspectorView: View {
    @State private var matrixSlots: [ModulationMatrixSlot]
    @State private var pitchOffsetSemitones: Double = 0.0
    @State private var encodedPacket: ExpressionMidi2UmpPacket64

    private let brassAccent = Color(red: 0.85, green: 0.68, blue: 0.34)
    private let phosphorAccent = Color(red: 0.35, green: 0.88, blue: 0.72)
    private let cardSurface = Color(red: 0.11, green: 0.12, blue: 0.14)
    private let chassisBg = Color(red: 0.06, green: 0.07, blue: 0.08)

    /// 构造 AUv3 320pt 紧凑调制与 UMP 检视器并加载默认钟表调制路由
    public init() {
        self._matrixSlots = State(initialValue: AuV3ModulationMatrixAndLfoEngine.defaultHorologicalSlots)
        self._encodedPacket = State(
            initialValue: Midi2UmpPerNoteExpressionEngine.encodePerNotePitchBendPacket(
                group: 0,
                channel: 0,
                noteNumber: 60,
                semitoneOffset: 0.0
            )
        )
    }

    /// 渲染 320pt 紧凑双栏调制槽开关网格与 64-bit UMP 报文条
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("POLYBOX AUV3 · MOD & UMP")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(brassAccent)
                Spacer()
                Text(String(format: "0x%08X", encodedPacket.word1))
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(phosphorAccent)
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)], spacing: 6) {
                ForEach(matrixSlots.indices, id: \.self) { idx in
                    let slot = matrixSlots[idx]
                    Button {
                        matrixSlots[idx].isEnabled.toggle()
                    } label: {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(slot.isEnabled ? phosphorAccent : Color.gray.opacity(0.4))
                                .frame(width: 7, height: 7)
                            Text("S\(slot.slotIndex + 1) \(slot.destination.compactKnobLabel)")
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .foregroundStyle(Color.white)
                                .lineLimit(1)
                            Spacer(minLength: 2)
                        }
                        .padding(.horizontal, 8)
                        .frame(minHeight: 44)
                        .background(cardSurface)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 8) {
                Text("UMP")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(brassAccent)
                Slider(value: $pitchOffsetSemitones, in: -2.0...2.0, step: 0.01) { _ in
                    encodedPacket = Midi2UmpPerNoteExpressionEngine.encodePerNotePitchBendPacket(
                        group: 0,
                        channel: 0,
                        noteNumber: 60,
                        semitoneOffset: pitchOffsetSemitones
                    )
                }
                .tint(phosphorAccent)
                Text(String(format: "%+.2f st", pitchOffsetSemitones))
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(Color.white.opacity(0.85))
                    .frame(width: 58, alignment: .trailing)
            }
        }
        .padding(10)
        .background(chassisBg)
    }
}
