import CoreAudio
import CoreBluetooth
import Foundation
@preconcurrency import IOBluetooth
import os

private let headphonesLog = Logger(subsystem: "net.gerdan.Pegel", category: "headphones")

/// Bluetooth headphones that know whether they are worn (AirPods), including those macOS keeps hidden.
///
/// macOS connects AirPods by itself, but with their audio device hidden, and shows and selects it only once the
/// Mac is idle. The proxy driver keeps an output stream open, so the Mac never counts as idle: the AirPods stay
/// hidden, are missing from the list of devices, and setting them as the default output is ignored without an
/// error. A connection that an app asks for is not hidden, so `reveal` disconnects and connects once.
@MainActor
final class BluetoothHeadphones: NSObject, CBCentralManagerDelegate {
    struct State: Equatable {
        /// UID of the output device.
        let uid: String
        let device: AudioDeviceID
        let hidden: Bool
        /// nil: these headphones do not say.
        let worn: Bool?
    }

    /// The connected headphones that have an audio device, by Bluetooth address.
    private(set) var states: [String: State] = [:]
    /// The UID that is being connected anew right now.
    private(set) var revealing: String?
    /// Something changed: connected, gone, shown, put on, taken off.
    var onChange: (() -> Void)?

    /// Only asks for the permission and says when it is there; everything else is IOBluetooth.
    private var permission: CBCentralManager?
    private var connectNotification: IOBluetoothUserNotification?
    private var timer: Timer?

    /// Makes macOS ask for the Bluetooth permission the first time; the work starts when it is granted.
    func start() {
        permission = CBCentralManager(delegate: self, queue: .main, options: [CBCentralManagerOptionShowPowerAlertKey: false])
    }

    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        MainActor.assumeIsolated {
            guard CBCentralManager.authorization == .allowedAlways, central.state == .poweredOn else { return }
            if connectNotification == nil {
                connectNotification = IOBluetoothDevice.register(forConnectNotifications: self, selector: #selector(connected(_:device:)))
            }
            update()
        }
    }

    @objc private func connected(_ notification: IOBluetoothUserNotification, device: IOBluetoothDevice) {
        guard Self.isHeadphones(device) else { return }
        setPolling(true)
    }

    private static func isHeadphones(_ device: IOBluetoothDevice) -> Bool {
        device.deviceClassMajor == kBluetoothDeviceClassMajorAudio
    }

    private static func connectedHeadphones() -> [IOBluetoothDevice] {
        (IOBluetoothDevice.pairedDevices() as? [IOBluetoothDevice] ?? []).filter { isHeadphones($0) && $0.isConnected() }
    }

    private static func outputUID(_ address: String) -> String { address.uppercased() + ":output" }

    /// Reads the state of all connected headphones. Hidden devices are not announced by Core Audio, so this
    /// is repeated every second, but only while headphones are connected.
    func update() {
        let connected = Self.connectedHeadphones()
        var found: [String: State] = [:]
        for headphones in connected {
            guard let address = headphones.addressString else { continue }
            let uid = Self.outputUID(address)
            let device = AudioSystem.translate(uid: uid, selector: kAudioHardwarePropertyTranslateUIDToDevice)
            guard device != AudioSystem.unknown else { continue }
            found[address] = State(uid: uid, device: device, hidden: AudioSystem.isHidden(device), worn: Self.worn(device))
        }
        setPolling(!connected.isEmpty || revealing != nil)
        guard found != states else { return }
        states = found
        onChange?()
    }

    private func setPolling(_ on: Bool) {
        guard on != (timer != nil) else { return }
        timer?.invalidate()
        timer = nil
        guard on else { return }
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.update() }
        }
        timer.tolerance = 0.3
        // Also while a menu is open.
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    /// Undocumented properties of Apple's Bluetooth audio devices, read from a pair of AirPods Pro 3 on macOS 27.2:
    /// `iede` 1 = ear detection is on, `iesp` / `iess` = first / second earbud, 1 = in the ear.
    private static func worn(_ device: AudioDeviceID) -> Bool? {
        func value(_ code: String) -> UInt32? {
            AudioSystem.read(device, AudioSystem.address(code.utf8.reduce(0) { $0 << 8 | UInt32($1) }), initial: UInt32(0))
        }
        guard value("iede") == 1, let first = value("iesp") else { return nil }
        return first == 1 || value("iess") == 1
    }

    // MARK: Showing a hidden device

    /// Gives macOS `patience` seconds to show the device by itself, then disconnects and connects the headphones, which
    /// takes two to four seconds and is heard in them as two sounds.
    func reveal(uid: String, patience: TimeInterval, completion: @escaping (Bool) -> Void) {
        guard revealing == nil, let address = states.first(where: { $0.value.uid == uid })?.key,
              let headphones = IOBluetoothDevice(addressString: address) else { return completion(false) }
        revealing = uid
        setPolling(true)
        let finish: (Bool) -> Void = { [weak self] shown in
            guard let self else { return }
            headphonesLog.notice("reveal finished, shown \(shown, privacy: .public)")
            self.revealing = nil
            self.update()
            completion(shown)
        }
        waitForSystem(uid: uid, until: Date().addingTimeInterval(patience)) { [weak self] shown in
            if shown { return finish(true) }
            headphonesLog.notice("still hidden, connecting anew")
            headphones.closeConnection()
            self?.step(headphones, uid: uid, started: Date(), asked: nil, closedAgain: false, completion: finish)
        }
    }

    private static func isShown(_ uid: String) -> Bool {
        let device = AudioSystem.translate(uid: uid, selector: kAudioHardwarePropertyTranslateUIDToDevice)
        return device != AudioSystem.unknown && !AudioSystem.isHidden(device)
    }

    private func waitForSystem(uid: String, until end: Date, completion: @escaping (Bool) -> Void) {
        if Self.isShown(uid) { return completion(true) }
        if Date() >= end { return completion(false) }
        let timer = Timer(timeInterval: 0.2, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.waitForSystem(uid: uid, until: end, completion: completion) }
        }
        RunLoop.main.add(timer, forMode: .common)
    }

    private func step(_ headphones: IOBluetoothDevice, uid: String, started: Date, asked: Date?, closedAgain: Bool,
                      completion: @escaping (Bool) -> Void) {
        let timer = Timer(timeInterval: 0.25, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                var asked = asked, closedAgain = closedAgain
                let elapsed = Date().timeIntervalSince(started)
                if headphones.isConnected() {
                    let device = AudioSystem.translate(uid: uid, selector: kAudioHardwarePropertyTranslateUIDToDevice)
                    if device != AudioSystem.unknown {
                        if !AudioSystem.isHidden(device) { return completion(true) }
                        // macOS was faster and connected them hidden again: once more.
                        if asked != nil, !closedAgain {
                            closedAgain = true
                            asked = nil
                            headphones.closeConnection()
                        }
                    }
                } else if elapsed > 0.8, asked.map({ Date().timeIntervalSince($0) > 3 }) ?? true {
                    // Asked for right after the disconnect, a connection is accepted but never made.
                    asked = Date()
                    headphonesLog.notice("connecting, \(elapsed, privacy: .public) s after disconnecting")
                    // With a target it returns at once; the state is read above.
                    headphones.openConnection(self)
                }
                if elapsed > 15 { return completion(false) }
                self.step(headphones, uid: uid, started: started, asked: asked, closedAgain: closedAgain, completion: completion)
            }
        }
        RunLoop.main.add(timer, forMode: .common)
    }

    @objc func connectionComplete(_ device: IOBluetoothDevice!, status: IOReturn) {}
}
