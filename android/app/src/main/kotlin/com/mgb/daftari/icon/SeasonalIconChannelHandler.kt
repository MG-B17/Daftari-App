package com.mgb.daftari.icon

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Narrow MethodChannel handler that switches between the standard and Ramadan
 * launcher aliases while keeping MainActivity enabled for auth callbacks.
 */
class SeasonalIconChannelHandler private constructor(
    private val context: Context,
    private val channel: MethodChannel,
) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL_NAME = "com.mgb.daftari/seasonal_icon"
        private const val METHOD_SET_LAUNCHER_ICON = "setLauncherIcon"
        private const val ARG_ICON = "icon"
        private const val ICON_STANDARD = "standard"
        private const val ICON_RAMADAN = "ramadan"
        private const val STANDARD_ALIAS_SUFFIX = ".StandardLauncherAlias"
        private const val RAMADAN_ALIAS_SUFFIX = ".RamadanLauncherAlias"

        fun attach(
            context: Context,
            messenger: BinaryMessenger,
        ): SeasonalIconChannelHandler {
            val channel = MethodChannel(messenger, CHANNEL_NAME)
            val handler = SeasonalIconChannelHandler(
                context = context.applicationContext,
                channel = channel,
            )
            channel.setMethodCallHandler(handler)
            return handler
        }
    }

    fun detach() {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            METHOD_SET_LAUNCHER_ICON -> {
                val icon = call.argument<String>(ARG_ICON)?.trim().orEmpty()
                try {
                    val changed = applyIcon(icon)
                    result.success(changed)
                } catch (error: IllegalArgumentException) {
                    result.error("INVALID_ICON", error.message, null)
                } catch (error: Throwable) {
                    result.error("SEASONAL_ICON_ERROR", error.message, null)
                }
            }

            else -> result.notImplemented()
        }
    }

    private fun applyIcon(icon: String): Boolean {
        val targetRamadan = when (icon) {
            ICON_STANDARD -> false
            ICON_RAMADAN -> true
            else -> throw IllegalArgumentException("Unsupported launcher icon: $icon")
        }

        val pm = context.packageManager
        val standardComponent = ComponentName(
            context.packageName,
            "${context.packageName}$STANDARD_ALIAS_SUFFIX",
        )
        val ramadanComponent = ComponentName(
            context.packageName,
            "${context.packageName}$RAMADAN_ALIAS_SUFFIX",
        )

        val standardEnabled = isAliasEnabled(pm, standardComponent, defaultEnabled = true)
        val ramadanEnabled = isAliasEnabled(pm, ramadanComponent, defaultEnabled = false)

        val alreadyMatches = if (targetRamadan) {
            ramadanEnabled && !standardEnabled
        } else {
            standardEnabled && !ramadanEnabled
        }
        if (alreadyMatches) {
            return false
        }

        val (enableTarget, disableTarget) = if (targetRamadan) {
            ramadanComponent to standardComponent
        } else {
            standardComponent to ramadanComponent
        }

        // Enable the target alias first so the launcher always has one active
        // entry even if the process stops before the second call finishes.
        pm.setComponentEnabledSetting(
            enableTarget,
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
            PackageManager.DONT_KILL_APP,
        )
        pm.setComponentEnabledSetting(
            disableTarget,
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
            PackageManager.DONT_KILL_APP,
        )
        return true
    }

    private fun isAliasEnabled(
        pm: PackageManager,
        component: ComponentName,
        defaultEnabled: Boolean,
    ): Boolean {
        return when (pm.getComponentEnabledSetting(component)) {
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED_USER,
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED_UNTIL_USED -> false
            PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> defaultEnabled
            else -> defaultEnabled
        }
    }
}
