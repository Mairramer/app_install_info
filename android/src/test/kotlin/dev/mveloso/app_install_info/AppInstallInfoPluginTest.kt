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
}
