package com.compas.bouncer

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "upi_chooser"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "launchUpiChooser" -> {
                    val upiUrl = call.argument<String>("upiUrl")
                    val title = call.argument<String>("title") ?: "Select UPI App"
                    
                    if (upiUrl != null) {
                        val success = launchUpiChooser(upiUrl, title)
                        result.success(success)
                    } else {
                        result.error("INVALID_ARGUMENT", "UPI URL is required", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun launchUpiChooser(upiUrl: String, title: String): Boolean {
        return try {
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(upiUrl))
            
            // Create chooser to force app selection dialog
            val chooser = Intent.createChooser(intent, title)
            chooser.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            
            startActivity(chooser)
            true
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }
}
