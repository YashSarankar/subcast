package com.example.subcast

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val METHOD_CHANNEL = "subcast/cast"
    private val EVENT_CHANNEL = "subcast/cast_events"
    private lateinit var castManager: CastManager

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        castManager = CastManager(this)
        
        // 1. Setup Event Channel for State Updates
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    castManager.setEventSink(events)
                }
                override fun onCancel(arguments: Any?) {
                    castManager.setEventSink(null)
                }
            }
        )

        // 2. Setup Method Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startDiscovery" -> {
                    castManager.initializeCast()
                    val devices = castManager.startDiscovery()
                    result.success(devices)
                }
                "stopDiscovery" -> {
                    castManager.stopDiscovery()
                    result.success(null)
                }
                "connectDevice" -> {
                    val deviceId = call.argument<String>("deviceId")
                    if (deviceId != null) {
                        castManager.connectDevice(deviceId)
                        result.success(null)
                    } else {
                        result.error("INVALID_ARGUMENT", "Device ID is null", null)
                    }
                }
                "castMedia" -> {
                    val videoUrl = call.argument<String>("videoUrl")
                    val subtitleUrl = call.argument<String>("subtitleUrl")
                    if (videoUrl != null) {
                        castManager.castMedia(videoUrl, subtitleUrl)
                        result.success(null)
                    } else {
                        result.error("INVALID_ARGUMENT", "Video URL is null", null)
                    }
                }
                "pause" -> {
                    castManager.pause()
                    result.success(null)
                }
                "resume" -> {
                    castManager.resume()
                    result.success(null)
                }
                "seekTo" -> {
                    val positionMs = call.argument<Long>("position") ?: call.argument<Int>("position")?.toLong()
                    if (positionMs != null) {
                        castManager.seekTo(positionMs)
                        result.success(null)
                    } else {
                        result.error("INVALID_ARGUMENT", "Position is null", null)
                    }
                }
                "stop" -> {
                    castManager.stop()
                    result.success(null)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}
