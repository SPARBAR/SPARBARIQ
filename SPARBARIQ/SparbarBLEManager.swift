import Foundation
import Combine
import FitBleKit
import CoreBluetooth

final class SparbarBLEManager: NSObject, ObservableObject {

    static let shared = SparbarBLEManager()

    // MARK: - Published UI States
    @Published var devices: [[String: Any]] = []
    @Published var bluetoothReady: Bool = false
    @Published var isScanning: Bool = false
    @Published var isConnecting: Bool = false
    @Published var statusText: String = "Ready"

    // Two-sensor state
    @Published var isLeftConnected: Bool = false
    @Published var isRightConnected: Bool = false
    var isConnected: Bool { isLeftConnected && isRightConnected }

    // Live punch stats
    @Published var punchCount: Int = 0
    @Published var lastPower: Double = 0
    @Published var lastSpeed: Double = 0
    @Published var lastType: Int = 0

    // Optional counters
    @Published var leftCount: Int = 0
    @Published var rightCount: Int = 0
    @Published var jabCount: Int = 0
    @Published var hookCount: Int = 0
    @Published var powerPunchCount: Int = 0

    // MARK: - Private BLE Objects
    private var scanner: FBKApiScanDevices?

    // One boxing instance per sensor (safer for many SDKs)
    private var boxingLeft: FBKApiBoxing?
    private var boxingRight: FBKApiBoxing?

    // Found sensor UUIDs
    private var foundLeftUUID: String?
    private var foundRightUUID: String?

    private enum Side { case left, right }
    private var currentlyConnecting: Side?

    private var seenNames = Set<String>()
    private var lastDiscoveryPrint = Date.distantPast
    private var scanTimeoutWorkItem: DispatchWorkItem?

    override init() {
        super.init()

        print("BLE Manager Initialised")

        scanner = FBKApiScanDevices()
        scanner?.delegate = self

        let left = FBKApiBoxing()
        left.delegate = self
        left.dataSource = self
        left.deviceType = BleDeviceBoxing
        boxingLeft = left

        let right = FBKApiBoxing()
        right.delegate = self
        right.dataSource = self
        right.deviceType = BleDeviceBoxing
        boxingRight = right

        statusText = "Bluetooth Ready"
    }

    // MARK: - Public

    func connectSensors() {
        print("Connect pressed")

        guard bluetoothReady else {
            print("Bluetooth not ready")
            statusText = "Bluetooth Off"
            return
        }

        guard !isScanning && !isConnecting else {
            print("Already scanning/connecting — ignoring")
            statusText = "Connecting…"
            return
        }

        // Reset scan/connect state (IMPORTANT for singleton)
        isLeftConnected = false
        isRightConnected = false
        foundLeftUUID = nil
        foundRightUUID = nil
        currentlyConnecting = nil
        seenNames.removeAll()
        lastDiscoveryPrint = Date.distantPast

        // Reset stats
        punchCount = 0
        lastPower = 0
        lastSpeed = 0
        lastType = 0
        leftCount = 0
        rightCount = 0
        jabCount = 0
        hookCount = 0
        powerPunchCount = 0

        statusText = "Scanning for sensors…"
        startScan()
    }

    func disconnectAll() {
        stopScan()
        DispatchQueue.main.async {
            self.isScanning = false
            self.isConnecting = false
            self.isLeftConnected = false
            self.isRightConnected = false
            self.foundLeftUUID = nil
            self.foundRightUUID = nil
            self.currentlyConnecting = nil
            self.statusText = "Disconnected"
        }
    }
}

// MARK: - Scanning

extension SparbarBLEManager {

