package com.example.subcast

import android.content.Context
import android.net.Uri
import android.util.Log
import com.google.android.gms.cast.MediaInfo
import com.google.android.gms.cast.MediaLoadRequestData
import com.google.android.gms.cast.MediaMetadata
import com.google.android.gms.cast.MediaTrack
import com.google.android.gms.cast.framework.CastContext
import com.google.android.gms.cast.framework.CastSession
import com.google.android.gms.cast.framework.SessionManager
import com.google.android.gms.cast.framework.SessionManagerListener
import com.google.android.gms.cast.framework.media.RemoteMediaClient
import com.google.android.gms.common.images.WebImage
import io.flutter.plugin.common.EventChannel

class CastManager(private val context: Context) {
    private val TAG = "SubCast_Native"
    private var castContext: CastContext? = null
    private var sessionManager: SessionManager? = null
    private var currentSession: CastSession? = null
    private var eventSink: EventChannel.EventSink? = null

    private val mediaClientCallback = object : RemoteMediaClient.Callback() {
        override fun onStatusUpdated() {
            val status = currentSession?.remoteMediaClient?.mediaStatus
            // Check for player errors (e.g., source not found)
            if (status?.playerState == com.google.android.gms.cast.MediaStatus.PLAYER_STATE_IDLE &&
                status.idleReason == com.google.android.gms.cast.MediaStatus.IDLE_REASON_ERROR) {
                notifyState("ERROR", errorMessage = "The media could not be loaded. Please check the file format or connection.")
            }
        }
    }

    fun setEventSink(sink: EventChannel.EventSink?) {
        eventSink = sink
        currentSession?.let { notifyState("CONNECTED", it.castDevice?.friendlyName) }
    }

    private fun notifyState(state: String, deviceName: String? = null, errorMessage: String? = null) {
        val data = mapOf(
            "status" to state,
            "deviceName" to deviceName,
            "error" to errorMessage
        )
        eventSink?.success(data)
    }

    private val sessionManagerListener = object : SessionManagerListener<CastSession> {
        override fun onSessionStarting(session: CastSession) { notifyState("CONNECTING") }
        override fun onSessionStarted(session: CastSession, sessionId: String) {
            currentSession = session
            currentSession?.remoteMediaClient?.registerCallback(mediaClientCallback)
            notifyState("CONNECTED", session.castDevice?.friendlyName)
        }
        override fun onSessionStartFailed(session: CastSession, error: Int) { 
            notifyState("ERROR", errorMessage = "Could not connect to the TV. Please check your WiFi.") 
        }
        override fun onSessionEnding(session: CastSession) { 
            currentSession?.remoteMediaClient?.unregisterCallback(mediaClientCallback)
            notifyState("DISCONNECTED") 
        }
        override fun onSessionEnded(session: CastSession, error: Int) {
            currentSession = null
            notifyState("DISCONNECTED")
        }
        override fun onSessionResuming(session: CastSession, sessionId: String) { notifyState("CONNECTING") }
        override fun onSessionResumed(session: CastSession, wasSuspended: Boolean) {
            currentSession = session
            currentSession?.remoteMediaClient?.registerCallback(mediaClientCallback)
            notifyState("CONNECTED", session.castDevice?.friendlyName)
        }
        override fun onSessionResumeFailed(session: CastSession, error: Int) { 
            notifyState("ERROR", errorMessage = "Failed to resume the session.") 
        }
        override fun onSessionSuspended(session: CastSession, reason: Int) { notifyState("DISCONNECTED") }
    }

    fun initializeCast() {
        try {
            castContext = CastContext.getSharedInstance(context)
            sessionManager = castContext?.sessionManager
            sessionManager?.addSessionManagerListener(sessionManagerListener, CastSession::class.java)
            currentSession = sessionManager?.currentCastSession
            currentSession?.remoteMediaClient?.registerCallback(mediaClientCallback)
            Log.d(TAG, "Cast SDK Initialized")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to initialize Cast SDK: ${e.message}")
            notifyState("ERROR", errorMessage = "Chromecast is not supported on this device.")
        }
    }

    fun startDiscovery(): List<Map<String, Any>> {
        val devices = mutableListOf<Map<String, Any>>()
        currentSession?.castDevice?.let { device ->
            devices.add(mapOf<String, Any>(
                "id" to device.deviceId,
                "name" to device.friendlyName,
                "type" to "chromecast",
                "isConnected" to true
            ))
        }
        return devices
    }

    fun stopDiscovery() { Log.d(TAG, "Stopping Discovery...") }

    fun connectDevice(deviceId: String) { Log.d(TAG, "Connecting to device: $deviceId") }

    fun castMedia(videoUrl: String, subtitleUrl: String?) {
        val remoteMediaClient = currentSession?.remoteMediaClient 
        if (remoteMediaClient == null) {
            notifyState("ERROR", errorMessage = "No active TV session. Please reconnect.")
            return
        }

        try {
            val movieMetadata = MediaMetadata(MediaMetadata.MEDIA_TYPE_MOVIE)
            movieMetadata.putString(MediaMetadata.KEY_TITLE, "SubCast Playback")

            val mediaInfoBuilder = MediaInfo.Builder(videoUrl)
                .setStreamType(MediaInfo.STREAM_TYPE_BUFFERED)
                .setContentType("video/mp4")
                .setMetadata(movieMetadata)

            if (subtitleUrl != null) {
                val subtitleTrack = MediaTrack.Builder(1, MediaTrack.TYPE_TEXT)
                    .setName("English Subtitles")
                    .setSubtype(MediaTrack.SUBTYPE_SUBTITLES)
                    .setContentId(subtitleUrl)
                    .setContentType("text/vtt")
                    .setLanguage("en-US")
                    .build()
                mediaInfoBuilder.setMediaTracks(listOf(subtitleTrack))
            }

            remoteMediaClient.load(MediaLoadRequestData.Builder()
                .setMediaInfo(mediaInfoBuilder.build())
                .setAutoplay(true)
                .setActiveTrackIds(if (subtitleUrl != null) longArrayOf(1) else null)
                .build())
        } catch (e: Exception) {
            notifyState("ERROR", errorMessage = "The video format might not be supported by your TV.")
        }
    }

    fun pause() { currentSession?.remoteMediaClient?.pause() }
    fun resume() { currentSession?.remoteMediaClient?.play() }
    fun seekTo(positionMs: Long) { currentSession?.remoteMediaClient?.seek(positionMs) }
    fun stop() { currentSession?.remoteMediaClient?.stop() }
}
