import CryptoKit
import Foundation

/// 【职责说明】：提供纯原生 IEEE 802.3 CRC32 帧校验、CryptoKit SHA-256 十六进制摘要以及 `.pbx`（`PBX2` 魔数）二进制机芯封包编解码能力。
/// 【设计模式】：编解码器与完整性装饰策略（Binary Envelope Codec & Checksum Verifier）。
/// 【设计原则】：遵循单一职责原则（SRP）与零第三方依赖铁律，确保单字节损坏或篡改 100% 触发类型化 `PolyBoxError.integrityChecksumMismatch`。
public enum AtomicChecksumCodec {
    /// `.pbx` v2 二进制机芯归档固定 4 字节 ASCII 魔数（"PBX2"）
    public static let pbxMagicBytes: [UInt8] = [0x50, 0x42, 0x58, 0x32]
    /// 当前二进制封包协议版本号
    public static let currentEnvelopeVersion: UInt16 = 2

    private static let crc32LookupTable: [UInt32] = {
        var table = [UInt32](repeating: 0, count: 256)
        for index in 0..<256 {
            var crc = UInt32(index)
            for _ in 0..<8 {
                if (crc & 1) != 0 {
                    crc = (crc >> 1) ^ 0xEDB8_8320
                } else {
                    crc >>= 1
                }
            }
            table[index] = crc
        }
        return table
    }()

    /// 【业务意图】：计算任意二进制负载的 IEEE 802.3 标准 32 位循环冗余校验码（CRC32）。
    /// 【边界条件】：空 Data 返回标准初始翻转值 0x00000000。
    /// 【副作用说明】：纯函数无状态查表计算。
    public static func computeCRC32(_ data: Data) -> UInt32 {
        var crc: UInt32 = 0xFFFF_FFFF
        for byte in data {
            let lookupIdx = Int((crc ^ UInt32(byte)) & 0xFF)
            crc = (crc >> 8) ^ crc32LookupTable[lookupIdx]
        }
        return crc ^ 0xFFFF_FFFF
    }

    /// 【业务意图】：使用 Apple CryptoKit 计算二进制负载的 64 字符小写十六进制 SHA-256 密码学摘要。
    /// 【边界条件】：对任意长度 Data 均产出定长 64 字符 ASCII 十六进制串。
    /// 【副作用说明】：纯函数无状态哈希计算。
    public static func computeSHA256Hex(_ data: Data) -> String {
        let digest = SHA256.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    /// 【业务意图】：将结构化 `Codable` 机芯或备份负载封装为带 `PBX2` 魔数、版本号、字节长度与末尾 CRC32 校验和的二进制帧。
    /// 【边界条件】：JSON 内部采用 `.sortedKeys` 保证相同领域对象每次产出的字节流与 SHA-256 100% 确定性一致。
    /// 【副作用说明】：纯内存序列化，不触碰文件系统。
    public static func sealBinaryEnvelope<Payload: Encodable>(_ payload: Payload, artifactName: String) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        let bodyBytes: Data
        do {
            bodyBytes = try encoder.encode(payload)
        } catch {
            throw PolyBoxError.serializationFailure(
                context: "\(artifactName).encode",
                underlyingDetail: error.localizedDescription
            )
        }

        var frame = Data()
        frame.reserveCapacity(14 + bodyBytes.count)
        frame.append(contentsOf: pbxMagicBytes)

        var versionLE = currentEnvelopeVersion.littleEndian
        withUnsafeBytes(of: &versionLE) { frame.append(contentsOf: $0) }

        var lengthLE = UInt32(bodyBytes.count).littleEndian
        withUnsafeBytes(of: &lengthLE) { frame.append(contentsOf: $0) }

        frame.append(bodyBytes)

        let checksum = computeCRC32(frame)
        var checksumLE = checksum.littleEndian
        withUnsafeBytes(of: &checksumLE) { frame.append(contentsOf: $0) }
        return frame
    }

    /// 【业务意图】：校验 `PBX2` 二进制封包头部魔数、长度边界与末尾 CRC32 校验码，并反序列化还原目标领域模型。
    /// 【边界条件】：长度小于 14 字节、魔数不符或任意单字节翻转均立即抛出类型化 `PolyBoxError`。
    /// 【副作用说明】：纯内存校验与解码。
    public static func unsealBinaryEnvelope<Payload: Decodable>(
        _ envelopeData: Data,
        as type: Payload.Type,
        artifactName: String
    ) throws -> Payload {
        guard envelopeData.count >= 14 else {
            throw PolyBoxError.invalidPresetHeader(
                expectedMagic: "PBX2 (>=14 bytes)",
                foundSummary: "\(envelopeData.count) bytes"
            )
        }

        let headerMagic = Array(envelopeData.prefix(4))
        guard headerMagic == pbxMagicBytes else {
            let asciiSummary = String(bytes: headerMagic, encoding: .ascii) ?? "non-ascii"
            throw PolyBoxError.invalidPresetHeader(expectedMagic: "PBX2", foundSummary: asciiSummary)
        }

        let contentWithoutCRC = envelopeData.dropLast(4)
        let crcSlice = envelopeData.suffix(4)
        let storedCRC = crcSlice.withUnsafeBytes { ptr -> UInt32 in
            var val: UInt32 = 0
            _ = withUnsafeMutableBytes(of: &val) { dst in
                ptr.copyBytes(to: dst)
            }
            return UInt32(littleEndian: val)
        }

        let computedCRC = computeCRC32(Data(contentWithoutCRC))
        guard storedCRC == computedCRC else {
            throw PolyBoxError.integrityChecksumMismatch(
                artifactName: artifactName,
                expectedDigest: String(format: "%08x", storedCRC),
                actualDigest: String(format: "%08x", computedCRC)
            )
        }

        let lengthSlice = envelopeData.subdata(in: 6..<10)
        let declaredBodyLength = lengthSlice.withUnsafeBytes { ptr -> UInt32 in
            var len: UInt32 = 0
            _ = withUnsafeMutableBytes(of: &len) { dst in
                ptr.copyBytes(to: dst)
            }
            return UInt32(littleEndian: len)
        }

        let expectedTotal = 10 + Int(declaredBodyLength) + 4
        guard envelopeData.count == expectedTotal else {
            throw PolyBoxError.invalidPresetHeader(
                expectedMagic: "PBX2 length \(expectedTotal)",
                foundSummary: "actual \(envelopeData.count)"
            )
        }

        let payloadData = envelopeData.subdata(in: 10..<(10 + Int(declaredBodyLength)))
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode(Payload.self, from: payloadData)
        } catch {
            throw PolyBoxError.serializationFailure(
                context: "\(artifactName).decode",
                underlyingDetail: error.localizedDescription
            )
        }
    }
}