    private func startScan() {
        guard !isScanning else { return }

        isScanning = true
        print("Attempting scan...")

        // Keep this at the value that was working for you previously
        scanner?.startScanBleApi(nil, isRealTimeDevice: false, withRssi: 70)

        scanTimeoutWorkItem?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            self.stopScan()

            if self.foundLeftUUID == nil && self.foundRightUUID == nil {
                print("Scan timeout — found none")
                self.statusText = "No sensors found"
            } else if self.foundLeftUUID == nil || self.foundRightUUID == nil {
                print("Scan timeout — still missing a sensor")
                self.statusText = "Found one sensor — power the other"
            }
        }
        scanTimeoutWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 12.0, execute: work)
    }

    private func stopScan() {
        scanner?.stopScanBleApi()
        isScanning = false
        print("Scan stopped")
    }

    private func connectIfReady() {
        guard let leftUUID = foundLeftUUID, let rightUUID = foundRightUUID else { return }
        guard !isConnecting else { return }

        scanTimeoutWorkItem?.cancel()
        stopScan()

        isConnecting = true
        currentlyConnecting = .left
        statusText = "Connecting Left…"

        print("Connecting LEFT using UUID:", leftUUID)
        boxingLeft?.startConnectBleApi(leftUUID, andIdType: DeviceIdUUID)

        _ = rightUUID
    }

    private func connectRightIfNeeded() {
        guard isLeftConnected, !isRightConnected else { return }
        guard let rightUUID = foundRightUUID else { return }

        currentlyConnecting = .right
        statusText = "Connecting Right…"
        print("Connecting RIGHT using UUID:", rightUUID)
        boxingRight?.startConnectBleApi(rightUUID, andIdType: DeviceIdUUID)
    }

    private func sideFor(bleDevice: Any?) -> Side? {
        // Best-effort attribution
        if let p = bleDevice as? CBPeripheral {
            let uuid = p.identifier.uuidString
            if uuid == foundLeftUUID { return .left }
            if uuid == foundRightUUID { return .right }
        }

        if let dict = bleDevice as? [String: Any] {
            if let name = dict["localName"] as? String {
                if name.contains("BX100-L") { return .left }
                if name.contains("BX100-R") { return .right }
            }
        }

        let desc = String(describing: bleDevice ?? "")
        if desc.contains("BX100-L") { return .left }
        if desc.contains("BX100-R") { return .right }
        if let l = foundLeftUUID, desc.contains(l) { return .left }
        if let r = foundRightUUID, desc.contains(r) { return .right }

        return nil
    }
}

// MARK: - Scan Delegate

extension SparbarBLEManager: FBKApiScanDevicesDelegate {

    func phoneBleStatus(_ isPoweredOn: Bool) {
        bluetoothReady = isPoweredOn
        print("Bluetooth Powered On:", isPoweredOn)
        DispatchQueue.main.async {
            self.statusText = isPoweredOn ? "Bluetooth Ready" : "Bluetooth Off"
        }
    }

    func getDeviceList(_ deviceList: [Any]!) {
        guard let list = deviceList else { return }

        let bxDevices: [[String: Any]] = list.compactMap { item in
            guard let dict = item as? [String: Any],
                  let name = dict["localName"] as? String else { return nil }

            guard name.hasPrefix("BX100-L") || name.hasPrefix("BX100-R") else { return nil }

            // Prefer connectable devices
            if let adv = dict["advertisementData"] as? [String: Any],
               let connectable = adv["kCBAdvDataIsConnectable"] as? Bool,
               connectable == false {
                return nil
            }
            return dict
        }

        guard !bxDevices.isEmpty else { return }

        DispatchQueue.main.async {
            self.devices = bxDevices

            var newlySeen: [String] = []

            for d in bxDevices {
                guard let name = d["localName"] as? String,
                      let peripheral = d["peripheral"] as? CBPeripheral else { continue }

                if !self.seenNames.contains(name) {
                    self.seenNames.insert(name)
                    newlySeen.append(name)
                }

                let uuid = peripheral.identifier.uuidString
                if name.hasPrefix("BX100-L") { self.foundLeftUUID = uuid }
                if name.hasPrefix("BX100-R") { self.foundRightUUID = uuid }
            }

            if !newlySeen.isEmpty, Date().timeIntervalSince(self.lastDiscoveryPrint) > 0.8 {
                self.lastDiscoveryPrint = Date()
                print("Discovered:", newlySeen)
            }

            if self.foundLeftUUID != nil && self.foundRightUUID == nil {
                self.statusText = "Left found — scanning for Right…"
            } else if self.foundRightUUID != nil && self.foundLeftUUID == nil {
                self.statusText = "Right found — scanning for Left…"
            } else if self.foundLeftUUID != nil && self.foundRightUUID != nil {
                self.statusText = "Both found — connecting…"
                self.connectIfReady()
            }
        }
    }
}

// MARK: - Connection Layer

extension SparbarBLEManager: FBKApiBsaeDataSource {

