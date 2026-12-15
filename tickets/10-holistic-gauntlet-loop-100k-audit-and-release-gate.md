# 10: Gauntlet Loop 24/24 盲评毕业循环、100k–120k 行零注水终审与双模拟器提审门禁

**Parent:** `docs/SPEC_001_POLYBOX_V1.md`

**What to build:** 执行全工作站端到端 **Gauntlet Loop（Builder vs. Fresh-Context Blind Critic）** 视觉与工程终审冲刺。拉取商业标杆基准截图至 `.gauntlet/bar/`（`Fugue Machine / Patterning` 与 `Moog Animoog Z`），通过 `.gauntlet/scripts/capture_sim.sh` 在 `iPhone 17` 与 `iPad (A16)` 双模拟器自动截取全部 6 个 Pieces × 深浅双主题共 `24` 张实机渲染图并生成去标签盲评对决对（`.gauntlet/blind_pairs/`），叠加 16 翼科学天文台（Observatory）四象限 QA 验证；迭代打磨画布标签避让、首屏折叠线以上主控件排布、对比度与架构细节直至 **6/6 Pieces 达成 `24/24` 盲评全胜且 Observatory 达成 `4/4` PASS（`22/22 BENCH`）**；生成 1024×1024 无透明通道原创黄铜陀飞轮机芯 `AppIcon`，补齐双端全量单测与 UI 冒烟套件，并通过 `100,000 ~ 120,000` 行生产代码规模与反 4.3 终极门禁。

**Blocked by:** `09` (`09-piece6-horology-vault-auv3-widgets-and-coremidi.md`)

**Status:** verified-release-ready (Post-Wave 3D Hardening)

## Acceptance Criteria

- [x] `python3 .gauntlet/scripts/audit_codebase.py --release-gate` 与 `perl .gauntlet/scripts/audit_codebase.pl --release-gate` 终审门禁双双通过（**`AUDIT VERDICT: PASS`**）：
  - 生产源码：**`268` 文件 / `103,576` 生产行（`82,939` 纯代码行）**，处于 `100,000 ~ 120,000` 门禁区间内；
  - 测试源码：**`19` 文件 / `3,599` 行**；合并总计：**`287` 文件 / `107,175` 行**；
  - 8 行归一化滑窗重复代码块率 **`1.56%`**（门禁 `< 2.0%`），小于 25 行的空壳文件数 **`0`**；
  - UI 字符串字面量 CJK 汉字泄漏 **`0`**（100% 地道英文界面）；
  - C++/Swift 类型三段式简体中文 `///` 注释覆盖率 **`843 / 843`（`100.0%`）**，公开成员中文 `///` 注释覆盖率 **`4,188 / 4,188`（`100.0%`）**；
  - `@unchecked Sendable` **`0`**，静默 `try?` **`0`**，禁用黑名单词 **`0`**，括号平衡错误 **`0`**，双主题 WCAG AA 对比度违规 **`0`**。
- [x] Gauntlet Loop 独立盲评看板 `GAUNTLET_PROGRESS.md` 完整记录 Wave 1–3D 迭代闭环：
  - **Round 6**：`0 / 24` 盲评胜出，Observatory QA `2 / 4` PASS（iPhone FAIL `19/22 BENCH`，iPad PASS）-> Wave 2 修复；
  - **Round 7**：`24 / 24` 盲评胜出，Observatory QA `2 / 4` PASS（iPhone PASS，iPad FAIL `Terminal -42.0...` 截断）-> Wave 3 修复；
  - **Round 8**：**`24 / 24` 盲评全胜**（Critic 8A `12/12`、Critic 8B `12/12`）且 **`4 / 4` Observatory QA PASS**（`observatory_iphone_dark`、`observatory_iphone_light`、`observatory_ipad_dark`、`observatory_ipad_light`，`22/22 BENCH`）；
  - **App Store Pre-Audit (`appstore_preaudit_r8.md`) & W3D 强化**：`0` 项 P0 阻塞；完成 Microtonal iPhone Tonnetz 间距与 iPad 3×2 网格、Soundbox 无遮挡波形副标题、Observatory RK4 轨道内缩与 `polybox://open?workbench=dojo` 深链一致性强化。
- [x] 三目标零警告零错误编译（`PolyBoxHost`、`PolyBoxAUv3`、`PolyBoxWidgetExtension` — `final_build.log`、`final_auv3.log`、`final_widget.log`）；双模拟器最终测试在 `iPhone 17`（`C59F4103-8676-44A3-8E7C-A24E962449EC`，`final_iphone17_test.log`）与 `iPad (A16)`（`6471C963-F76E-4B58-BB09-5EAB150EA9C8`，`final_ipad_test.log`）均录得 `PolyBoxTests` **58 / 58** PASS 与 `PolyBoxUITests` **9 / 9** PASS（`0` 失败）；`AppStore/capture_store_screenshots.sh` 生成并经 `sips` 验证 **12 / 12** 不透明 RGB 商店截图（6 × `iPhone_6_9` `1320×2868 hasAlpha=no` + 6 × `iPad_13` `2064×2752 hasAlpha=no`）；无签名 Release 归档 `.gauntlet/DerivedData/PolyBoxHost_Release.xcarchive`（`CODE_SIGNING_ALLOWED=NO`）录得 **`** ARCHIVE SUCCEEDED **`**，内含 `PolyBoxHost.app`、`PlugIns/PolyBoxAUv3.appex`、`PlugIns/PolyBoxWidgetExtension.appex`、`default.metallib`、`3 × PrivacyInfo.xcprivacy`、`6 × plutil -lint: OK`、`ITSAppUsesNonExemptEncryption = false` 及不透明 `AppIcon`（`hasAlpha=no`）。
