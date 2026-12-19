package com.example.weider

import android.app.Activity
import android.os.Build
import android.os.Handler
import android.os.Looper
import com.google.android.gms.nearby.Nearby
import com.google.android.gms.nearby.connection.AdvertisingOptions
import com.google.android.gms.nearby.connection.ConnectionInfo
import com.google.android.gms.nearby.connection.ConnectionLifecycleCallback
import com.google.android.gms.nearby.connection.ConnectionResolution
import com.google.android.gms.nearby.connection.ConnectionsClient
import com.google.android.gms.nearby.connection.DiscoveredEndpointInfo
import com.google.android.gms.nearby.connection.DiscoveryOptions
import com.google.android.gms.nearby.connection.EndpointDiscoveryCallback
import com.google.android.gms.nearby.connection.Strategy
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class NearbySyncHandler(
    activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        const val METHOD_CHANNEL = "com.weider/nearby_sync"
        const val EVENT_CHANNEL = "com.weider/nearby_sync_events"
        private const val SERVICE_ID = "com.weider.nearby_sync"
    }

    private val methodChannel = MethodChannel(messenger, METHOD_CHANNEL)
    private val eventChannel = EventChannel(messenger, EVENT_CHANNEL)
    private val connectionsClient: ConnectionsClient = Nearby.getConnectionsClient(activity)
    private val mainHandler = Handler(Looper.getMainLooper())
    private val permissionHelper = NearbyPermissionHelper(activity)
    private val payloadHelper = NearbyPayloadTransferHelper(
        context = activity,
        connectionsClient = connectionsClient,
        emitEvent = ::emitEvent,
        emitError = ::emitError,
    )

    @Volatile
    private var eventSink: EventChannel.EventSink? = null

    init {
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "requestPermissions" -> permissionHelper.requestPermissions(result)
            "startAdvertising" -> startAdvertising(call.argument("deviceName") ?: Build.MODEL, result)
            "startDiscovery" -> startDiscovery(result)
            "stopAll" -> {
                stopAll()
                result.success(null)
            }
            "connectToEndpoint" -> withEndpointId(call, result) { id ->
                connectToEndpoint(id, call.argument("deviceName") ?: Build.MODEL, result)
            }
            "acceptConnection" -> withEndpointId(call, result) { id ->
                connectionsClient.acceptConnection(id, payloadHelper.payloadCallback)
                    .addOnSuccessListener { result.success(null) }
                    .addOnFailureListener { e -> result.error("ACCEPT_FAILED", e.message, null) }
            }
            "rejectConnection" -> withEndpointId(call, result) { id ->
                connectionsClient.rejectConnection(id)
                    .addOnSuccessListener { result.success(null) }
                    .addOnFailureListener { e -> result.error("REJECT_FAILED", e.message, null) }
            }
            "sendBytes" -> payloadHelper.sendBytes(
                call.argument("endpointId"),
                call.argument("bytes"),
                result,
            )
            "sendFile" -> payloadHelper.sendFile(
                call.argument("endpointId"),
                call.argument("filePath"),
                result,
            )
            else -> result.notImplemented()
        }
    }

    fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean = permissionHelper.onRequestPermissionsResult(requestCode, permissions, grantResults)

    fun stopAll() {
        connectionsClient.stopAdvertising()
        connectionsClient.stopDiscovery()
        connectionsClient.stopAllEndpoints()
        payloadHelper.closePendingPayloads()
    }

    fun dispose() {
        stopAll()
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        eventSink = null
        payloadHelper.shutdown()
    }

    private fun withEndpointId(call: MethodCall, result: MethodChannel.Result, block: (String) -> Unit) {
        val endpointId = call.argument<String>("endpointId")
        if (endpointId.isNullOrEmpty()) {
            result.error("INVALID_ARGS", "endpointId is required", null)
            return
        }
        block(endpointId)
    }

    private fun startAdvertising(deviceName: String, result: MethodChannel.Result) {
        val options = AdvertisingOptions.Builder().setStrategy(Strategy.P2P_POINT_TO_POINT).build()
        connectionsClient.stopDiscovery()
        connectionsClient.stopAdvertising()
        connectionsClient.startAdvertising(deviceName, SERVICE_ID, connectionLifecycleCallback, options)
            .addOnSuccessListener { result.success(null) }
            .addOnFailureListener { e ->
                emitError("Failed to start advertising: ${e.message}")
                result.error("ADVERTISE_FAILED", e.message, null)
            }
    }

    private fun startDiscovery(result: MethodChannel.Result) {
        val options = DiscoveryOptions.Builder().setStrategy(Strategy.P2P_POINT_TO_POINT).build()
        connectionsClient.stopAdvertising()
        connectionsClient.stopDiscovery()
        connectionsClient.startDiscovery(SERVICE_ID, endpointDiscoveryCallback, options)
            .addOnSuccessListener { result.success(null) }
            .addOnFailureListener { e ->
                emitError("Failed to start discovery: ${e.message}")
                result.error("DISCOVERY_FAILED", e.message, null)
            }
    }

    private fun connectToEndpoint(endpointId: String, deviceName: String, result: MethodChannel.Result) {
        connectionsClient.requestConnection(deviceName, endpointId, connectionLifecycleCallback)
            .addOnSuccessListener { result.success(null) }
            .addOnFailureListener { e ->
                emitError("Failed to connect: ${e.message}", endpointId = endpointId)
                result.error("CONNECT_FAILED", e.message, null)
            }
    }

    private val endpointDiscoveryCallback = object : EndpointDiscoveryCallback() {
        override fun onEndpointFound(endpointId: String, info: DiscoveredEndpointInfo) = emitEvent(
            mapOf("type" to "endpointFound", "endpointId" to endpointId, "endpointName" to info.endpointName, "serviceId" to info.serviceId),
        )
        override fun onEndpointLost(endpointId: String) = emitEvent(
            mapOf("type" to "endpointLost", "endpointId" to endpointId),
        )
    }

    private val connectionLifecycleCallback = object : ConnectionLifecycleCallback() {
        override fun onConnectionInitiated(endpointId: String, info: ConnectionInfo) = emitEvent(
            mapOf("type" to "connectionInitiated", "endpointId" to endpointId, "endpointName" to info.endpointName, "authenticationDigits" to info.authenticationDigits, "isIncomingConnection" to info.isIncomingConnection),
        )
        override fun onConnectionResult(endpointId: String, result: ConnectionResolution) = emitEvent(
            mapOf("type" to "connectionResult", "endpointId" to endpointId, "isSuccess" to result.status.isSuccess, "statusCode" to result.status.statusCode, "statusMessage" to result.status.statusMessage),
        )
        override fun onDisconnected(endpointId: String) = emitEvent(
            mapOf("type" to "disconnected", "endpointId" to endpointId),
        )
    }

    private fun emitError(message: String, endpointId: String? = null, payloadId: String? = null) {
        val event = mutableMapOf<String, Any>("type" to "error", "message" to message)
        if (endpointId != null) event["endpointId"] = endpointId
        if (payloadId != null) event["payloadId"] = payloadId
        emitEvent(event)
    }

    private fun emitEvent(data: Map<String, Any?>) {
        mainHandler.post { eventSink?.success(data) }
    }
}
