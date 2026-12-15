#pragma once
#include "../Public/HarmonicScaleTable.hpp"
#include "../Public/PolyEngineConstants.hpp"
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>

namespace polybox::engine {

/// 【职责说明】：描述单条二维多边形有向腔壁线段的局部/世界端点、外法线与边长几何缓存。
/// 【设计模式】：预计算几何图元值对象（Precomputed Edge Segment Primitive）。
/// 【设计原则】：遵循单一职责原则（SRP），避免在每颗弹珠子步碰撞循环内重复执行三角函数求值。
struct PolygonEdgeSegment {
    float startX{0.0f};
    float startY{0.0f};
    float endX{0.0f};
    float endY{0.0f};
    float tangentX{1.0f};
    float tangentY{0.0f};
    float outwardNormalX{0.0f};
    float outwardNormalY{1.0f};
    float length{1.0f};
};

/// 【职责说明】：封装单次点到旋转多边形腔壁碰撞检测的穿透深度、最近接触点、外法线与旋转壁线速度结果。
/// 【设计模式】：碰撞接触流形值对象（Contact Manifold Result DTO）。
/// 【设计原则】：遵循接口隔离原则（ISP），向弹珠冲量求解器提供刚体反射与切向摩擦所需的完整局部运动学量。
struct WallContactManifold {
    bool hasPenetration{false};
    uint8_t edgeIndex{0u};
    float penetrationDepth{0.0f};
    float contactX{0.0f};
    float contactY{0.0f};
    float normalX{0.0f};
    float normalY{1.0f};
    float wallVelX{0.0f};
    float wallVelY{0.0f};
};

/// 【职责说明】：管理单个支持正 N 边形与 Bjorklund 欧几里得异形/星形顶点的旋转声学谐振腔几何体。
/// 【设计模式】：几何组件与构建器模式（Parametric Polygon Cavity Component）。
/// 【设计原则】：遵循开闭原则（OCP）与实时线程零分配原则，静态预留最多 16 个顶点与边法线槽位。
class PolygonCavityGeometry {
public:
    /// 【业务意图】：默认构造位于原点、半径 0.75 的正三角形谐振腔。
    /// 【边界条件】：初始化时立即刷新世界系顶点与单位外法线缓存。
    /// 【副作用说明】：填充静态顶点与边数组。
    PolygonCavityGeometry() noexcept;

    /// 【业务意图】：配置标准正 N 边形腔体（N 钳位在 [3, 12]）与外接圆半径、中心坐标。
    /// 【边界条件】：退出异形欧几里得自定义顶点模式，恢复等角正多边形对称结构。
    /// 【副作用说明】：重算局部极角表并更新世界系边段缓存。
    void configureRegularPolygon(
        uint8_t sides,
        float centerX,
        float centerY,
        float circumradius
    ) noexcept;

    /// 【业务意图】：使用 Bjorklund 欧几里得节奏 E(pulses, steps) 与星形径向凹陷度锻造非对称异形谐振腔。
    /// 【边界条件】：pulses 钳位在 [3, 12]，steps 钳位在 [pulses, 16]，starIndentation 钳位在 [0.0, 0.42] 防止边自交。
    /// 【副作用说明】：启用异形模式并重算局部顶点极角与极径表。
    void configureEuclideanPolygon(
        uint8_t pulses,
        uint8_t steps,
        float starIndentation,
        float centerX,
        float centerY,
        float circumradius
    ) noexcept;

    /// 【业务意图】：根据最新旋转相位角（弧度）与角速度（rad/s）刷新全部世界系顶点与有向边外法线。
    /// 【边界条件】：rotationRadians 自动归一化至 [0, 2*pi)，保证长时运行浮点三角函数精度不退化。
    /// 【副作用说明】：原地覆写 worldVertices_ 与 worldEdges_ 静态缓存。
    void updateWorldTransform(
        float centerX,
        float centerY,
        float circumradius,
        float rotationRadians,
        float angularVelocityRadPerSec
    ) noexcept;

