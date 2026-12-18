package dev.mveloso.app_install_info

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

internal class AppInstallInfoPluginTest {
    @Test
    fun getInstallInfo_whenDetached_throwsUnavailableError() {
        val plugin = AppInstallInfoPlugin()

        val error = assertFailsWith<FlutterError> {
            plugin.getInstallInfo()
        }

        assertEquals("UNAVAILABLE", error.code)
    }

    @Test
    fun mapInstallSource_mapsKnownStoresAndSideloadInstallers() {
        val plugin = AppInstallInfoPlugin()

        assertEquals(NativeInstallSource.GOOGLE_PLAY, plugin.mapInstallSource("com.android.vending", isEmulatorDevice = false))
        assertEquals(NativeInstallSource.GOOGLE_PLAY, plugin.mapInstallSource("com.android.vending", isEmulatorDevice = true))
        assertEquals(NativeInstallSource.AMAZON_APP_STORE, plugin.mapInstallSource("com.amazon.venezia", isEmulatorDevice = false))
        assertEquals(NativeInstallSource.GALAXY_STORE, plugin.mapInstallSource("com.sec.android.app.samsungapps", isEmulatorDevice = false))
        assertEquals(NativeInstallSource.HUAWEI_APP_GALLERY, plugin.mapInstallSource("com.huawei.appmarket", isEmulatorDevice = false))
        assertEquals(NativeInstallSource.F_DROID, plugin.mapInstallSource("org.fdroid.fdroid", isEmulatorDevice = false))
        assertEquals(NativeInstallSource.XIAOMI_GET_APPS, plugin.mapInstallSource("com.xiaomi.mipicks", isEmulatorDevice = false))
        assertEquals(NativeInstallSource.XIAOMI_GET_APPS, plugin.mapInstallSource("com.xiaomi.market", isEmulatorDevice = false))
        assertEquals(NativeInstallSource.OPPO_APP_MARKET, plugin.mapInstallSource("com.heytap.market", isEmulatorDevice = false))
        assertEquals(NativeInstallSource.VIVO_APP_STORE, plugin.mapInstallSource("com.bbk.appstore", isEmulatorDevice = false))
        assertEquals(NativeInstallSource.SIDELOADED, plugin.mapInstallSource(null, isEmulatorDevice = false))
        assertEquals(NativeInstallSource.SIDELOADED, plugin.mapInstallSource("", isEmulatorDevice = false))
        assertEquals(NativeInstallSource.SIDELOADED, plugin.mapInstallSource("com.android.packageinstaller", isEmulatorDevice = false))
        assertEquals(NativeInstallSource.SIDELOADED, plugin.mapInstallSource("com.google.android.packageinstaller", isEmulatorDevice = false))
        assertEquals(NativeInstallSource.EMULATOR, plugin.mapInstallSource(null, isEmulatorDevice = true))
        assertEquals(NativeInstallSource.EMULATOR, plugin.mapInstallSource(null, isEmulatorDevice = true, isDebuggable = true))
        assertEquals(NativeInstallSource.EMULATOR, plugin.mapInstallSource("com.android.packageinstaller", isEmulatorDevice = true))
        assertEquals(NativeInstallSource.DEBUG, plugin.mapInstallSource(null, isEmulatorDevice = false, isDebuggable = true))
        assertEquals(NativeInstallSource.DEBUG, plugin.mapInstallSource("com.google.android.packageinstaller", isEmulatorDevice = false, isDebuggable = true))
        assertEquals(NativeInstallSource.GOOGLE_PLAY, plugin.mapInstallSource("com.android.vending", isEmulatorDevice = false, isDebuggable = true))
        assertEquals(NativeInstallSource.UNKNOWN, plugin.mapInstallSource("com.example.custominstaller", isEmulatorDevice = false))
    }
}
