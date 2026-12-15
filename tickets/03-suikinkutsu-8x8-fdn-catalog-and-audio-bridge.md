# 03: 水琴窟气泡引擎、8x8 FDN 共鸣箱、无缝 WAV/MIDI 内录器、零 ARC 音频桥与 48 机芯/36 课程图鉴

**Parent:** `docs/SPEC_001_POLYBOX_V1.md`

**What to build:** 完成 C++17 `PolyKinematicsCore` 下半部空间声学与导出闭环、ObjC++ 零 ARC 实时音频桥，以及离线高密度内容底座。实现 `SuikinkutsuBubbleEngine`（Minnaert 气泡空腔共振与坍缩向上频率啁啾）、`Soundbox8x8FDNReverb`（8 线互质延迟 + Hadamard/Householder 正交散射矩阵 + 双频段木/石阻尼与离线 IR 脉冲采样输出）、`SeamlessLoopTapeRecorder`（小节对齐过零微交叉淡入淡出 16/24/32-bit 立体声 WAV 与 Format-1 多轨 `.mid` 生成器）并总装 `PolyEngineCore`；构建零 ARC `PolyAudioBridge.h/.mm` 与自愈 `LiveAudioSessionDriver`；在 `Sources/Core/CuratedCatalog/` 完整构建 **48 套大师级精调出厂机芯（`CuratedHorologyCatalog`）** 与 **36 节渐进式复合律动及声学制琴故障诊断交互课程（`InteractiveHorologyCurriculum`）**。

**Blocked by:** `02` (`02-planetary-and-concentric-kinematics-modal-core.md`)

**Status:** implemented-audit-verified

## Acceptance Criteria

- [x] `SuikinkutsuBubbleEngine` 触发单个水滴气泡事件时，短时傅里叶频谱中心在气泡生命周期（`15 ~ 45ms`）内呈现单调向上的频率啁啾（Upward Chirp），馈入 `Soundbox8x8FDNReverb` 后在任意反馈增益下保持无损能量稳定（峰值经软限幅 `<= 1.0`、零 `NaN/Inf`）。
- [x] `SeamlessLoopTapeRecorder` 离线渲染 2 小节 `96.0 BPM` 复合律动并导出 24-bit WAV 与 Format-1 `.mid`：WAV 文件总帧数精确等于 `4 * 2 * (60 / 96) * sampleRate`，首帧与末帧衔接跃变幅值差 `< 1e-4`（无缝循环零咔嗒声），`.mid` 文件包含标准 `MThd` 与按转子分离的多条 `MTrk` 音轨且可被标准解析器无损读回。
- [x] `PolyAudioBridge.mm` 实时回调闭包零 Swift/ObjC 引用计数捕获；默认挂载 `#01 Kyoto Tourbillon (3:4:5)` 在 `44.1 / 48 / 96kHz` 下冷启动 `0.3s` 内稳定输出立体声波形，`PolyEngineCore` 单实例静态内存占用 `< 512 KB`。
- [x] `CuratedHorologyCatalog` 完整提供 48 套参数各异、声学家族分明（瑞士陀飞轮、京都水琴窟、巴厘甘美兰青铜、欧几里得手碟、巴洛克拨弦行星等）的出厂机芯，36 节交互课程均配备真实可解算的故障初始态与定量修复验收阈值（零占位空数据、100% 纯英文 UI 文案 + 100% 中文 `///` 注释）。
