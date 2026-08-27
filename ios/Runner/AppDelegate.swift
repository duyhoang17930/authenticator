import CloudKit
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let appIconChannelName = "app.authenticator/icon"
  private let iCloudSyncChannelName = "app.authenticator/icloud_sync"
  private let vaultRecordType = "VaultSnapshot"
  private let vaultRecordName = "primary"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let appIconChannel = FlutterMethodChannel(
        name: appIconChannelName,
        binaryMessenger: controller.binaryMessenger
      )
      appIconChannel.setMethodCallHandler { [weak self] call, result in
        self?.handleAppIconMethodCall(call, result: result)
      }

      let iCloudSyncChannel = FlutterMethodChannel(
        name: iCloudSyncChannelName,
        binaryMessenger: controller.binaryMessenger
      )
      iCloudSyncChannel.setMethodCallHandler { [weak self] call, result in
        self?.handleICloudSyncMethodCall(call, result: result)
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func handleAppIconMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "supportsAlternateIcons":
      result(UIApplication.shared.supportsAlternateIcons)
    case "getAlternateIconName":
      result(UIApplication.shared.alternateIconName)
    case "setAlternateIconName":
      let arguments = call.arguments as? [String: Any]
      let rawIconName = arguments?["iconName"]
      let iconName = rawIconName is NSNull ? nil : rawIconName as? String
      setAlternateIconName(iconName, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func setAlternateIconName(_ iconName: String?, result: @escaping FlutterResult) {
    guard UIApplication.shared.supportsAlternateIcons else {
      if iconName == nil {
        result(nil)
        return
      }

      result(
        FlutterError(
          code: "alternate_icons_unavailable",
          message: "Alternate app icons are not configured for this build.",
          details: nil
        )
      )
      return
    }

    UIApplication.shared.setAlternateIconName(iconName) { error in
      if let error {
        result(
          FlutterError(
            code: "alternate_icon_change_failed",
            message: error.localizedDescription,
            details: nil
          )
        )
        return
      }

      result(nil)
    }
  }

  private func handleICloudSyncMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getStatus":
      getICloudStatus(result: result)
    case "pushSnapshot":
      guard let arguments = call.arguments as? [String: Any],
            let payload = arguments["payload"] as? String,
            !payload.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
        result(
          FlutterError(
            code: "invalid_payload",
            message: "The vault snapshot is empty.",
            details: nil
          )
        )
        return
      }
      pushSnapshot(payload: payload, result: result)
    case "pullSnapshot":
      pullSnapshot(result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func getICloudStatus(result: @escaping FlutterResult) {
    resolveAccountStatus { status, container, accountError in
      if let accountError {
        DispatchQueue.main.async {
          result(
            FlutterError(
              code: "icloud_status_failed",
              message: accountError.localizedDescription,
              details: nil
            )
          )
        }
        return
      }

      guard status == .available else {
        DispatchQueue.main.async {
          result(self.statusPayload(for: status, container: container, record: nil))
        }
        return
      }

      let database = container.privateCloudDatabase
      database.fetch(withRecordID: self.vaultRecordID) { record, error in
        DispatchQueue.main.async {
          if let ckError = error as? CKError, ckError.code == .unknownItem {
            result(self.statusPayload(for: status, container: container, record: nil))
            return
          }
          if let error {
            result(
              FlutterError(
                code: "icloud_status_failed",
                message: error.localizedDescription,
                details: nil
              )
            )
            return
          }

          result(self.statusPayload(for: status, container: container, record: record))
        }
      }
    }
  }

  private func pushSnapshot(payload: String, result: @escaping FlutterResult) {
    resolveAvailableDatabase(result: result) { database, container in
      let record = CKRecord(recordType: self.vaultRecordType, recordID: self.vaultRecordID)
      record["payload"] = payload as CKRecordValue
      record["deviceName"] = UIDevice.current.name as CKRecordValue
      record["updatedAt"] = Date() as CKRecordValue

      database.save(record) { savedRecord, error in
        DispatchQueue.main.async {
          if let error {
            result(
              FlutterError(
                code: "icloud_push_failed",
                message: error.localizedDescription,
                details: nil
              )
            )
            return
          }

          result(self.statusPayload(for: .available, container: container, record: savedRecord))
        }
      }
    }
  }

  private func pullSnapshot(result: @escaping FlutterResult) {
    resolveAvailableDatabase(result: result) { database, container in
      database.fetch(withRecordID: self.vaultRecordID) { record, error in
        DispatchQueue.main.async {
          if let ckError = error as? CKError, ckError.code == .unknownItem {
            result(
              FlutterError(
                code: "icloud_no_snapshot",
                message: "No iCloud vault has been uploaded yet.",
                details: nil
              )
            )
            return
          }
          if let error {
            result(
              FlutterError(
                code: "icloud_pull_failed",
                message: error.localizedDescription,
                details: nil
              )
            )
            return
          }
          guard let record,
                let payload = record["payload"] as? String,
                !payload.isEmpty else {
            result(
              FlutterError(
                code: "icloud_invalid_snapshot",
                message: "The iCloud vault is missing snapshot data.",
                details: nil
              )
            )
            return
          }

          var response = self.statusPayload(for: .available, container: container, record: record)
          response["payload"] = payload
          result(response)
        }
      }
    }
  }

  private func resolveAvailableDatabase(
    result: @escaping FlutterResult,
    completion: @escaping (CKDatabase, CKContainer) -> Void
  ) {
    resolveAccountStatus { status, container, accountError in
      DispatchQueue.main.async {
        if let accountError {
          result(
            FlutterError(
              code: "icloud_account_status_failed",
              message: accountError.localizedDescription,
              details: nil
            )
          )
          return
        }
        guard status == .available else {
          result(
            FlutterError(
              code: "icloud_account_unavailable",
              message: self.message(for: status),
              details: ["accountStatus": self.id(for: status)]
            )
          )
          return
        }

        completion(container.privateCloudDatabase, container)
      }
    }
  }

  private func resolveAccountStatus(
    completion: @escaping (CKAccountStatus, CKContainer, Error?) -> Void
  ) {
    let container = CKContainer.default()
    container.accountStatus { status, error in
      completion(status, container, error)
    }
  }

  private var vaultRecordID: CKRecord.ID {
    CKRecord.ID(recordName: vaultRecordName)
  }

  private func statusPayload(
    for status: CKAccountStatus,
    container: CKContainer,
    record: CKRecord?
  ) -> [String: Any] {
    let remoteModifiedAt = record?.modificationDate.map { self.iso8601String(from: $0) }
    let deviceName = record?["deviceName"] as? String

    return [
      "isSupported": true,
      "accountStatus": id(for: status),
      "hasRemoteSnapshot": record != nil,
      "remoteModifiedAt": remoteModifiedAt ?? NSNull(),
      "deviceName": deviceName ?? NSNull(),
      "containerIdentifier": container.containerIdentifier ?? NSNull()
    ]
  }

  private func iso8601String(from date: Date) -> String {
    let formatter = ISO8601DateFormatter()
    return formatter.string(from: date)
  }

  private func id(for status: CKAccountStatus) -> String {
    switch status {
    case .available:
      return "available"
    case .noAccount:
      return "noAccount"
    case .restricted:
      return "restricted"
    case .temporarilyUnavailable:
      return "temporarilyUnavailable"
    case .couldNotDetermine:
      return "couldNotDetermine"
    @unknown default:
      return "couldNotDetermine"
    }
  }

  private func message(for status: CKAccountStatus) -> String {
    switch status {
    case .available:
      return "iCloud is available."
    case .noAccount:
      return "Sign in to iCloud on this device to use sync."
    case .restricted:
      return "iCloud access is restricted on this device."
    case .temporarilyUnavailable:
      return "iCloud is temporarily unavailable. Try again later."
    case .couldNotDetermine:
      return "Could not determine the iCloud account status."
    @unknown default:
      return "iCloud sync is not available right now."
    }
  }
}
