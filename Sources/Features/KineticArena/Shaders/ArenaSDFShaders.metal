#include <metal_stdlib>
using namespace metal;

/// 【职责说明】：描述单个旋转音腔传入 120Hz Metal SDF 片元着色器的 16 字节对齐几何与驻波能量缓冲块。
/// 【设计模式】：GPU 常量内存对齐传输结构（Aligned Metal Uniform Slice）。
/// 【设计原则】：遵循单一职责原则（SRP），全部使用 float4 向量对齐以杜绝 CPU/GPU 结构体填充偏移不一致。
struct ArenaRotorShaderUniform {
    // x: centerX, y: centerY, z: circumradius, w: rotationRadians
    float4 poseAndRadius;
    // x: numSides, y: isActive, z: isPlanetaryMode, w: angularVelocity
    float4 metaFlags;
    // 当前转子主强调色线性 RGBA
    float4 accentColor;
    // 16 个多边形顶点的世界坐标 (xy = vertex[2k], zw = vertex[2k+1])，由渲染器每帧预旋好传入以最大化片元吞吐率！
    float4 packedWorldVertices[8];
    // 16 条边的声学模式 (0..4) 打包为 4 个 float4
    float4 packedEdgeModes[4];
    // 16 条边的一维阻尼驻波弦颤动振幅包络 [0..1] 打包为 4 个 float4
    float4 packedEdgeWaveEnergies[4];
};

/// 【职责说明】：描述单颗声学刚体弹珠传入 120Hz Metal SDF 着色器的光学材质、自旋与 4 点彗尾缓冲块。
/// 【设计模式】：GPU 粒子状态对齐块（Aligned Marble Optical Uniform）。
/// 【设计原则】：遵循单一职责原则（SRP），零分支歧义承载 6 类光学材质与马格努斯自旋速率。
struct ArenaMarbleShaderUniform {
    // x: posX, y: posY, z: radius, w: isActive
    float4 positionAndRadius;
    // x: massProfile (0..5), y: spinRadPerSec, z: impactFlash, w: rotorIndex
    float4 opticalTraits;
    // 弹珠所属声部主题强调色 RGBA
    float4 tintColor;
    // 4 个历史轨迹尾点 (xy = trail0, zw = trail1) 与 (xy = trail2, zw = trail3)
    float4 packedTrailA;
    float4 packedTrailB;
};

/// 【职责说明】：每帧由 `ArenaMetalRenderer` 通过三缓冲 `MTLBuffer` 零拷贝提交给 GPU 的完整竞技场全局 Uniform 总块。
/// 【设计模式】：帧常量聚合快照（Per-Frame Triple-Buffered Uniform Block）。
/// 【设计原则】：遵循接口隔离原则（ISP），同时覆盖深色暗房黑曜石与浅色日光白瓷双主题全部色彩与光影权重。
struct ArenaFrameUniforms {
    // x: aspectWidthOverHeight, y: timeSeconds, z: phosphorGlowWeight, w: topologyKind (0, 1, 2)
    float4 viewportAndTime;
    // x: gravityX, y: gravityY, z: magneticWellBlend, w: masterPeakLevel
    float4 fieldAndAudio;
    // x: slingshotActive, y: anchorX, z: anchorY, w: spinNormalized
    float4 slingshotStart;
    // x: releaseX, y: releaseY, z: targetVelX, w: targetVelY
    float4 slingshotEnd;

    float4 bgVoidColor;
    float4 dialSurfaceColor;
    float4 hairlineColor;
    float4 inkSecondaryColor;
    float4 brassAccentColor;
    float4 mutedRubberColor;

    ArenaRotorShaderUniform rotors[5];
    ArenaMarbleShaderUniform marbles[16];
};

struct VertexOut {
    float4 position [[position]];
    float2 uv;
};

