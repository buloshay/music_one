#include <metal_stdlib>
using namespace metal;

/// 【职责说明】：向 120Hz 科学天文台 GPU 着色器传递多物理场波动、星历周转轮与球谐辐射瓣参数对齐常量块。
/// 【设计模式】：16 字节 float4 对齐 GPU 帧常量块（Aligned Observatory Metal Uniforms）。
/// 【设计原则】：遵循单一职责原则（SRP），杜绝 CPU/GPU 内存布局填充错位并兼容深浅双主题色彩矩阵。
struct ObservatoryShaderUniforms {
    // x: aspectWidthOverHeight, y: timeSeconds, z: shaderModeIndex (0..4), w: phosphorGlowWeight
    float4 viewportTimeAndMode;
    // x: modeM, y: modeN, z: anisotropyRatio, w: couplingMix
    float4 primaryPhysicsParams;
    // x: strikeNormX, y: strikeNormY, z: secondaryParamA, w: secondaryParamB
    float4 secondaryPhysicsParams;
    // 主题色彩矩阵（均已转换为线性或 sRGB 归一化 RGBA）
    float4 chassisBackgroundColor;
    float4 panelSurfaceColor;
    float4 hairlineGridColor;
    float4 primaryBrassColor;
    float4 celadonPhosphorColor;
    float4 copperHarmonicColor;
    float4 cobaltGearColor;
};

struct ObservatoryVertexOut {
    float4 position [[position]];
    float2 uv;
};

/// 全屏无 VBO 大三角形顶点着色器，输出裁剪空间与左上原点 UV [0, 1]^2
vertex ObservatoryVertexOut vertex_observatory_fullscreen(uint vertexID [[vertex_id]]) {
    const float2 tri[3] = {
        float2(-1.0f, -1.0f),
        float2( 3.0f, -1.0f),
        float2(-1.0f,  3.0f)
    };
    ObservatoryVertexOut out;
    out.position = float4(tri[vertexID], 0.0f, 1.0f);
    out.uv = float2(0.5f * (tri[vertexID].x + 1.0f), 0.5f * (1.0f - tri[vertexID].y));
    return out;
}

static inline float4 blendLayer(float4 base, float3 tint, float alpha) {
    const float a = clamp(alpha, 0.0f, 1.0f);
    return float4(mix(base.rgb, tint, a), 1.0f);
}

