@testable import BudsCore
import XCTest

final class EncoX4ProtocolTests: XCTestCase {
    func testProfileResolutionAndCapabilities() {
        XCTAssertEqual(BudsProtocol.Profile.forDeviceName("OPPO Enco X4"), .encoX4)
        XCTAssertEqual(BudsProtocol.Profile.forDeviceName("Enco X4"), .encoX4)

        let caps = BudsProtocol.Profile.encoX4.capabilities
        XCTAssertTrue(caps.contains(.noiseControl))
        XCTAssertTrue(caps.contains(.ancLevels))
        XCTAssertTrue(caps.contains(.battery))
        XCTAssertTrue(caps.contains(.placement))
        XCTAssertTrue(caps.contains(.activeBatteryQuery))
        XCTAssertTrue(caps.contains(.deviceInformation))
        XCTAssertTrue(caps.contains(.equalizer))
        XCTAssertTrue(caps.contains(.gameMode))
        XCTAssertTrue(BudsProtocol.Profile.encoX4.supportsCustomEqualizer)
    }

    func testNoiseModeCommandValuesAndDecoding() {
        let profile = BudsProtocol.Profile.encoX4
        XCTAssertEqual(profile.commandValue(for: .off, level: nil), 0x01)
        XCTAssertEqual(profile.commandValue(for: .transparency, level: nil), 0x04)
        XCTAssertEqual(profile.commandValue(for: .noiseCancellation, level: nil), 0x02)
        XCTAssertEqual(profile.commandValue(for: .noiseCancellation, level: .max), 0x10)
        XCTAssertEqual(profile.commandValue(for: .noiseCancellation, level: .moderate), 0x20)
        XCTAssertEqual(profile.commandValue(for: .noiseCancellation, level: .mild), 0x40)
        XCTAssertEqual(profile.commandValue(for: .noiseCancellation, level: .smart), 0x80)

        XCTAssertEqual(profile.decodeNoiseMode(0x0008)?.mode, .off)
        XCTAssertEqual(profile.decodeNoiseMode(0x0100)?.mode, .transparency)
        XCTAssertEqual(profile.decodeNoiseMode(0x0010)?.level, .max)
        XCTAssertEqual(profile.decodeNoiseMode(0x0020)?.level, .moderate)
        XCTAssertEqual(profile.decodeNoiseMode(0x0040)?.level, .mild)
        XCTAssertEqual(profile.decodeNoiseMode(0x0080)?.level, .smart)
        XCTAssertEqual(profile.decodeNoiseMode(0x2000)?.mode, .noiseCancellation)
        XCTAssertNil(profile.decodeNoiseMode(0x2000)?.level)
    }

    func testInterpretNoiseModeQueryResponse() {
        let frame = BudsProtocol.Frame(
            opcode: BudsProtocol.opcodeNoiseModeResponse,
            sequence: 0x02,
            payload: [0x00, 0x01, 0x01, 0x00, 0x01],
            raw: [])
        XCTAssertEqual(
            BudsProtocol.interpretNoiseModeResponse(frame, profile: .encoX4),
            [.noiseMode(.transparency)])

        let deepFrame = BudsProtocol.Frame(
            opcode: BudsProtocol.opcodeNoiseModeResponse,
            sequence: 0x03,
            payload: [0x00, 0x01, 0x01, 0x10, 0x00],
            raw: [])
        XCTAssertEqual(
            BudsProtocol.interpretNoiseModeResponse(deepFrame, profile: .encoX4),
            [.noiseMode(.noiseCancellation), .ancLevel(.max)])
    }

    func testPlacementAndBatteryChargingDecoding() {
        let profile = BudsProtocol.Profile.encoX4
        XCTAssertEqual(profile.decodePlacement(0x04), .inCase)
        XCTAssertEqual(profile.decodePlacement(0x05), .inUse)
        XCTAssertEqual(profile.decodePlacement(0x07), .inUse)

        // Enco X4 battery response: 00 03 01 C6 02 C6 03 46 -> L 70% charging, R 70% charging, Case 70%
        let batteryFrame = BudsProtocol.Frame(
            opcode: BudsProtocol.opcodeBatteryResponse,
            sequence: 0x01,
            payload: [0x00, 0x03, 0x01, 0xC6, 0x02, 0xC6, 0x03, 0x46],
            raw: [])
        let updates = BudsProtocol.interpretBatteryResponse(batteryFrame, profile: .encoX4)
        XCTAssertEqual(updates, [
            .battery(.left, BatteryReading(level: 70, isCharging: true)),
            .battery(.right, BatteryReading(level: 70, isCharging: true)),
            .battery(.enclosure, BatteryReading(level: 70, isCharging: false)),
        ])
    }
}
