package com.mgb.daftari

import com.mgb.daftari.backup.BackupChannelHandler
import com.mgb.daftari.icon.SeasonalIconChannelHandler
import com.mgb.daftari.info.AppInfoChannelHandler
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterFragmentActivity() {
    private var backupChannelHandler: BackupChannelHandler? = null
    private var appInfoChannelHandler: AppInfoChannelHandler? = null
    private var seasonalIconChannelHandler: SeasonalIconChannelHandler? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        backupChannelHandler?.detach()
        backupChannelHandler = BackupChannelHandler.attach(
            context = applicationContext,
            messenger = flutterEngine.dartExecutor.binaryMessenger,
            ownerId = "foreground-${System.identityHashCode(flutterEngine)}",
            isForeground = true,
        )
        appInfoChannelHandler?.detach()
        appInfoChannelHandler = AppInfoChannelHandler.attach(
            context = applicationContext,
            messenger = flutterEngine.dartExecutor.binaryMessenger,
        )
        seasonalIconChannelHandler?.detach()
        seasonalIconChannelHandler = SeasonalIconChannelHandler.attach(
            context = applicationContext,
            messenger = flutterEngine.dartExecutor.binaryMessenger,
        )
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        backupChannelHandler?.detach()
        backupChannelHandler = null
        appInfoChannelHandler?.detach()
        appInfoChannelHandler = null
        seasonalIconChannelHandler?.detach()
        seasonalIconChannelHandler = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
