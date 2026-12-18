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
            guard let receiptURL = Bundle.main.appStoreReceiptURL else {
                return .sideloaded
            }

            if receiptURL.lastPathComponent == "sandboxReceipt" {
                #if DEBUG
                    return .sideloaded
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

            return .sideloaded
        #endif
    }
}

