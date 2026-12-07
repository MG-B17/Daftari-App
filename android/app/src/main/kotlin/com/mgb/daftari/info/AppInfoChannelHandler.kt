package com.mgb.daftari.info

import android.content.Context
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Lightweight MethodChannel handler exposing installed Android package version
 * metadata to Dart without extra third-party dependencies.
 */
class AppInfoChannelHandler private constructor(
    private val context: Context,
    private val channel: MethodChannel,
) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL_NAME = "com.mgb.daftari/app_info"
        private const val METHOD_GET_APP_VERSION = "getAppVersion"

        fun attach(
            context: Context,
            messenger: BinaryMessenger,
        ): AppInfoChannelHandler {
            val channel = MethodChannel(messenger, CHANNEL_NAME)
            val handler = AppInfoChannelHandler(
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
            METHOD_GET_APP_VERSION -> {
                try {
                    val info = readPackageInfo()
                    val versionName = info.versionName?.trim().orEmpty()
                    val buildNumber = readBuildNumber(info).toString()
                    result.success(
                        mapOf(
                            "versionName" to versionName,
                            "buildNumber" to buildNumber,
                        ),
                    )
                } catch (error: Throwable) {
                    result.error("APP_INFO_ERROR", error.message, null)
                }
            }

            else -> result.notImplemented()
        }
    }

    @Suppress("DEPRECATION")
    private fun readPackageInfo(): PackageInfo {
        val pm = context.packageManager
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.getPackageInfo(
                context.packageName,
                PackageManager.PackageInfoFlags.of(0),
            )
        } else {
            pm.getPackageInfo(context.packageName, 0)
        }
    }

    @Suppress("DEPRECATION")
    private fun readBuildNumber(info: PackageInfo): Long {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            info.longVersionCode
        } else {
            info.versionCode.toLong()
        }
    }
}
