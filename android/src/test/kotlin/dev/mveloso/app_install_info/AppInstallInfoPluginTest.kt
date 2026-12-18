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

        assertEquals(NativeInstallSource.GOOGLE_PLAY, plugin.mapInstallSource("com.android.vending"))
        assertEquals(NativeInstallSource.AMAZON_APP_STORE, plugin.mapInstallSource("com.amazon.venezia"))
        assertEquals(NativeInstallSource.GALAXY_STORE, plugin.mapInstallSource("com.sec.android.app.samsungapps"))
        assertEquals(NativeInstallSource.HUAWEI_APP_GALLERY, plugin.mapInstallSource("com.huawei.appmarket"))
        assertEquals(NativeInstallSource.F_DROID, plugin.mapInstallSource("org.fdroid.fdroid"))
        assertEquals(NativeInstallSource.XIAOMI_GET_APPS, plugin.mapInstallSource("com.xiaomi.mipicks"))
        assertEquals(NativeInstallSource.XIAOMI_GET_APPS, plugin.mapInstallSource("com.xiaomi.market"))
        assertEquals(NativeInstallSource.OPPO_APP_MARKET, plugin.mapInstallSource("com.heytap.market"))
        assertEquals(NativeInstallSource.VIVO_APP_STORE, plugin.mapInstallSource("com.bbk.appstore"))
        assertEquals(NativeInstallSource.SIDELOADED, plugin.mapInstallSource(null))
        assertEquals(NativeInstallSource.SIDELOADED, plugin.mapInstallSource(""))
        assertEquals(NativeInstallSource.SIDELOADED, plugin.mapInstallSource("com.android.packageinstaller"))
        assertEquals(NativeInstallSource.SIDELOADED, plugin.mapInstallSource("com.google.android.packageinstaller"))
        assertEquals(NativeInstallSource.UNKNOWN, plugin.mapInstallSource("com.example.custominstaller"))
    }
}
