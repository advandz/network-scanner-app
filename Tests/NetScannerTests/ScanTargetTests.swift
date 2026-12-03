//
//  ScanTargetTests.swift
//  Network Scanner
//
//  Copyright © 2026 Advandz Technologies, LLC.
//

import XCTest
@testable import NetScanner

/// Parsing of what the user types as a scan target, and the address types underneath it.
final class ScanTargetTests: XCTestCase {
    func testSubnetSkipsNetworkAndBroadcast() throws {
        let target = try ScanTarget.parse("192.168.1.0/24")
        XCTAssertEqual(target.ipv4.count, 254)
        XCTAssertEqual(target.ipv4.first?.description, "192.168.1.1")
        XCTAssertEqual(target.ipv4.last?.description, "192.168.1.254")
    }

    func testSmallSubnetsKeepEveryAddress() throws {
        XCTAssertEqual(try ScanTarget.parse("10.0.0.0/31").ipv4.count, 2)
        XCTAssertEqual(try ScanTarget.parse("10.0.0.7/32").ipv4.map(\.description), ["10.0.0.7"])
    }

    func testRangesListsAndDuplicates() throws {
        let target = try ScanTarget.parse("10.0.0.5-10.0.0.7, 10.0.0.6; 10.0.0.9-10\n10.0.0.1")
        XCTAssertEqual(target.ipv4.map(\.description),
                       ["10.0.0.1", "10.0.0.5", "10.0.0.6", "10.0.0.7", "10.0.0.9", "10.0.0.10"])
        XCTAssertTrue(target.contains(.v4(IPv4Address("10.0.0.6")!)))
        XCTAssertFalse(target.contains(.v4(IPv4Address("10.0.0.8")!)))
    }

    func testIPv6() throws {
        XCTAssertEqual(try ScanTarget.parse("2001:db8::1-2001:db8::3").ipv6.count, 3)
        // A large IPv6 prefix isn't enumerated; it's discovered by multicast instead.
        let linkLocal = try ScanTarget.parse("fe80::/64")
        XCTAssertTrue(linkLocal.ipv6.isEmpty)
        XCTAssertEqual(linkLocal.ipv6Prefixes.count, 1)
        XCTAssertTrue(linkLocal.contains(.v6(IPv6Address("fe80::1234")!)))
    }

    func testRejectsBadInput() {
        XCTAssertThrowsError(try ScanTarget.parse(""))
        XCTAssertThrowsError(try ScanTarget.parse("192.168.1.300"))
        XCTAssertThrowsError(try ScanTarget.parse("10.0.0.9-10.0.0.1"))
        XCTAssertThrowsError(try ScanTarget.parse("10.0.0.0/8"))      // more than 65,536 addresses
        XCTAssertThrowsError(try ScanTarget.parse("example.com"))
    }

    func testMACAddresses() {
        XCTAssertEqual(MACAddress("70:a7:41:ed:c2:f5")?.description, "70:A7:41:ED:C2:F5")
        XCTAssertEqual(MACAddress("70-A7-41-ED-C2-F5"), MACAddress("70:a7:41:ed:c2:f5"))
        XCTAssertNil(MACAddress("70:a7:41:ed:c2"))
        XCTAssertTrue(MACAddress("da:a1:19:00:00:01")!.isLocallyAdministered)
        XCTAssertFalse(MACAddress("01:00:5e:00:00:01")!.isUsable)    // multicast
    }

    func testPortLists() throws {
        XCTAssertEqual(try PortCatalog.parse("22, 80 8000-8002"), [22, 80, 8000, 8001, 8002])
        XCTAssertThrowsError(try PortCatalog.parse("0"))
        XCTAssertThrowsError(try PortCatalog.parse("90-80"))
        XCTAssertThrowsError(try PortCatalog.parse("ssh"))
    }
}