/// 模式 0：二维正交各向异性克拉尼薄板驻波节线与黄金沙粒汇聚场（Chladni Orthotropic Nodal Sand Field）
static float4 evaluateChladniOrthotropicPlate(
    float2 p,
    float timeSec,
    float glowWeight,
    constant ObservatoryShaderUniforms& u
) {
    float4 col = u.panelSurfaceColor;
    const float2 halfBox = float2(0.86f, 0.72f);
    const float2 dBox = abs(p) - halfBox;
    const float plateSdf = length(max(dBox, 0.0f)) + min(max(dBox.x, dBox.y), 0.0f);

    if (plateSdf > 0.02f) {
        return u.chassisBackgroundColor;
    }

    // 精密测微网格
    const float2 localUV = (p + halfBox) / (2.0f * halfBox);
    const float2 grid12 = abs(fract(localUV * 12.0f) - 0.5f);
    const float gridMask = 1.0f - smoothstep(0.015f, 0.045f, min(grid12.x, grid12.y));
    col = blendLayer(col, u.hairlineGridColor.rgb, gridMask * 0.28f);

    const float m = max(1.0f, round(u.primaryPhysicsParams.x));
    const float n = max(1.0f, round(u.primaryPhysicsParams.y));
    const float aniso = clamp(u.primaryPhysicsParams.z, 0.35f, 3.8f);
    const float mixSign = clamp(u.primaryPhysicsParams.w, -1.0f, 1.0f);

    // Ritz 正交各向异性云杉自由板耦合本征振型：
    // W(x, y) = cos(m * pi * x) * cos(n * pi * y) + mixSign * anisoWeight * cos(n * pi * x) * cos(m * pi * y)
    const float pi = 3.14159265f;
    const float modeA = cos(m * pi * localUV.x) * cos(n * pi * localUV.y);
    const float modeB = cos(n * pi * localUV.x) * cos(m * pi * localUV.y);
    const float anisoWeight = 1.0f / sqrt(max(0.25f, aniso));
    const float standingAmp = modeA + mixSign * anisoWeight * modeB;

    // 随呼吸相位微颤的腹点正负声压热力场与零振幅克拉尼石英砂节线脊！
    const float breath = 0.72f + 0.28f * cos(timeSec * 5.2f);
    const float posAntinode = clamp(standingAmp, 0.0f, 1.5f) * 0.45f * breath;
    const float negAntinode = clamp(-standingAmp, 0.0f, 1.5f) * 0.45f * breath;
    col = blendLayer(col, u.cobaltGearColor.rgb, negAntinode * 0.36f);
    col = blendLayer(col, u.copperHarmonicColor.rgb, posAntinode * 0.36f);

    // 解析梯度归一化距离场保证所有阶次节线等像素线宽，绝不糊团！
    const float gradX = -pi * (m * sin(m * pi * localUV.x) * cos(n * pi * localUV.y)
                             + mixSign * anisoWeight * n * sin(n * pi * localUV.x) * cos(m * pi * localUV.y));
    const float gradY = -pi * (n * cos(m * pi * localUV.x) * sin(n * pi * localUV.y)
                             + mixSign * anisoWeight * m * cos(n * pi * localUV.x) * sin(m * pi * localUV.y));
    const float gradMag = max(0.65f, length(float2(gradX, gradY)));
    const float nodalDist = abs(standingAmp) / gradMag;

    if (glowWeight > 0.01f) {
        const float nodalGlow = exp(-nodalDist * 75.0f) * glowWeight * 0.52f;
        col = blendLayer(col, u.primaryBrassColor.rgb, nodalGlow);
    }
    const float sandRidge = 1.0f - smoothstep(0.0055f, 0.0135f, nodalDist);
    col = blendLayer(col, u.primaryBrassColor.rgb, sandRidge * 0.94f);

    // 敲击探针十字准星与脉冲激波圈
    const float2 strikeWorld = (clamp(u.secondaryPhysicsParams.xy, 0.05f, 0.95f) * 2.0f - 1.0f) * halfBox;
    const float strikeD = length(p - strikeWorld);
    const float ripple = abs(strikeD - fract(timeSec * 0.85f) * 0.32f);
    const float rippleAlpha = (1.0f - smoothstep(0.003f, 0.009f, ripple)) * (1.0f - fract(timeSec * 0.85f));
    col = blendLayer(col, u.celadonPhosphorColor.rgb, rippleAlpha * 0.82f);

    const float probeDot = 1.0f - smoothstep(0.016f, 0.022f, strikeD);
    col = blendLayer(col, u.celadonPhosphorColor.rgb, probeDot);

    // 音板倒角金属边框
    const float bezelMask = 1.0f - smoothstep(0.0f, 0.009f, abs(plateSdf));
    col = blendLayer(col, u.primaryBrassColor.rgb, bezelMask * 0.80f);
    return col;
}

/// 模式 1：二维 Kirchhoff 弯曲色散波包场（高频短波先驱超越低频群波纹！）
static float4 evaluateKirchhoffDispersiveWavefield(
    float2 p,
    float timeSec,
    float glowWeight,
    constant ObservatoryShaderUniforms& u
) {
    float4 col = u.panelSurfaceColor;
    const float rDisk = length(p);
    if (rDisk > 0.96f) {
        return u.chassisBackgroundColor;
    }

    const float2 src = (clamp(u.secondaryPhysicsParams.xy, 0.15f, 0.85f) - 0.5f) * 1.35f;
    const float aniso = clamp(u.primaryPhysicsParams.z, 0.5f, 3.0f);
    const float2 rel = float2((p.x - src.x) / sqrt(aniso), (p.y - src.y) * sqrt(aniso));
    const float dist = length(rel) + 1.0e-4f;

    // 弯曲板色散关系 omega = alpha * k^2 => 相速度 c_p = sqrt(alpha * omega)，高频波前率先抵达远端！
    const float cycT = fract(timeSec * 0.42f) * 1.45f + 0.05f;
    float waveSum = 0.0f;
    for (int band = 1; band <= 5; ++band) {
        const float kWave = 14.0f + float(band) * 11.5f;
        const float cGroup = 0.22f * sqrt(float(band));
        const float frontR = cycT * cGroup;
        const float env = exp(-pow((dist - frontR) * (4.5f + float(band)), 2.0f)) / (1.0f + 1.8f * dist);
        waveSum += env * cos(kWave * dist - timeSec * (8.0f + float(band) * 6.5f));
    }

    // 边界镜像一阶反射干涉
    const float rimReflectDist = max(0.01f, 1.92f - rDisk - length(src));
    const float reflWave = 0.35f * exp(-rimReflectDist * 2.2f) * cos(32.0f * rimReflectDist - timeSec * 14.0f);
    const float field = clamp(waveSum + reflWave, -1.2f, 1.2f);

    if (field >= 0.0f) {
        col = blendLayer(col, u.celadonPhosphorColor.rgb, field * (0.55f + 0.25f * glowWeight));
    } else {
        col = blendLayer(col, u.cobaltGearColor.rgb, (-field) * 0.52f);
    }

    // 同心贝塞尔分度标尺圈
    for (int ring = 1; ring <= 4; ++ring) {
        const float rr = 0.23f * float(ring);
        const float ringMask = 1.0f - smoothstep(0.002f, 0.006f, abs(rDisk - rr));
        col = blendLayer(col, u.hairlineGridColor.rgb, ringMask * 0.42f);
    }
    const float rim = 1.0f - smoothstep(0.003f, 0.009f, abs(rDisk - 0.95f));
    col = blendLayer(col, u.primaryBrassColor.rgb, rim * 0.85f);
    return col;
}

