package jp.fusion.upper.medlifehack

import android.graphics.Bitmap
import android.graphics.Rect
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import zxingcpp.BarcodeReader

class MainActivity : FlutterActivity() {
    private val executor = Executors.newSingleThreadExecutor()
    private val reader by lazy {
        BarcodeReader(
            BarcodeReader.Options(
                formats = setOf(BarcodeReader.Format.QR_CODE),
                tryHarder = true,
                tryRotate = true,
                tryDownscale = true,
            ),
        )
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val main = Handler(Looper.getMainLooper())
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "medlifehack/qr")
            .setMethodCallHandler { call, result ->
                if (call.method != "read") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val pixels = call.argument<ByteArray>("pixels")!!
                val width = call.argument<Int>("width")!!
                val height = call.argument<Int>("height")!!
                executor.execute {
                    val found = runCatching { readQr(pixels, width, height) }
                    main.post {
                        found.fold(
                            { result.success(it) },
                            { result.error("qr", it.toString(), null) },
                        )
                    }
                }
            }
    }

    override fun onDestroy() {
        executor.shutdown()
        super.onDestroy()
    }

    /** 明るさだけの画像から QR コードを1個読む。無ければ null。 */
    private fun readQr(pixels: ByteArray, width: Int, height: Int): Map<String, Any?>? {
        val argb = IntArray(width * height) {
            val y = pixels[it].toInt() and 0xFF
            (0xFF shl 24) or (y shl 16) or (y shl 8) or y
        }
        val bitmap = Bitmap.createBitmap(argb, width, height, Bitmap.Config.ARGB_8888)
        val found = try {
            reader.read(bitmap, Rect(), 0)
        } finally {
            bitmap.recycle()
        }
        val qr = found.firstOrNull { it.error == null && it.bytes != null } ?: return null
        return mapOf(
            "bytes" to qr.bytes,
            "index" to qr.sequenceIndex,
            "total" to qr.sequenceSize,
            "id" to qr.sequenceId,
        )
    }
}
