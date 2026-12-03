//
//  ParserTests.swift
//  Network Scanner
//
//  Copyright © 2026 Advandz Technologies, LLC.
//

import XCTest
@testable import NetScanner

/// Decoding of the replies devices send back to discovery probes.
final class ParserTests: XCTestCase {
    private let source = IPv4Address("192.168.1.2")!

    /// A UniFi discovery reply: header, then type-length-value fields.
    func testUbiquitiReply() throws {
        func tlv(_ type: UInt8, _ value: [UInt8]) -> [UInt8] {
            [type, UInt8(value.count >> 8), UInt8(value.count & 0xFF)] + value
        }
        let mac: [UInt8] = [0x70, 0xA7, 0x41, 0xED, 0xC2, 0xF5]
        var packet: [UInt8] = [0x01, 0x00, 0x00, 0x00]
        packet += tlv(0x01, mac)
        packet += tlv(0x02, mac + [192, 168, 1, 2])
        packet += tlv(0x0B, Array("usw-office".utf8))
        packet += tlv(0x0C, Array("USL16LP".utf8))
        packet += tlv(0x03, Array("USW.7.1.26".utf8))

        let info = try XCTUnwrap(UbiquitiDiscovery.parse(packet, from: source))
        XCTAssertEqual(info.hostname, "usw-office")
        XCTAssertEqual(info.modelCode, "USL16LP")
        XCTAssertEqual(info.firmware, "USW.7.1.26")
        XCTAssertEqual(info.baseMAC, MACAddress(bytes: mac))
        XCTAssertEqual(info.macForAddress, MACAddress(bytes: mac))
    }

    func testUbiquitiRejectsJunkAndTruncatedFields() {
        XCTAssertNil(UbiquitiDiscovery.parse([0x09, 0, 0, 0], from: source))
        // A field claiming more bytes than the packet holds is ignored, not read past the end.
        XCTAssertNil(UbiquitiDiscovery.parse([0x01, 0, 0, 0, 0x0B, 0x00, 0x40, 0x61], from: source))
    }

    /// A NetBIOS node-status answer: header, name, then a table of 18-byte names and the adapter MAC.
    func testNetBIOSNodeStatus() throws {
        func name(_ text: String, suffix: UInt8, group: Bool) -> [UInt8] {
            Array(text.padding(toLength: 15, withPad: " ", startingAt: 0).utf8) + [suffix, group ? 0x80 : 0x00, 0x00]
        }
        var packet = [UInt8](repeating: 0, count: 12)
        packet += [0x20] + [UInt8](repeating: 0x41, count: 32) + [0x00]   // encoded "*"
        packet += [0x00, 0x21, 0x00, 0x01, 0, 0, 0, 0, 0x00, 0x00]          // type, class, TTL, length
        packet += [3]                                                       // number of names
        packet += name("OFFICE-PC", suffix: 0x00, group: false)
        packet += name("WORKGROUP", suffix: 0x00, group: true)
        packet += name("OFFICE-PC", suffix: 0x20, group: false)
        packet += [0x00, 0x1C, 0x42, 0x01, 0x02, 0x03]

        let info = try XCTUnwrap(NetBIOSScanner.parse(packet, from: source))
        XCTAssertEqual(info.name, "OFFICE-PC")
        XCTAssertEqual(info.workgroup, "WORKGROUP")
        XCTAssertTrue(info.isFileServer)
        XCTAssertEqual(info.mac?.description, "00:1C:42:01:02:03")
    }

    func testNetBIOSRejectsShortReplies() {
        XCTAssertNil(NetBIOSScanner.parse([UInt8](repeating: 0, count: 40), from: source))
    }

    /// The Internet checksum of a packet that includes its own checksum is zero.
    func testICMPChecksum() {
        let packet = ICMPPinger.echoRequest(type: 8, identifier: 0x1234, sequence: 7, withChecksum: true)
        XCTAssertEqual(ICMPPinger.checksum(packet), 0)
    }
}