/// 模式 2：宝玑—Phillips 终端曲线游丝呼吸应变热力场（Phillips Hairspring Strain & CoG Concentricity）
static float4 evaluatePhillipsHairspringStrainField(
    float2 p,
    float timeSec,
    float glowWeight,
    constant ObservatoryShaderUniforms& u
) {
    float4 col = u.panelSurfaceColor;
    const float r = length(p);
    if (r > 0.98f) {
        return u.chassisBackgroundColor;
    }

    // 游丝呼吸摆角 theta_bal(t) = Phi_0 * sin(2 * pi * f * t)
    const float activeTurns = clamp(u.primaryPhysicsParams.x, 6.0f, 16.0f);
    const float phillipsK = clamp(u.primaryPhysicsParams.y, 0.0f, 1.0f);
    const float swingRad = 4.2f * sin(timeSec * 3.8f) * clamp(u.primaryPhysicsParams.z, 0.25f, 1.25f);

    // 极坐标阿基米德螺线有向距离场：r_spiral(theta_unwrapped) = r_collet + pitch * theta_unwrapped
    const float rCollet = 0.11f;
    const float rStud = 0.84f;
    const float breathScale = 1.0f - 0.055f * swingRad * 0.24f * (1.0f - 0.65f * phillipsK * smoothstep(0.55f, 0.85f, r));
    const float pitchPerTurn = ((rStud - rCollet) / activeTurns) * breathScale;

    // 非同心扁平游丝在 phillipsK -> 0 时会产生横向重心偏移漂移！
    const float2 cogShift = float2((1.0f - phillipsK) * 0.045f * sin(timeSec * 3.8f), 0.0f);
    const float2 ps = p - cogShift;
    const float rs = length(ps);
    const float ang = atan2(ps.y, ps.x); // [-pi, pi]
    const float normTurnFrac = (ang + 3.14159265f) / 6.2831853f; // [0, 1)

    const float approxTurn = (rs - rCollet) / max(0.015f, pitchPerTurn) - normTurnFrac;
    const float nearestTurn = clamp(round(approxTurn), 0.0f, activeTurns - 1.0f);
    const float targetR = rCollet + pitchPerTurn * (nearestTurn + normTurnFrac);
    const float bladeDist = abs(rs - targetR);

    // 弯曲力矩应变随内外圈曲率变化染色（黄铜基色 <-> 铜红高弯曲应变峰）
    const float strainLevel = clamp(abs(swingRad) * 0.22f * (1.25f - 0.5f * (rs / rStud)), 0.0f, 1.0f);
    const float3 springRgb = mix(u.primaryBrassColor.rgb, u.copperHarmonicColor.rgb, strainLevel);

    if (rs >= rCollet * 0.85f && rs <= rStud + pitchPerTurn * 0.6f) {
        if (glowWeight > 0.01f) {
            col = blendLayer(col, springRgb, exp(-bladeDist * 110.0f) * glowWeight * 0.45f);
        }
        const float bladeMask = 1.0f - smoothstep(0.0042f, 0.0085f, bladeDist);
        col = blendLayer(col, springRgb, bladeMask * 0.95f);
    }

    // 抬升的外端宝玑—Phillips 终端过圈弧（Overcoil Terminal Arch）
    const float overcoilR = rStud * (0.76f + 0.14f * cos(ang - 0.8f));
    if (ang > -0.4f && ang < 2.2f) {
        const float ocDist = abs(r - overcoilR);
        const float ocMask = (1.0f - smoothstep(0.0055f, 0.0105f, ocDist)) * phillipsK;
        col = blendLayer(col, u.celadonPhosphorColor.rgb, ocMask * 0.92f);
    }

    // 中心红宝石摆轴套筒（Ruby Balance Staff Collet）与重心十字标
    const float ruby = 1.0f - smoothstep(0.048f, 0.055f, r);
    col = blendLayer(col, u.copperHarmonicColor.rgb, ruby * 0.90f);
    const float cogDot = 1.0f - smoothstep(0.015f, 0.022f, length(p - cogShift * 2.2f));
    col = blendLayer(col, u.celadonPhosphorColor.rgb, cogDot);

    const float bezel = 1.0f - smoothstep(0.003f, 0.009f, abs(r - 0.96f));
    col = blendLayer(col, u.primaryBrassColor.rgb, bezel * 0.85f);
    return col;
}

