import DDRCore

/// Observe the original socket after reboot. Disappearance alone proves a reset
/// to the eye-scan caller, but only a subsequent enumeration supplies an address.
func observeMaskromReset(transport: UsbTransport, device: UsbDevice,
                         attempts: Int, intervalMs: UInt64) async -> (observed: Bool, address: UInt8?) {
    try? transport.close()
    var disappeared = false
    for _ in 0..<attempts {
        do { try await Task.sleep(nanoseconds: intervalMs * 1_000_000) }
        catch { break }
        // A failed snapshot says nothing about whether the board left the bus.
        guard let devices = try? transport.discoverDevices() else { continue }
        let matches = devices.filter { $0.deviceID == device.deviceID }
        guard let current = matches.first else {
            disappeared = true
            continue
        }
        guard matches.count == 1, current.usbAddress != 0 else { continue }
        if disappeared || current.usbAddress != device.usbAddress {
            return (true, current.usbAddress)
        }
    }
    return (disappeared, nil)
}