/// 【业务意图】：使用无顶点缓冲的全屏大三角形（3 顶点覆盖 [-1, +1]^2 裁剪空间）驱动 120Hz 竞技场 SDF 渲染。
/// 【边界条件】：vertexID 取值 0..2，彻底省去顶点 VBO 绑定开销。
/// 【副作用说明】：输出裁剪坐标与归一化屏幕 UV [0, 1]^2。
vertex VertexOut vertex_arena_fullscreen(uint vertexID [[vertex_id]]) {
    const float2 positions[3] = {
        float2(-1.0, -1.0),
        float2( 3.0, -1.0),
        float2(-1.0,  3.0)
    };
    VertexOut out;
    out.position = float4(positions[vertexID], 0.0, 1.0);
    // 将 NDC [-1, 1] 转换为屏幕左上角为 (0, 0)、右下角为 (1, 1) 的 UV，以与 SwiftUI 触控坐标严格重合
    out.uv = float2(0.5 * (positions[vertexID].x + 1.0), 0.5 * (1.0 - positions[vertexID].y));
    return out;
}

static inline float2 unpackVertex(constant ArenaRotorShaderUniform& rotor, int idx) {
    const float4 pair = rotor.packedWorldVertices[idx >> 1];
    return ((idx & 1) == 0) ? pair.xy : pair.zw;
}

static inline float unpackScalar16(constant float4* packed4, int idx) {
    const float4 v = packed4[idx >> 2];
    const int lane = idx & 3;
    if (lane == 0) return v.x;
    if (lane == 1) return v.y;
    if (lane == 2) return v.z;
    return v.w;
}

static inline float4 alphaBlendOver(float4 dst, float4 src) {
    const float a = clamp(src.a, 0.0f, 1.0f);
    return float4(mix(dst.rgb, src.rgb, a), clamp(dst.a + a * (1.0f - dst.a), 0.0f, 1.0f));
}