/// 模式 3：开普勒本轮—均轮星象周转花瓣轨迹与安提基特拉偏心焦点（Keplerian Epicycle & Antikythera Rose）
static float4 evaluateKeplerianEpicycleField(
    float2 p,
    float timeSec,
    float glowWeight,
    constant ObservatoryShaderUniforms& u
) {
    float4 col = u.panelSurfaceColor;
    const float r = length(p);
    if (r > 0.98f) {
        return u.chassisBackgroundColor;
    }

    // 黄道十二宫 12 扇区分度放射丝线
    const float theta = atan2(p.y, p.x);
    const float sector12 = abs(fract((theta + 3.14159265f) / 6.2831853f * 12.0f) - 0.5f);
    if (r > 0.15f && r < 0.94f) {
        const float spoke = 1.0f - smoothstep(0.004f, 0.014f, sector12 * r);
        col = blendLayer(col, u.hairlineGridColor.rgb, spoke * 0.25f);
    }

    // 求解金星-地球 8:13 或火星-地球会合心脏玫瑰星迹 SDF（采样 72 段参数周转曲线求精确最近距离！）
    const float pRatio = max(1.0f, round(u.primaryPhysicsParams.x)); // 如 8
    const float qRatio = max(1.0f, round(u.primaryPhysicsParams.y)); // 如 13
    const float rOuter = 0.78f;
    const float rInner = clamp(u.primaryPhysicsParams.z, 0.22f, 0.62f);

    float minCurveDist = 10.0f;
    float2 prevPt = float2(rOuter * 0.5f + rInner * 0.5f, 0.0f);
    const float maxPhi = 6.2831853f * min(pRatio, 8.0f);
    for (int s = 1; s <= 96; ++s) {
        const float phi = maxPhi * (float(s) / 96.0f);
        const float2 pt = 0.52f * (
            rOuter * float2(cos(phi), sin(phi))
            + rInner * float2(cos((qRatio / pRatio) * phi), sin((qRatio / pRatio) * phi))
        );
        const float2 seg = pt - prevPt;
        const float lenSq = max(1.0e-6f, dot(seg, seg));
        const float h = clamp(dot(p - prevPt, seg) / lenSq, 0.0f, 1.0f);
        const float d = length(p - (prevPt + seg * h));
        minCurveDist = min(minCurveDist, d);
        prevPt = pt;
    }

    if (glowWeight > 0.01f) {
        col = blendLayer(col, u.primaryBrassColor.rgb, exp(-minCurveDist * 80.0f) * glowWeight * 0.48f);
    }
    const float roseMask = 1.0f - smoothstep(0.0038f, 0.0085f, minCurveDist);
    col = blendLayer(col, u.primaryBrassColor.rgb, roseMask * 0.90f);

    // 实时运转的两颗行星连线弦与中心太阳黄铜轴
    const float tPhi = timeSec * 1.15f;
    const float2 planetA = 0.52f * rOuter * float2(cos(tPhi), sin(tPhi));
    const float2 planetB = 0.52f * rInner * float2(cos((qRatio / pRatio) * tPhi), sin((qRatio / pRatio) * tPhi));

    const float dotA = 1.0f - smoothstep(0.022f, 0.029f, length(p - planetA));
    const float dotB = 1.0f - smoothstep(0.018f, 0.025f, length(p - planetB));
    const float sun  = 1.0f - smoothstep(0.032f, 0.040f, r);
    col = blendLayer(col, u.celadonPhosphorColor.rgb, dotA);
    col = blendLayer(col, u.cobaltGearColor.rgb, dotB);
    col = blendLayer(col, u.copperHarmonicColor.rgb, sun);

    const float bezel = 1.0f - smoothstep(0.003f, 0.009f, abs(r - 0.96f));
    col = blendLayer(col, u.primaryBrassColor.rgb, bezel * 0.85f);
    return col;
}

