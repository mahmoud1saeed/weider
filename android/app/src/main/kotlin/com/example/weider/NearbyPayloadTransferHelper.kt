package com.example.weider

import android.content.Context
import android.os.ParcelFileDescriptor
import com.google.android.gms.nearby.connection.ConnectionsClient
import com.google.android.gms.nearby.connection.Payload
import com.google.android.gms.nearby.connection.PayloadCallback
import com.google.android.gms.nearby.connection.PayloadTransferUpdate
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors

internal class NearbyPayloadTransferHelper(
    private val context: Context,
    private val connectionsClient: ConnectionsClient,
    private val emitEvent: (Map<String, Any?>) -> Unit,
    private val emitError: (String, String?, String?) -> Unit,
) {
    companion object {
        private const val MAX_BYTES_LENGTH = 4096
    }

    private val ioExecutor = Executors.newSingleThreadExecutor()
    private val incomingFilePayloads = ConcurrentHashMap<Long, Payload>()

    val payloadCallback: PayloadCallback = object : PayloadCallback() {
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
                Payload.Type.FILE -> incomingFilePayloads[payload.id] = payload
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
                        emitError("File transfer $statusName", endpointId, update.payloadId.toString())
                    }
                }
            }
        }
    }

    fun sendBytes(endpointId: String?, bytes: ByteArray?, result: MethodChannel.Result) {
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
            .addOnFailureListener { e -> result.error("SEND_BYTES_FAILED", e.message, null) }
    }

    fun sendFile(endpointId: String?, filePath: String?, result: MethodChannel.Result) {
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
                .addOnFailureListener { e -> result.error("SEND_FILE_FAILED", e.message, null) }
        } catch (e: Exception) {
            result.error("SEND_FILE_FAILED", e.message, null)
        }
    }

    fun closePendingPayloads() {
        for (payload in incomingFilePayloads.values) {
            try {
                payload.close()
            } catch (_: Exception) {
            }
        }
        incomingFilePayloads.clear()
    }

    fun shutdown() {
        closePendingPayloads()
        ioExecutor.shutdown()
    }

    private fun copyReceivedFileAsync(endpointId: String, payload: Payload) {
        ioExecutor.execute {
            try {
                val pfd = payload.asFile()?.asParcelFileDescriptor()
                if (pfd == null) {
                    emitError(
                        "Received file payload missing descriptor",
                        endpointId,
                        payload.id.toString(),
                    )
                    return@execute
                }
                val destDir = File(context.cacheDir, "nearby_sync").apply {
                    if (!exists()) mkdirs()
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
                emitError("Failed to save received file: ${e.message}", endpointId, payload.id.toString())
            } finally {
                try {
                    payload.close()
                } catch (_: Exception) {
                }
            }
        }
    }
}
