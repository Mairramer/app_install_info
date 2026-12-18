package dev.mveloso.app_install_info

import android.content.Context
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
        val installSource = mapInstallSource(sourceDetails.installerPackageName)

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

    internal fun mapInstallSource(installerPackageName: String?): NativeInstallSource {
        if (installerPackageName.isNullOrEmpty()) {
            return NativeInstallSource.SIDELOADED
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
            "com.android.packageinstaller",
            "com.google.android.packageinstaller",
            -> NativeInstallSource.SIDELOADED
            else -> NativeInstallSource.UNKNOWN
        }
    }
}