/// 【业务意图】：以 120Hz 亚像素抗锯齿有向距离场（SDF）渲染钟表机雕底盘、72 齿外圈游标环、同心陀飞轮/行星啮合齿轮、一维驻波颤动弦、静音橡皮双虚线垫及 6 类光学材质弹珠。
/// 【边界条件】：所有距离除数均带 epsilon 下界保护，杜绝零边长或重合顶点引发 GPU NaN 黑斑。
/// 【副作用说明】：纯片元颜色求值。
fragment float4 fragment_arena_sdf(
    VertexOut in [[stage_in]],
    constant ArenaFrameUniforms& u [[buffer(0)]]
) {
    const float aspect = max(0.25f, u.viewportAndTime.x);
    const float timeSec = u.viewportAndTime.y;
    const float glowWeight = u.viewportAndTime.z;
    const int topologyKind = int(round(u.viewportAndTime.w));

    // 归一化等比例竞技场空间 p：内切主盘面落在半径 1.08 以内
    float2 centered = (in.uv - float2(0.5f, 0.5f)) * 2.16f;
    if (aspect >= 1.0f) {
        centered.x *= aspect;
    } else {
        centered.y /= aspect;
    }
    const float2 p = centered;
    const float pixelAA = 0.0045f;

    // 1. 机壳底盘与圆形巴黎钉纹/拉丝钟表盘面（Guilloché Dial Plate）
    float4 color = u.bgVoidColor;
    const float rOrigin = length(p);
    const float dialMask = 1.0f - smoothstep(1.04f - pixelAA, 1.04f + pixelAA, rOrigin);

    if (dialMask > 0.0f) {
        const float radialGroove = 0.5f + 0.5f * sin(rOrigin * 135.0f);
        const float2 WellCenter = float2(-u.fieldAndAudio.x * 0.14f, -u.fieldAndAudio.y * 0.14f);
        const float wellDist = length(p - WellCenter);
        const float vortexRings = (1.0f - smoothstep(0.0f, 0.78f, wellDist))
                                * (0.5f + 0.5f * cos(wellDist * 42.0f - timeSec * 2.4f))
                                * u.fieldAndAudio.z * 0.07f;

        float3 dialRgb = u.dialSurfaceColor.rgb + (radialGroove - 0.5f) * 0.014f + u.brassAccentColor.rgb * vortexRings;
        color = alphaBlendOver(color, float4(dialRgb, dialMask));
    }

    // 2. 外圈 72 齿切向搓盘游标分度环与行星模式固定内齿圈（Fixed Annulus Ring Gear）
    const float rimRingDist = abs(rOrigin - 0.985f);
    const float rimAlpha = (1.0f - smoothstep(0.0018f, 0.0018f + pixelAA, rimRingDist)) * 0.65f;
    color = alphaBlendOver(color, float4(u.hairlineColor.rgb, rimAlpha));

    if (rOrigin > 0.91f && rOrigin < 1.04f) {
        const float theta = atan2(p.y, p.x);
        const float toothIdx = (theta + 3.14159265f) / (2.0f * 3.14159265f) * 72.0f;
        const float toothFract = abs(fract(toothIdx) - 0.5f);
        const bool isMajor = (int(floor(toothIdx + 0.5f)) % 6) == 0;
        const float innerLim = isMajor ? 0.935f : 0.958f;
        if (rOrigin >= innerLim && rOrigin <= 0.985f) {
            const float tickMask = 1.0f - smoothstep(0.06f, 0.14f, toothFract);
            const float3 tickRgb = isMajor ? u.brassAccentColor.rgb : u.inkSecondaryColor.rgb;
            color = alphaBlendOver(color, float4(tickRgb, tickMask * (isMajor ? 0.78f : 0.42f)));
        }
    }

    if (topologyKind == 1) {
        // 行星周转齿轮系的外定子内啮合齿圈（半径 0.89）
        const float theta = atan2(p.y, p.x);
        const float gearMod = 0.012f * cos(theta * 48.0f);
        const float annulusDist = abs(rOrigin - (0.89f + gearMod));
        const float annulusAlpha = 1.0f - smoothstep(0.0028f, 0.0028f + pixelAA, annulusDist);
        color = alphaBlendOver(color, float4(u.brassAccentColor.rgb, annulusAlpha * 0.45f));
    }

    // 3. 最多 5 个多边形旋转谐振腔、行星外啮合轮齿、五态声学边与一维驻波阻尼弦振动
    for (int rIdx = 0; rIdx < 5; ++rIdx) {
        constant ArenaRotorShaderUniform& rotor = u.rotors[rIdx];
        const int numSides = int(round(rotor.metaFlags.x));
        if (rotor.metaFlags.y < 0.5f || numSides < 3) {
            continue;
        }

        const float2 rCenter = rotor.poseAndRadius.xy;
        const float rRadius = rotor.poseAndRadius.z;
        const float rRot = rotor.poseAndRadius.w;
        const float2 relP = p - rCenter;
        const float distToCenter = length(relP);

        // 快速包围球剔除，保障 120Hz 极低 GPU 功耗
        if (distToCenter > rRadius + 0.14f) {
            continue;
        }

        // 行星齿轮模式下渲染精密渐开线外啮合节圆与轮齿，以及中心枢轴轴承孔
        if (topologyKind == 1) {
            const float localTheta = atan2(relP.y, relP.x) - rRot;
            const float teethCount = float(numSides * 4);
            const float toothWave = 0.011f * cos(localTheta * teethCount);
            const float pitchGearDist = abs(distToCenter - (rRadius * 1.03f + toothWave));
            const float gearLine = 1.0f - smoothstep(0.0022f, 0.0022f + pixelAA, pitchGearDist);
            color = alphaBlendOver(color, float4(rotor.accentColor.rgb, gearLine * 0.48f));

            const float jewelPivot = 1.0f - smoothstep(0.016f - pixelAA, 0.016f + pixelAA, distToCenter);
            const float pivotHole  = 1.0f - smoothstep(0.006f - pixelAA, 0.006f + pixelAA, distToCenter);
            color = alphaBlendOver(color, float4(rotor.accentColor.rgb, jewelPivot * 0.85f));
            color = alphaBlendOver(color, float4(u.bgVoidColor.rgb, pivotHole));
        }

        // 逐条多边形腔壁渲染一维驻波弦位移与五态声学外观
        for (int eIdx = 0; eIdx < numSides; ++eIdx) {
            const float2 vA = unpackVertex(rotor, eIdx);
            const float2 vB = unpackVertex(rotor, (eIdx + 1) % numSides);
            const float2 seg = vB - vA;
            const float segLen = max(1.0e-4f, length(seg));
            const float2 dir = seg / segLen;
            const float2 normal = float2(-dir.y, dir.x);

            const float2 ap = p - vA;
            const float along = clamp(dot(ap, dir), 0.0f, segLen);
            const float uNorm = along / segLen;
            float perp = dot(ap - dir * along, normal);

            const int edgeMode = int(round(unpackScalar16(rotor.packedEdgeModes, eIdx)));
            const float waveEnergy = clamp(unpackScalar16(rotor.packedEdgeWaveEnergies, eIdx), 0.0f, 1.0f);

            // 一维两端固定阻尼驻波弦方程：y(u, t) = A * sin(pi * u) * cos(omega * t)
            if (waveEnergy > 0.005f && edgeMode != 3) {
                const float stringDisp = waveEnergy * 0.022f * sin(3.14159265f * uNorm)
                                       * cos(timeSec * (54.0f + float(rIdx) * 11.0f) + float(eIdx) * 1.7f);
                perp -= stringDisp;
            }

            const float absPerp = abs(perp);
            const float endCapDist = length(ap - dir * along);
            const float segDist = max(absPerp, endCapDist - 0.001f);

            if (edgeMode == 3) {
                // MutedRubber（静音橡皮休止边）：哑光双平行虚线缓冲垫，零荧光外发光
                const float dash = fract(uNorm * 7.0f);
                if (dash < 0.64f) {
                    const float twinRail = abs(absPerp - 0.0065f);
                    const float bumperMask = 1.0f - smoothstep(0.0026f, 0.0026f + pixelAA, twinRail);
                    color = alphaBlendOver(color, float4(u.mutedRubberColor.rgb, bumperMask * 0.92f));
                }
            } else {
                float3 barColor = rotor.accentColor.rgb;
                float barHalfWidth = 0.0046f + waveEnergy * 0.0030f;

                if (edgeMode == 1) {
                    // HarmonicOctave (+8va)：双丝明亮泛音芯线 + 中点腹点菱形节点标
                    barColor = mix(barColor, float3(1.0f, 0.96f, 0.86f), 0.38f);
                    const float octaveNode = 1.0f - smoothstep(0.011f, 0.015f, length(p - mix(vA, vB, 0.5f)));
                    color = alphaBlendOver(color, float4(barColor, octaveNode * 0.90f));
                } else if (edgeMode == 2) {
                    // HarmonicFifth (+5th)：三分点（1/3 与 2/3）纯五度谐波驻点徽标
                    const float n1 = 1.0f - smoothstep(0.009f, 0.013f, length(p - mix(vA, vB, 0.3333f)));
                    const float n2 = 1.0f - smoothstep(0.009f, 0.013f, length(p - mix(vA, vB, 0.6667f)));
                    color = alphaBlendOver(color, float4(u.brassAccentColor.rgb, max(n1, n2) * 0.90f));
                } else if (edgeMode == 4) {
                    // RootTransposeTrigger：动态五度圈移调斜纹脉冲条
                    const float stripe = 0.5f + 0.5f * cos((uNorm * 18.0f - timeSec * 2.5f) * 3.14159265f);
                    barColor = mix(barColor, u.brassAccentColor.rgb, stripe * 0.65f);
                    barHalfWidth += 0.0018f;
                }

                // 示波荧光辉光外晕（日光白瓷模式下 glowWeight == 0 自动收敛为锐利实线）
                if (glowWeight > 0.01f) {
                    const float glowAlpha = exp(-segDist * (68.0f - waveEnergy * 28.0f)) * glowWeight * (0.30f + waveEnergy * 0.55f);
                    color = alphaBlendOver(color, float4(barColor, glowAlpha));
                }

                const float coreMask = 1.0f - smoothstep(barHalfWidth, barHalfWidth + pixelAA, segDist);
                color = alphaBlendOver(color, float4(barColor, coreMask));
            }
        }
    }

    // 4. 弹弓划动投射瞄准线与马格努斯弧线自旋预览
    if (u.slingshotStart.x > 0.5f) {
        const float2 aPt = u.slingshotStart.yz;
        const float2 bPt = u.slingshotEnd.xy;
        const float2 ab = bPt - aPt;
        const float abLen = max(1.0e-4f, length(ab));
        const float2 abDir = ab / abLen;
        const float tProj = clamp(dot(p - aPt, abDir), 0.0f, abLen);
        const float uFrac = tProj / abLen;
        // 抛物弧度直观预示马格努斯自旋横向升力偏转方向！
        const float2 perpDir = float2(-abDir.y, abDir.x);
        const float2 curveOffset = perpDir * (u.slingshotStart.w * 0.11f * sin(3.14159265f * uFrac));
        const float lineDist = length((p - aPt) - (abDir * tProj + curveOffset));
        const float dashMask = step(0.35f, fract(uFrac * 10.0f - timeSec * 3.0f));
        const float aimAlpha = (1.0f - smoothstep(0.0032f, 0.0032f + pixelAA, lineDist)) * dashMask * 0.88f;
        color = alphaBlendOver(color, float4(u.brassAccentColor.rgb, aimAlpha));

        const float anchorRing = abs(length(p - aPt) - 0.028f);
        const float anchorAlpha = 1.0f - smoothstep(0.0025f, 0.0025f + pixelAA, anchorRing);
        color = alphaBlendOver(color, float4(u.brassAccentColor.rgb, anchorAlpha * 0.90f));
    }

    // 5. 渲染最多 16 颗声学刚体弹珠（4 点运动彗尾 + 6 类专属光学材质 SDF + 马格努斯自旋漩涡）
    for (int mIdx = 0; mIdx < 16; ++mIdx) {
        constant ArenaMarbleShaderUniform& m = u.marbles[mIdx];
        if (m.positionAndRadius.w < 0.5f) {
            continue;
        }
        const float2 mPos = m.positionAndRadius.xy;
        const float mRad = max(0.022f, m.positionAndRadius.z);
        const int profile = int(round(m.opticalTraits.x));
        const float spin = m.opticalTraits.y;
        const float flash = clamp(m.opticalTraits.z, 0.0f, 1.0f);
        const float3 baseTint = m.tintColor.rgb;

        // 4 点历史轨迹柔光彗尾
        const float2 trails[4] = {
            m.packedTrailA.xy, m.packedTrailA.zw,
            m.packedTrailB.xy, m.packedTrailB.zw
        };
        for (int t = 0; t < 4; ++t) {
            const float td = length(p - trails[t]);
            const float tr = mRad * (0.34f + 0.12f * float(t));
            const float tAlpha = (1.0f - smoothstep(tr * 0.4f, tr + pixelAA, td)) * (0.11f + 0.05f * float(t));
            color = alphaBlendOver(color, float4(baseTint, tAlpha));
        }

        const float2 dp = p - mPos;
        const float d = length(dp);
        if (d > mRad * 2.4f) {
            continue;
        }

        // 撞击瞬态冲击波光环
        if (flash > 0.02f) {
            const float ringR = mRad * (1.15f + (1.0f - flash) * 0.95f);
            const float ringAlpha = (1.0f - smoothstep(0.003f, 0.008f, abs(d - ringR))) * flash * 0.80f;
            color = alphaBlendOver(color, float4(baseTint, ringAlpha));
        }

        const float sphereMask = 1.0f - smoothstep(mRad - pixelAA, mRad + pixelAA, d);
        if (sphereMask > 0.0f) {
            const float2 normLocal = dp / mRad;
            const float zHeight = sqrt(max(0.0f, 1.0f - dot(normLocal, normLocal)));
            const float spec = pow(max(0.0f, dot(normalize(float3(normLocal, zHeight)), normalize(float3(-0.45f, -0.55f, 0.70f)))), 18.0f);
            float3 matRgb = baseTint;
            float matAlpha = sphereMask;

            if (profile == 0) {
                // 0: BorosilicateGlass — 空心高折射边缘焦散环与清澈高光点
                const float rim = smoothstep(0.42f, 0.94f, length(normLocal));
                matRgb = mix(baseTint * 0.35f, baseTint * 1.25f, rim) + float3(spec * 0.92f);
                matAlpha = sphereMask * (0.58f + 0.42f * rim);
            } else if (profile == 1) {
                // 1: TungstenCore — 重核各向异性拉丝暗钨钢光泽
                const float aniso = 0.5f + 0.5f * cos((normLocal.x - normLocal.y) * 14.0f);
                matRgb = mix(float3(0.18f, 0.20f, 0.24f), baseTint, 0.52f) * (0.72f + 0.38f * aniso) + float3(spec * 0.75f);
            } else if (profile == 2) {
                // 2: GhostDivider (2:1) — 同心双环脉冲半透明分频珠
                const float dualRing = abs(sin(length(normLocal) * 6.28318f - timeSec * 4.0f));
                matRgb = mix(baseTint * 0.6f, float3(0.95f, 0.98f, 1.0f), dualRing * 0.55f);
                matAlpha = sphereMask * (0.45f + 0.45f * dualRing);
            } else if (profile == 3) {
                // 3: TripletFission — 三叶旋转谐波分裂内芯
                const float ang = atan2(normLocal.y, normLocal.x) + timeSec * 3.5f;
                const float trefoil = smoothstep(0.1f, 0.7f, 0.5f + 0.5f * cos(ang * 3.0f));
                matRgb = mix(baseTint, u.brassAccentColor.rgb, trefoil * 0.68f) + float3(spec * 0.65f);
            } else if (profile == 4) {
                // 4: DipoleMagnet — 南北双极磁力线月牙光斑
                const float ang = atan2(normLocal.y, normLocal.x) - spin * 0.08f;
                const float dipole = abs(cos(ang));
                matRgb = mix(baseTint * 0.55f, float3(0.48f, 0.74f, 1.0f), dipole * 0.72f) + float3(spec * 0.60f);
            } else {
                // 5: FeltDamper — 哑光柔绒毛毡漫反射球（无尖锐镜面高光）
                const float lambert = 0.45f + 0.55f * zHeight;
                matRgb = baseTint * lambert * 0.88f;
            }

            // 马格努斯高速自旋涡旋指示臂（当 |spin| > 3.5 rad/s 时显现旋转阿基米德微螺旋线）
            if (abs(spin) > 3.5f) {
                const float swirlAng = atan2(normLocal.y, normLocal.x) - length(normLocal) * clamp(spin * 0.14f, -3.5f, 3.5f) - timeSec * clamp(spin * 0.35f, -10.0f, 10.0f);
                const float swirlArm = smoothstep(0.75f, 0.98f, cos(swirlAng * 2.0f)) * smoothstep(0.20f, 0.85f, length(normLocal));
                matRgb = mix(matRgb, float3(1.0f), swirlArm * 0.35f);
            }

            color = alphaBlendOver(color, float4(matRgb, matAlpha));
        }
    }

    return float4(color.rgb, 1.0f);
}
