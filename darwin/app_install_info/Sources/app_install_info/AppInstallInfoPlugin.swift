import Foundation

#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#endif

public class AppInstallInfoPlugin: NSObject, FlutterPlugin, AppInstallInfoHostApi {
    public static func register(with registrar: FlutterPluginRegistrar) {
        let instance = AppInstallInfoPlugin()
        #if os(iOS)
            registrar.publish(instance)
        #endif
        AppInstallInfoHostApiSetup.register(api: instance, registrar: registrar)
    }

    #if os(iOS)
        public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
            AppInstallInfoHostApiSetup.unregister(api: self, registrar: registrar)
        }
    #endif

    func getInstallInfo() throws -> NativeInstallInfo {
        guard let documentsURL = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        ).first else {
            throw PigeonError(
                code: "UNAVAILABLE",
                message: "Could not locate application documents directory.",
                details: nil
            )
        }

        let installDate: Date
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: documentsURL.path)
            guard let creationDate = attributes[.creationDate] as? Date else {
                throw PigeonError(
                    code: "UNAVAILABLE",
                    message: "Could not read documents directory creation date.",
                    details: nil
                )
            }
            installDate = creationDate
        } catch let error as PigeonError {
            throw error
        } catch {
            throw PigeonError(
                code: "FAILED",
                message: error.localizedDescription,
                details: nil
            )
        }

        let lastUpdateDate = readBundleDate() ?? installDate
        let installSource = detectInstallSource()

        return NativeInstallInfo(
            installDateEpochMs: Int64(installDate.timeIntervalSince1970 * 1000),
            lastUpdateDateEpochMs: Int64(lastUpdateDate.timeIntervalSince1970 * 1000),
            installSource: installSource,
            installerPackageName: nil,
            initiatingPackageName: nil,
            originatingPackageName: nil,
            updateOwnerPackageName: nil,
            packageSource: nil
        )
    }

    private func readBundleDate() -> Date? {
        let bundlePath = Bundle.main.bundleURL.path
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: bundlePath) else {
            return nil
        }
        return (attributes[.creationDate] as? Date) ?? (attributes[.modificationDate] as? Date)
    }

    private func detectInstallSource() -> NativeInstallSource {
        #if targetEnvironment(simulator)
            return .simulator
        #else
            if let receiptURL = Bundle.main.appStoreReceiptURL {
                if receiptURL.lastPathComponent == "sandboxReceipt" {
                    #if DEBUG
                        return .debug
                    #else
                        return .testFlight
                    #endif
                }

                if FileManager.default.fileExists(atPath: receiptURL.path) {
                    #if os(macOS)
                        return .macAppStore
                    #else
                        return .appStore
                    #endif
                }
            }

            if let profileSource = detectMobileProvisionSource() {
                return profileSource
            }

            #if DEBUG
                return .debug
            #else
                return .sideloaded
            #endif
        #endif
    }

    private func detectMobileProvisionSource() -> NativeInstallSource? {
        #if os(macOS)
            let profileURL = Bundle.main.bundleURL
                .appendingPathComponent("Contents")
                .appendingPathComponent("embedded.mobileprovision")
        #else
            guard let profileURL = Bundle.main.url(
                forResource: "embedded",
                withExtension: "mobileprovision"
            ) else {
                return nil
            }
        #endif

        guard let data = try? Data(contentsOf: profileURL) else {
            return nil
        }

        return Self.parseMobileProvision(data: data)
    }

    static func parseMobileProvision(data: Data) -> NativeInstallSource? {
        guard let content = String(data: data, encoding: .isoLatin1),
            let startRange = content.range(of: "<?xml"),
            let endRange = content.range(of: "</plist>")
        else {
            return nil
        }

        let plistString = String(content[startRange.lowerBound..<endRange.upperBound])
        guard let plistData = plistString.data(using: .utf8),
            let plist = try? PropertyListSerialization.propertyList(
                from: plistData,
                options: [],
                format: nil
            ) as? [String: Any]
        else {
            return nil
        }

        if let entitlements = plist["Entitlements"] as? [String: Any],
            entitlements["get-task-allow"] as? Bool == true
        {
            return .debug
        }

        if plist["ProvisionsAllDevices"] as? Bool == true {
            return .enterprise
        }

        if let devices = plist["ProvisionedDevices"] as? [String], !devices.isEmpty {
            return .adHoc
        }

        return nil
    }
}