/// 模式 4：二阶 ACN/SN3D Ambisonic 球谐声场极坐标正负相位辐射瓣（2nd-Order Ambisonic Polar Radiation Field）
static float4 evaluateAmbisonicSphericalLobes(
    float2 p,
    float timeSec,
    float glowWeight,
    constant ObservatoryShaderUniforms& u
) {
    float4 col = u.panelSurfaceColor;
    const float r = length(p);
    if (r > 0.98f) {
        return u.chassisBackgroundColor;
    }

    // 极坐标分贝圆环（-6, -12, -18, -24 dB）
    for (int k = 1; k <= 4; ++k) {
        const float rk = 0.22f * float(k);
        const float m = 1.0f - smoothstep(0.002f, 0.006f, abs(r - rk));
        col = blendLayer(col, u.hairlineGridColor.rgb, m * 0.35f);
    }

    const float azimTarget = u.primaryPhysicsParams.x + 0.25f * sin(timeSec * 0.9f);
    const float orderBlend = clamp(u.primaryPhysicsParams.y, 0.0f, 1.0f); // 0=Cardioid 1st-Order, 1=Max-rE 2nd-Order
    const float phi = atan2(p.y, p.x) - azimTarget;

    // 二阶 Max-rE 高指向性虚拟传声器波束响应 G(phi) = a0 + a1 * cos(phi) + a2 * cos(2 * phi)
    const float a0 = mix(0.50f, 0.28f, orderBlend);
    const float a1 = mix(0.50f, 0.46f, orderBlend);
    const float a2 = mix(0.00f, 0.26f, orderBlend);
    const float beamAmp = a0 + a1 * cos(phi) + a2 * cos(2.0f * phi);
    const float lobeRadius = abs(beamAmp) * 0.86f;

    // 区分同相正主瓣（青瓷荧光）与反相负旁瓣（钴蓝极性）
    const float3 lobeColor = (beamAmp >= 0.0f) ? u.celadonPhosphorColor.rgb : u.cobaltGearColor.rgb;
    if (r <= lobeRadius) {
        const float fillAlpha = (0.16f + 0.22f * (r / max(0.05f, lobeRadius)));
        col = blendLayer(col, lobeColor, fillAlpha);
    }

    const float contourDist = abs(r - lobeRadius);
    if (glowWeight > 0.01f) {
        col = blendLayer(col, lobeColor, exp(-contourDist * 85.0f) * glowWeight * 0.50f);
    }
    const float contourLine = 1.0f - smoothstep(0.004f, 0.009f, contourDist);
    col = blendLayer(col, lobeColor, contourLine * 0.95f);

    const float bezel = 1.0f - smoothstep(0.003f, 0.009f, abs(r - 0.96f));
    col = blendLayer(col, u.primaryBrassColor.rgb, bezel * 0.85f);
    return col;
}

/// 科学天文台统一片元着色器入口：按 `shaderModeIndex` 分派五大物理场 GPU 渲染核
fragment float4 fragment_observatory_physics(
    ObservatoryVertexOut in [[stage_in]],
    constant ObservatoryShaderUniforms& u [[buffer(0)]]
) {
    const float aspect = max(0.3f, u.viewportTimeAndMode.x);
    const float timeSec = u.viewportTimeAndMode.y;
    const int modeIdx = int(round(u.viewportTimeAndMode.z));
    const float glow = clamp(u.viewportTimeAndMode.w, 0.0f, 1.5f);

    float2 p = (in.uv - float2(0.5f, 0.5f)) * 2.08f;
    if (aspect >= 1.0f) {
        p.x *= aspect;
    } else {
        p.y /= aspect;
    }

    if (modeIdx == 0) {
        return evaluateChladniOrthotropicPlate(p, timeSec, glow, u);
    } else if (modeIdx == 1) {
        return evaluateKirchhoffDispersiveWavefield(p, timeSec, glow, u);
    } else if (modeIdx == 2) {
        return evaluatePhillipsHairspringStrainField(p, timeSec, glow, u);
    } else if (modeIdx == 3) {
        return evaluateKeplerianEpicycleField(p, timeSec, glow, u);
    } else {
        return evaluateAmbisonicSphericalLobes(p, timeSec, glow, u);
    }
}
