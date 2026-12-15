package dev.mveloso.app_install_info

import android.content.Context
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

        val installerPackageName = getInstallerPackageName(packageManager, packageName)
        val installSource = mapInstallSource(installerPackageName)

        return NativeInstallInfo(
            installDateEpochMs = packageInfo.firstInstallTime,
            lastUpdateDateEpochMs = packageInfo.lastUpdateTime,
            installSource = installSource,
            installerPackageName = installerPackageName,
        )
    }

    private fun getInstallerPackageName(
        packageManager: PackageManager,
        packageName: String,
    ): String? {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                packageManager.getInstallSourceInfo(packageName).installingPackageName
            } else {
                @Suppress("DEPRECATION")
                packageManager.getInstallerPackageName(packageName)
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun mapInstallSource(installerPackageName: String?): NativeInstallSource {
        if (installerPackageName.isNullOrEmpty()) {
            return NativeInstallSource.SIDELOADED
        }
        return when (installerPackageName) {
            "com.android.vending" -> NativeInstallSource.GOOGLE_PLAY
            "com.amazon.venezia" -> NativeInstallSource.AMAZON_APP_STORE
            "com.sec.android.app.samsungapps" -> NativeInstallSource.GALAXY_STORE
            "com.huawei.appmarket" -> NativeInstallSource.HUAWEI_APP_GALLERY
            else -> NativeInstallSource.UNKNOWN
        }
    }
}
