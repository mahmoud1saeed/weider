package com.example.weider

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.google.android.gms.nearby.Nearby
import com.google.android.gms.nearby.connection.AdvertisingOptions
import com.google.android.gms.nearby.connection.ConnectionInfo
import com.google.android.gms.nearby.connection.ConnectionLifecycleCallback
import com.google.android.gms.nearby.connection.ConnectionResolution
import com.google.android.gms.nearby.connection.ConnectionsClient
import com.google.android.gms.nearby.connection.DiscoveredEndpointInfo
import com.google.android.gms.nearby.connection.DiscoveryOptions
import com.google.android.gms.nearby.connection.EndpointDiscoveryCallback
import com.google.android.gms.nearby.connection.Payload
import com.google.android.gms.nearby.connection.PayloadCallback
import com.google.android.gms.nearby.connection.PayloadTransferUpdate
import com.google.android.gms.nearby.connection.Strategy
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors

class NearbySyncHandler(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        const val METHOD_CHANNEL = "com.weider/nearby_sync"
        const val EVENT_CHANNEL = "com.weider/nearby_sync_events"
        private const val SERVICE_ID = "com.weider.nearby_sync"
        private const val MAX_BYTES_LENGTH = 4096
        private const val REQUEST_CODE_NEARBY_PERMISSIONS = 9402
    }

    private val methodChannel = MethodChannel(messenger, METHOD_CHANNEL)
    private val eventChannel = EventChannel(messenger, EVENT_CHANNEL)
    private val connectionsClient: ConnectionsClient = Nearby.getConnectionsClient(activity)
    private val mainHandler = Handler(Looper.getMainLooper())
    private val ioExecutor = Executors.newSingleThreadExecutor()
    private val incomingFilePayloads = ConcurrentHashMap<Long, Payload>()

    @Volatile
    private var eventSink: EventChannel.EventSink? = null
    private var pendingPermissionResult: MethodChannel.Result? = null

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
            "requestPermissions" -> handleRequestPermissions(result)
            "startAdvertising" -> {
                val deviceName = call.argument<String>("deviceName") ?: Build.MODEL
                startAdvertising(deviceName, result)
            }
            "startDiscovery" -> startDiscovery(result)
            "stopAll" -> {
                stopAll()
                result.success(null)
            }
            "connectToEndpoint" -> {
                val endpointId = call.argument<String>("endpointId")
                val deviceName = call.argument<String>("deviceName") ?: Build.MODEL
                if (endpointId.isNullOrEmpty()) {
                    result.error("INVALID_ARGS", "endpointId is required", null)
                    return
                }
                connectToEndpoint(endpointId, deviceName, result)
            }
            "acceptConnection" -> {
                val endpointId = call.argument<String>("endpointId")
                if (endpointId.isNullOrEmpty()) {
                    result.error("INVALID_ARGS", "endpointId is required", null)
                    return
                }
                connectionsClient.acceptConnection(endpointId, payloadCallback)
                    .addOnSuccessListener { result.success(null) }
                    .addOnFailureListener { e ->
                        result.error("ACCEPT_FAILED", e.message, null)
                    }
            }
            "rejectConnection" -> {
                val endpointId = call.argument<String>("endpointId")
                if (endpointId.isNullOrEmpty()) {
                    result.error("INVALID_ARGS", "endpointId is required", null)
                    return
                }
                connectionsClient.rejectConnection(endpointId)
                    .addOnSuccessListener { result.success(null) }
                    .addOnFailureListener { e ->
                        result.error("REJECT_FAILED", e.message, null)
                    }
            }
            "sendBytes" -> {
                val endpointId = call.argument<String>("endpointId")
                val bytes = call.argument<ByteArray>("bytes")
                if (endpointId.isNullOrEmpty() || bytes == null) {
                    result.error("INVALID_ARGS", "endpointId and bytes are required", null)
                    return
                }
                if (bytes.size > MAX_BYTES_LENGTH) {
                    result.error(
                        "BYTES_TOO_LARGE",
                        "BYTES payload exceeds $MAX_BYTES_LENGTH bytes; use sendFile instead.",
                        null,
                    )
                    return
                }
                val payload = Payload.fromBytes(bytes)
                connectionsClient.sendPayload(endpointId, payload)
                    .addOnSuccessListener { result.success(payload.id.toString()) }
                    .addOnFailureListener { e ->
                        result.error("SEND_BYTES_FAILED", e.message, null)
                    }
            }
            "sendFile" -> {
                val endpointId = call.argument<String>("endpointId")
                val filePath = call.argument<String>("filePath")
                if (endpointId.isNullOrEmpty() || filePath.isNullOrEmpty()) {
                    result.error("INVALID_ARGS", "endpointId and filePath are required", null)
                    return
                }
                val file = File(filePath)
                if (!file.exists()) {
                    result.error("FILE_NOT_FOUND", "File does not exist: $filePath", null)
                    return
                }
                try {
                    val payload = Payload.fromFile(file)
                    connectionsClient.sendPayload(endpointId, payload)
                        .addOnSuccessListener { result.success(payload.id.toString()) }
                        .addOnFailureListener { e ->
                            result.error("SEND_FILE_FAILED", e.message, null)
                        }
                } catch (e: Exception) {
                    result.error("SEND_FILE_FAILED", e.message, null)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun requiredPermissions(): List<String> {
        return when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> listOf(
                Manifest.permission.BLUETOOTH_ADVERTISE,
                Manifest.permission.BLUETOOTH_CONNECT,
                Manifest.permission.BLUETOOTH_SCAN,
                Manifest.permission.NEARBY_WIFI_DEVICES,
            )
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S -> listOf(
                Manifest.permission.BLUETOOTH_ADVERTISE,
                Manifest.permission.BLUETOOTH_CONNECT,
                Manifest.permission.BLUETOOTH_SCAN,
                Manifest.permission.ACCESS_FINE_LOCATION,
                Manifest.permission.ACCESS_COARSE_LOCATION,
            )
            else -> listOf(
                Manifest.permission.ACCESS_FINE_LOCATION,
                Manifest.permission.ACCESS_COARSE_LOCATION,
            )
        }
    }

    private fun handleRequestPermissions(result: MethodChannel.Result) {
        val missing = requiredPermissions().filter {
            ContextCompat.checkSelfPermission(activity, it) != PackageManager.PERMISSION_GRANTED
        }
        if (missing.isEmpty()) {
            result.success(true)
            return
        }
        if (pendingPermissionResult != null) {
            result.error("PERMISSION_IN_PROGRESS", "Permission request already in progress", null)
            return
        }
        pendingPermissionResult = result
        ActivityCompat.requestPermissions(
            activity,
            missing.toTypedArray(),
            REQUEST_CODE_NEARBY_PERMISSIONS,
        )
    }

    fun onRequestPermissionsResult(
        requestCode: Int,
        @Suppress("UNUSED_PARAMETER") permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != REQUEST_CODE_NEARBY_PERMISSIONS) return false
        val pending = pendingPermissionResult ?: return true
        pendingPermissionResult = null
        val granted = grantResults.isNotEmpty() &&
            grantResults.all { it == PackageManager.PERMISSION_GRANTED }
        pending.success(granted)
        return true
    }

    private fun startAdvertising(deviceName: String, result: MethodChannel.Result) {
        val options = AdvertisingOptions.Builder()
            .setStrategy(Strategy.P2P_POINT_TO_POINT)
            .build()
        connectionsClient.stopDiscovery()
        connectionsClient.stopAdvertising()
        connectionsClient.startAdvertising(
            deviceName,
            SERVICE_ID,
            connectionLifecycleCallback,
            options,
        ).addOnSuccessListener {
            result.success(null)
        }.addOnFailureListener { e ->
            emitError("Failed to start advertising: ${e.message}")
            result.error("ADVERTISE_FAILED", e.message, null)
        }
    }

    private fun startDiscovery(result: MethodChannel.Result) {
        val options = DiscoveryOptions.Builder()
            .setStrategy(Strategy.P2P_POINT_TO_POINT)
            .build()
        connectionsClient.stopAdvertising()
        connectionsClient.stopDiscovery()
        connectionsClient.startDiscovery(
            SERVICE_ID,
            endpointDiscoveryCallback,
            options,
        ).addOnSuccessListener {
            result.success(null)
        }.addOnFailureListener { e ->
            emitError("Failed to start discovery: ${e.message}")
            result.error("DISCOVERY_FAILED", e.message, null)
        }
    }

    private fun connectToEndpoint(
        endpointId: String,
        deviceName: String,
        result: MethodChannel.Result,
    ) {
        connectionsClient.requestConnection(
            deviceName,
            endpointId,
            connectionLifecycleCallback,
        ).addOnSuccessListener {
            result.success(null)
        }.addOnFailureListener { e ->
            emitError("Failed to connect: ${e.message}", endpointId = endpointId)
            result.error("CONNECT_FAILED", e.message, null)
        }
    }

    fun stopAll() {
        connectionsClient.stopAdvertising()
        connectionsClient.stopDiscovery()
        connectionsClient.stopAllEndpoints()
        for (payload in incomingFilePayloads.values) {
            try {
                payload.close()
            } catch (_: Exception) {
            }
        }
        incomingFilePayloads.clear()
    }

    fun dispose() {
        stopAll()
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        eventSink = null
        ioExecutor.shutdown()
    }

    private val endpointDiscoveryCallback = object : EndpointDiscoveryCallback() {
        override fun onEndpointFound(endpointId: String, info: DiscoveredEndpointInfo) {
            emitEvent(
                mapOf(
                    "type" to "endpointFound",
                    "endpointId" to endpointId,
                    "endpointName" to info.endpointName,
                    "serviceId" to info.serviceId,
                ),
            )
        }

        override fun onEndpointLost(endpointId: String) {
            emitEvent(
                mapOf(
                    "type" to "endpointLost",
                    "endpointId" to endpointId,
                ),
            )
        }
    }

    private val connectionLifecycleCallback = object : ConnectionLifecycleCallback() {
        override fun onConnectionInitiated(endpointId: String, info: ConnectionInfo) {
            emitEvent(
                mapOf(
                    "type" to "connectionInitiated",
                    "endpointId" to endpointId,
                    "endpointName" to info.endpointName,
                    "authenticationDigits" to info.authenticationDigits,
                    "isIncomingConnection" to info.isIncomingConnection,
                ),
            )
        }

        override fun onConnectionResult(endpointId: String, result: ConnectionResolution) {
            emitEvent(
                mapOf(
                    "type" to "connectionResult",
                    "endpointId" to endpointId,
                    "isSuccess" to result.status.isSuccess,
                    "statusCode" to result.status.statusCode,
                    "statusMessage" to result.status.statusMessage,
                ),
            )
        }

        override fun onDisconnected(endpointId: String) {
            emitEvent(
                mapOf(
                    "type" to "disconnected",
                    "endpointId" to endpointId,
                ),
            )
        }
    }

    private val payloadCallback = object : PayloadCallback() {
        override fun onPayloadReceived(endpointId: String, payload: Payload) {
            when (payload.type) {
                Payload.Type.BYTES -> {
                    val bytes = payload.asBytes() ?: return
                    emitEvent(
                        mapOf(
                            "type" to "bytesReceived",
                            "endpointId" to endpointId,
                            "payloadId" to payload.id.toString(),
                            "bytes" to bytes,
                        ),
                    )
                }
                Payload.Type.FILE -> {
                    incomingFilePayloads[payload.id] = payload
                }
            }
        }

        override fun onPayloadTransferUpdate(
            endpointId: String,
            update: PayloadTransferUpdate,
        ) {
            val statusName = when (update.status) {
                PayloadTransferUpdate.Status.IN_PROGRESS -> "inProgress"
                PayloadTransferUpdate.Status.SUCCESS -> "success"
                PayloadTransferUpdate.Status.FAILURE -> "failure"
                PayloadTransferUpdate.Status.CANCELED -> "canceled"
                else -> "unknown"
            }

            emitEvent(
                mapOf(
                    "type" to "transferProgress",
                    "endpointId" to endpointId,
                    "payloadId" to update.payloadId.toString(),
                    "bytesTransferred" to update.bytesTransferred,
                    "totalBytes" to update.totalBytes,
                    "status" to statusName,
                ),
            )

            when (update.status) {
                PayloadTransferUpdate.Status.SUCCESS -> {
                    val payload = incomingFilePayloads.remove(update.payloadId) ?: return
                    copyReceivedFileAsync(endpointId, payload)
                }
                PayloadTransferUpdate.Status.FAILURE,
                PayloadTransferUpdate.Status.CANCELED -> {
                    val payload = incomingFilePayloads.remove(update.payloadId)
                    payload?.close()
                    if (payload != null) {
                        emitError(
                            "File transfer $statusName",
                            endpointId = endpointId,
                            payloadId = update.payloadId.toString(),
                        )
                    }
                }
            }
        }
    }

    private fun copyReceivedFileAsync(endpointId: String, payload: Payload) {
        ioExecutor.execute {
            try {
                val pfd = payload.asFile()?.asParcelFileDescriptor()
                if (pfd == null) {
                    emitError(
                        "Received file payload missing descriptor",
                        endpointId = endpointId,
                        payloadId = payload.id.toString(),
                    )
                    return@execute
                }
                val destDir = File(activity.cacheDir, "nearby_sync")
                if (!destDir.exists()) {
                    destDir.mkdirs()
                }
                val destFile = File(destDir, "payload_${payload.id}_${System.currentTimeMillis()}")
                ParcelFileDescriptor.AutoCloseInputStream(pfd).use { input ->
                    FileOutputStream(destFile).use { output ->
                        input.copyTo(output)
                        output.flush()
                    }
                }
                emitEvent(
                    mapOf(
                        "type" to "fileReceived",
                        "endpointId" to endpointId,
                        "payloadId" to payload.id.toString(),
                        "filePath" to destFile.absolutePath,
                    ),
                )
            } catch (e: Exception) {
                emitError(
                    "Failed to save received file: ${e.message}",
                    endpointId = endpointId,
                    payloadId = payload.id.toString(),
                )
            } finally {
                try {
                    payload.close()
                } catch (_: Exception) {
                }
            }
        }
    }

    private fun emitError(
        message: String,
        endpointId: String? = null,
        payloadId: String? = null,
    ) {
        val event = mutableMapOf<String, Any>(
            "type" to "error",
            "message" to message,
        )
        if (endpointId != null) event["endpointId"] = endpointId
        if (payloadId != null) event["payloadId"] = payloadId
        emitEvent(event)
    }

    private fun emitEvent(data: Map<String, Any?>) {
        mainHandler.post {
            eventSink?.success(data)
        }
    }
}
