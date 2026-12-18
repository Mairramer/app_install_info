package dev.mveloso.app_install_info

import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin

class AppInstallInfoPlugin : FlutterPlugin, AppInstallInfoHostApi {
    private var applicationContext: Context? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = binding.applicationContext
        AppInstallInfoHostApiRegistrar().register(this, binding)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        AppInstallInfoHostApiRegistrar().unregister(this, binding)
        applicationContext = null
    }

    override fun getInstallInfo(): NativeInstallInfo {
        val context = applicationContext
            ?: throw FlutterError("UNAVAILABLE", "Application context is not attached.", null)

        val packageManager = context.packageManager
        val packageName = context.packageName

        val packageInfo = try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(
                    packageName,
                    PackageManager.PackageInfoFlags.of(0L),
                )
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(packageName, 0)
            }
        } catch (e: PackageManager.NameNotFoundException) {
            throw FlutterError("UNAVAILABLE", "Failed to read package info.", e.message)
        }

        val sourceDetails = readInstallSourceDetails(packageManager, packageName)
        val isDebuggable = (context.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        val installSource = mapInstallSource(
            installerPackageName = sourceDetails.installerPackageName,
            isEmulatorDevice = isEmulator(),
            isDebuggable = isDebuggable,
        )

        return NativeInstallInfo(
            installDateEpochMs = packageInfo.firstInstallTime,
            lastUpdateDateEpochMs = packageInfo.lastUpdateTime,
            installSource = installSource,
            installerPackageName = sourceDetails.installerPackageName,
            initiatingPackageName = sourceDetails.initiatingPackageName,
            originatingPackageName = sourceDetails.originatingPackageName,
            updateOwnerPackageName = sourceDetails.updateOwnerPackageName,
            packageSource = sourceDetails.packageSource,
        )
    }

    private data class InstallSourceDetails(
        val installerPackageName: String? = null,
        val initiatingPackageName: String? = null,
        val originatingPackageName: String? = null,
        val updateOwnerPackageName: String? = null,
        val packageSource: NativePackageSource? = null,
    )

    private fun readInstallSourceDetails(
        packageManager: PackageManager,
        packageName: String,
    ): InstallSourceDetails {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                val info = packageManager.getInstallSourceInfo(packageName)
                val packageSource = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    mapPackageSource(info.packageSource)
                } else {
                    null
                }
                val updateOwner = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                    info.updateOwnerPackageName
                } else {
                    null
                }
                InstallSourceDetails(
                    installerPackageName = info.installingPackageName,
                    initiatingPackageName = info.initiatingPackageName,
                    originatingPackageName = info.originatingPackageName,
                    updateOwnerPackageName = updateOwner,
                    packageSource = packageSource,
                )
            } else {
                @Suppress("DEPRECATION")
                InstallSourceDetails(
                    installerPackageName = packageManager.getInstallerPackageName(packageName),
                )
            }
        } catch (_: Exception) {
            InstallSourceDetails()
        }
    }

    private fun mapPackageSource(source: Int): NativePackageSource {
        return when (source) {
            PackageInstaller.PACKAGE_SOURCE_STORE -> NativePackageSource.STORE
            PackageInstaller.PACKAGE_SOURCE_LOCAL_FILE -> NativePackageSource.LOCAL_FILE
            PackageInstaller.PACKAGE_SOURCE_DOWNLOADED_FILE -> NativePackageSource.DOWNLOADED_FILE
            PackageInstaller.PACKAGE_SOURCE_OTHER -> NativePackageSource.OTHER
            else -> NativePackageSource.UNSPECIFIED
        }
    }

    internal fun mapInstallSource(
        installerPackageName: String?,
        isEmulatorDevice: Boolean = isEmulator(),
        isDebuggable: Boolean = false,
    ): NativeInstallSource {
        if (installerPackageName.isNullOrEmpty() ||
            installerPackageName == "com.android.packageinstaller" ||
            installerPackageName == "com.google.android.packageinstaller"
        ) {
            return when {
                isEmulatorDevice -> NativeInstallSource.EMULATOR
                isDebuggable -> NativeInstallSource.DEBUG
                else -> NativeInstallSource.SIDELOADED
            }
        }
        return when (installerPackageName) {
            "com.android.vending" -> NativeInstallSource.GOOGLE_PLAY
            "com.amazon.venezia" -> NativeInstallSource.AMAZON_APP_STORE
            "com.sec.android.app.samsungapps" -> NativeInstallSource.GALAXY_STORE
            "com.huawei.appmarket" -> NativeInstallSource.HUAWEI_APP_GALLERY
            "org.fdroid.fdroid" -> NativeInstallSource.F_DROID
            "com.xiaomi.mipicks", "com.xiaomi.market" -> NativeInstallSource.XIAOMI_GET_APPS
            "com.heytap.market" -> NativeInstallSource.OPPO_APP_MARKET
            "com.bbk.appstore" -> NativeInstallSource.VIVO_APP_STORE
            else -> NativeInstallSource.UNKNOWN
        }
    }

    internal fun isEmulator(): Boolean {
        val fingerprint = Build.FINGERPRINT ?: ""
        val model = Build.MODEL ?: ""
        val manufacturer = Build.MANUFACTURER ?: ""
        val brand = Build.BRAND ?: ""
        val device = Build.DEVICE ?: ""
        val product = Build.PRODUCT ?: ""
        val hardware = Build.HARDWARE ?: ""

        return fingerprint.startsWith("generic") ||
            fingerprint.startsWith("unknown") ||
            model.contains("google_sdk") ||
            model.contains("Emulator") ||
            model.contains("Android SDK built for x86") ||
            manufacturer.contains("Genymotion") ||
            (brand.startsWith("generic") && device.startsWith("generic")) ||
            product == "google_sdk" ||
            product.contains("sdk_gphone") ||
            product.contains("emulator") ||
            hardware.contains("goldfish") ||
            hardware.contains("ranchu")
    }
}
