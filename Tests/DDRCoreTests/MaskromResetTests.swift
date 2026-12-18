import DDRCore
import Foundation
import XCTest
@testable import DDRUSB

final class MaskromResetTests: XCTestCase {
    private func board(_ address: UInt8, port: Int = 1) -> UsbDevice {
        UsbDevice(deviceID: "001-1.\(port)-2207-350A-NA", vendorID: 0x2207, productID: 0x350A,
                  productName: "RK3566", serialNumber: nil, usbAddress: address)
    }

    private var detector: DdrDetector {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        return DdrDetector(resourcesDir: root.appendingPathComponent("DDRTestFiles/RK3568&RK3566"))
    }

    func testDetectReportsTheNewAddressOnlyOnTheOriginalPort() async throws {
        let adjacent = board(12, port: 2)
        let usb = ResetTransport([[adjacent, board(6)], [adjacent], [adjacent, board(8)]])
        let result = try await detector.detect(transport: usb, device: board(6), socFiles: [])
        XCTAssertTrue(result.rebootedToMaskrom)
        XCTAssertEqual(result.returnedAddress, 8)
        XCTAssertEqual(usb.calls, ["osregdump", "reboot"])
        XCTAssertFalse(usb.isOpen)
    }

    func testSolderResetAllowsAddressReuseOnlyAfterDisappearance() async {
        let usb = ResetTransport([[], [board(6)]])
        usb.open(device: board(6))
        let address = await detector.rebootToMaskromAddress(transport: usb, device: board(6))
        XCTAssertEqual(address, 6)
        XCTAssertEqual(usb.calls, ["reboot"])
        XCTAssertFalse(usb.isOpen)
    }

    func testFailedUploadDoesNotLaunchStaleRebootCode() async {
        let usb = ResetTransport([[board(8)]])
        usb.open(device: board(6))
        usb.failDownload = true
        let address = await detector.rebootToMaskromAddress(transport: usb, device: board(6))
        XCTAssertNil(address)
        XCTAssertTrue(usb.calls.isEmpty)
        XCTAssertFalse(usb.isOpen)
    }

    func testEyescanConfirmsResetFromTrainingAddress() async throws {
        // Device 6 returns as 7 after training. Its final reset is 7 → 8.
        let adjacent = board(5, port: 2)
        let usb = ResetTransport([[adjacent, board(7)], [adjacent, board(7)], [adjacent, board(8)]])
        let outcome = try await EyescanRunner().run(
            transport: usb, device: board(6), ddrBin: Data([1]), ddrTestTool: Data([2]),
            itemBin: Data([3]), timeout: 1, rebootBin: Data([4]))
        XCTAssertEqual(usb.opened, [board(6), board(7)])
        XCTAssertEqual(outcome.returnedToMaskrom, true)
        XCTAssertEqual(outcome.returnedAddress, 8)
    }

    func testEnumerationErrorIsNotADisconnect() async {
        let usb = ResetTransport([nil, [board(6)], [board(9), board(9)], [board(0)]])
        let reset = await observeMaskromReset(transport: usb, device: board(6), attempts: 4, intervalMs: 0)
        XCTAssertFalse(reset.observed)
        XCTAssertNil(reset.address)
    }

    func testDisappearanceAloneDoesNotSupplyAnAddress() async {
        let usb = ResetTransport([[board(8, port: 2)]])
        let reset = await observeMaskromReset(transport: usb, device: board(6), attempts: 1, intervalMs: 0)
        XCTAssertTrue(reset.observed)
        XCTAssertNil(reset.address)
    }
}

private final class ResetTransport: UsbTransport {
    private var snapshots: [[UsbDevice]?]
    private(set) var openedDevice: UsbDevice?
    private(set) var opened: [UsbDevice] = []
    private(set) var calls: [String] = []
    private var pending: String?
    var failDownload = false
    var isOpen: Bool { openedDevice != nil }

    init(_ snapshots: [[UsbDevice]?]) { self.snapshots = snapshots }

    func discoverDevices() throws -> [UsbDevice] {
        guard !snapshots.isEmpty, let snapshot = snapshots.removeFirst() else {
            throw DDRToolError.transportError("enumeration failed")
        }
        return snapshot
    }
    func open(device: UsbDevice) {
        opened.append(device)
        openedDevice = device
    }
    func close() { openedDevice = nil }
    func downloadBoot(item: CfgItem, payload: Data, lenientFinalChunk: Bool) {}
    func downloadItem(item: CfgItem, payload: Data, address: UInt32) throws {
        if failDownload { throw DDRToolError.transportError("download failed") }
    }
    func downloadParam(item: CfgItem, address: UInt32?, params: [CfgParameter]) {}
    func runItem(item: CfgItem, address: UInt32) {
        calls.append(item.name)
        if item.name == "osregdump" {
            pending = "OSREG_BEGIN\n00000000\n00000000\n1000EAF1\n30000001\nOSREG_END"
        }
    }
    func readPrintf() -> String? {
        defer { pending = nil }
        return pending
    }
    func testDeviceReady() -> DeviceReadyStatus { .init(phase: .finished, resultCode: 0) }
}