    func bleConnect(_ status: DeviceBleStatus, andDevice bleDevice: Any!) {
        print("Connection Status:", status.rawValue)

        if status == DeviceBleConnected {
            print("✅ CONNECTED")

            let side = currentlyConnecting ?? sideFor(bleDevice: bleDevice)

            DispatchQueue.main.async {
                if side == .left {
                    self.isLeftConnected = true
                    self.statusText = "Left connected — connecting Right…"
                } else if side == .right {
                    self.isRightConnected = true
                    self.statusText = "Sensors connected"
                } else {
                    self.statusText = "Sensor connected"
                }
            }

            // ✅ CRITICAL FIX:
            // Only call setBoxingTime() for the sensor that just connected.
            if side == .left {
                boxingLeft?.setBoxingTime()
            } else if side == .right {
                boxingRight?.setBoxingTime()
            }

            // Continue to connect right after left is stable
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                self.connectRightIfNeeded()

                if self.isConnected {
                    self.isConnecting = false
                    self.currentlyConnecting = nil
                    self.statusText = "Ready"
                }
            }
        }

        if status == DeviceBleDisconneced {
            print("❌ DISCONNECTED")

            DispatchQueue.main.async {
                self.isLeftConnected = false
                self.isRightConnected = false
                self.isConnecting = false
                self.currentlyConnecting = nil
                self.statusText = "Disconnected"
            }
        }
    }

    func bleConnectError(_ error: Any!, andDevice bleDevice: Any!) {
        print("Connection Error:", error ?? "")

        DispatchQueue.main.async {
            self.isConnecting = false
            self.isScanning = false
            self.isLeftConnected = false
            self.isRightConnected = false
            self.currentlyConnecting = nil
            self.statusText = "Connection failed"
        }
    }

    // Required protocol stubs
    func bleConnectLog(_ logString: String!, andDevice bleDevice: Any!) {}
    func devicePower(_ power: String!, andDevice bleDevice: Any!) {}
    func deviceFirmware(_ version: String!, andDevice bleDevice: Any!) {}
    func deviceHardware(_ version: String!, andDevice bleDevice: Any!) {}
    func deviceSoftware(_ version: String!, andDevice bleDevice: Any!) {}
    func privateVersion(_ versionMap: [AnyHashable : Any]!, andDevice bleDevice: Any!) {}
    func privateMacAddress(_ macMap: [AnyHashable : Any]!, andDevice bleDevice: Any!) {}
    func deviceSystemData(_ systemData: Data!, andDevice bleDevice: Any!) {}
    func deviceModelString(_ modelString: String!, andDevice bleDevice: Any!) {}
    func deviceSerialNumber(_ serialNumber: String!, andDevice bleDevice: Any!) {}
    func deviceManufacturerName(_ manufacturerName: String!, andDevice bleDevice: Any!) {}
    func deviceBaseInfo(_ baseInfo: FBKApiBaseInfo!, andDevice bleDevice: Any!) {}
}

// MARK: - Boxing Data

extension SparbarBLEManager: FBKApiBoxingDelegate {

    func armBandVersion(_ version: String!, andDevice bleDevice: Any!) {
        print("Hardware Version:", version ?? "")
    }

    func realtimeFistInfo(_ fistDic: [AnyHashable : Any]!, andDevice bleDevice: Any!) {
        guard let fistDic = fistDic else { return }

        DispatchQueue.main.async {
            self.punchCount += 1

            if let power = fistDic["fistPower"] as? Double { self.lastPower = power }
            if let speed = fistDic["fistSpeed"] as? Double { self.lastSpeed = speed }
            if let type  = fistDic["fistType"]  as? Int    { self.lastType  = type }

            switch self.lastType {
            case 1: self.jabCount += 1
            case 2: self.hookCount += 1
            case 3: self.powerPunchCount += 1
            default: break
            }

            // Best-effort L/R attribution
            if let side = self.sideFor(bleDevice: bleDevice) {
                if side == .left { self.leftCount += 1 } else { self.rightCount += 1 }
            }
        }
    }

    func realtimeAxis(_ axisList: [Any]!, withSort sortNo: Int32, andTimestamps timestamps: Int, andDevice bleDevice: Any!) {
        // optional
    }

    func armBoxingDetailData(_ dataDic: [AnyHashable : Any]!, andDevice bleDevice: Any!) {}
    func boxingAxisSwitchResult(_ status: Bool, andDevice bleDevice: Any!) {}
}