    /// 【业务意图】：检测位于世界系 (marbleX, marbleY)、半径为 marbleRadius 的圆形弹珠是否穿透或越出腔体边界。
    /// 【边界条件】：同时处理凸多边形内壁半平面穿透与星形凹顶点最近线段碰撞，保证弹珠永不逃逸出腔外。
    /// 【副作用说明】：纯只读几何查询，返回最深穿透接触流形。
    WallContactManifold detectInteriorContainmentCollision(
        float marbleX,
        float marbleY,
        float marbleRadius
    ) const noexcept;

    /// 【业务意图】：只读查询当前有效多边形边数。
    /// 【边界条件】：返回值恒处于 [3, kMaxEdgesPerRotor]。
    /// 【副作用说明】：无。
    uint8_t vertexCount() const noexcept { return vertexCount_; }

    /// 【业务意图】：判断当前腔体是否处于欧几里得异形几何模式。
    /// 【边界条件】：布尔只读状态。
    /// 【副作用说明】：无。
    bool isEuclideanCustom() const noexcept { return isEuclideanCustom_; }

    /// 【业务意图】：获取腔体中心世界横坐标。
    /// 【边界条件】：有限浮点数。
    /// 【副作用说明】：无。
    float centerX() const noexcept { return centerX_; }

    /// 【业务意图】：获取腔体中心世界纵坐标。
    /// 【边界条件】：有限浮点数。
    /// 【副作用说明】：无。
    float centerY() const noexcept { return centerY_; }

    /// 【业务意图】：获取腔体外接圆基准半径。
    /// 【边界条件】：恒大于 0.05f。
    /// 【副作用说明】：无。
    float circumradius() const noexcept { return circumradius_; }

    /// 【业务意图】：获取当前腔体旋转相位弧度 [0, 2*pi)。
    /// 【边界条件】：有限非负弧度。
    /// 【副作用说明】：无。
    float rotationRadians() const noexcept { return rotationRadians_; }

    /// 【业务意图】：获取当前腔体瞬时自转角速度（rad/s）。
    /// 【边界条件】：正值为逆时针，负值为顺时针。
    /// 【副作用说明】：无。
    float angularVelocity() const noexcept { return angularVelocity_; }

    /// 【业务意图】：读取第 idx 个局部顶点的基准极角（供 120Hz Metal 遥测快照导出）。
    /// 【边界条件】：越界索引返回 0.0f。
    /// 【副作用说明】：无。
    float localVertexAngle(size_t idx) const noexcept {
        return (idx < PolyEngineConstants::kMaxEdgesPerRotor) ? localAngles_[idx] : 0.0f;
    }

    /// 【业务意图】：读取第 idx 条世界系预计算边段。
    /// 【边界条件】：调用方须保证 idx < vertexCount_。
    /// 【副作用说明】：只读常量引用。
    const PolygonEdgeSegment& edgeSegment(size_t idx) const noexcept {
        return worldEdges_[idx % PolyEngineConstants::kMaxEdgesPerRotor];
    }

private:
    void rebuildWorldEdgesFromLocalPolar() noexcept;

    uint8_t vertexCount_{3u};
    bool isEuclideanCustom_{false};
    float centerX_{0.0f};
    float centerY_{0.0f};
    float circumradius_{0.75f};
    float rotationRadians_{0.0f};
    float angularVelocity_{0.0f};

    std::array<float, PolyEngineConstants::kMaxEdgesPerRotor> localAngles_{};
    std::array<float, PolyEngineConstants::kMaxEdgesPerRotor> localRadiusFactors_{};
    std::array<float, PolyEngineConstants::kMaxEdgesPerRotor> worldVertX_{};
    std::array<float, PolyEngineConstants::kMaxEdgesPerRotor> worldVertY_{};
    std::array<PolygonEdgeSegment, PolyEngineConstants::kMaxEdgesPerRotor> worldEdges_{};
};

} // namespace polybox::engine
