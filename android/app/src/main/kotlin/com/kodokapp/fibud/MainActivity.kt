package com.kodokapp.fibud

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import com.kodokapp.fibud.helpers.Statistik
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import kotlin.concurrent.thread

/** Pemilih berkas Android dan browser luar, tanpa izin penyimpanan. */
class MainActivity : FlutterActivity() {
    companion object {
        private const val SALURAN = "fibud/sistem"
        private const val KODE_SIMPAN = 7001
        private const val KODE_BUKA = 7002
        private const val BATAS_BACA = 20 * 1024 * 1024
    }

    // Hanya satu pemilih berkas dalam satu waktu.
    private var tunggu: MethodChannel.Result? = null
    private var isiSimpan: ByteArray? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SALURAN).setMethodCallHandler { call, result ->
            when (call.method) {
                "simpan" -> simpan(call, result)
                "buka" -> buka(result)
                "alamat" -> result.success(bukaAlamat(call.arguments as? String))
                else -> result.notImplemented()
            }
        }
    }

    override fun onStart() {
        super.onStart()
        Statistik.catat(this)
    }

    private fun simpan(
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        val nama = call.argument<String>("nama")
        val mime = call.argument<String>("mime")
        val isi = call.argument<ByteArray>("isi")
        if (nama == null || mime == null || isi == null) {
            result.error("argumen", "Argumen tidak lengkap", null)
            return
        }
        val niat =
            Intent(Intent.ACTION_CREATE_DOCUMENT)
                .addCategory(Intent.CATEGORY_OPENABLE)
                .setType(mime)
                .putExtra(Intent.EXTRA_TITLE, nama)
        mulai(niat, KODE_SIMPAN, result, isi)
    }

    private fun buka(result: MethodChannel.Result) {
        val niat =
            Intent(Intent.ACTION_OPEN_DOCUMENT)
                .addCategory(Intent.CATEGORY_OPENABLE)
                .setType("*/*")
        mulai(niat, KODE_BUKA, result, null)
    }

    private fun mulai(
        niat: Intent,
        kode: Int,
        result: MethodChannel.Result,
        isi: ByteArray?,
    ) {
        if (tunggu != null) {
            result.error("sibuk", "Pemilih berkas sedang terbuka", null)
            return
        }
        tunggu = result
        isiSimpan = isi
        try {
            startActivityForResult(niat, kode)
        } catch (e: ActivityNotFoundException) {
            tunggu = null
            isiSimpan = null
            result.error("tanpa_pemilih", e.message, null)
        }
    }

    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?,
    ) {
        if (requestCode != KODE_SIMPAN && requestCode != KODE_BUKA) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = tunggu ?: return
        val isi = isiSimpan
        tunggu = null
        isiSimpan = null
        val uri = if (resultCode == Activity.RESULT_OK) data?.data else null

        if (requestCode == KODE_SIMPAN) {
            when {
                uri == null -> result.success(false)
                isi == null -> result.error("gagal", "Isi berkas hilang", null)
                else -> tulis(uri, isi, result)
            }
        } else if (uri == null) {
            result.success(null)
        } else {
            baca(uri, result)
        }
    }

    private fun tulis(
        uri: Uri,
        isi: ByteArray,
        result: MethodChannel.Result,
    ) {
        thread {
            try {
                val keluar = contentResolver.openOutputStream(uri, "wt") ?: error("Berkas tidak bisa dibuka")
                keluar.use { it.write(isi) }
                runOnUiThread { result.success(true) }
            } catch (e: Exception) {
                runOnUiThread { result.error("gagal", e.message, null) }
            }
        }
    }

    private fun baca(
        uri: Uri,
        result: MethodChannel.Result,
    ) {
        thread {
            try {
                val masuk = contentResolver.openInputStream(uri) ?: error("Berkas tidak bisa dibuka")
                val hasil = ByteArrayOutputStream()
                var terlaluBesar = false
                masuk.use {
                    val potongan = ByteArray(64 * 1024)
                    while (!terlaluBesar) {
                        val n = it.read(potongan)
                        if (n < 0) break
                        hasil.write(potongan, 0, n)
                        terlaluBesar = hasil.size() > BATAS_BACA
                    }
                }
                runOnUiThread {
                    if (terlaluBesar) {
                        result.error("terlalu_besar", "Berkas lebih dari 20 MB", null)
                    } else {
                        result.success(hasil.toByteArray())
                    }
                }
            } catch (e: Exception) {
                runOnUiThread { result.error("gagal", e.message, null) }
            }
        }
    }

    private fun bukaAlamat(alamat: String?): Boolean {
        if (alamat == null || !alamat.startsWith("https://")) return false
        return try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(alamat)).addCategory(Intent.CATEGORY_BROWSABLE))
            true
        } catch (_: Exception) {
            false
        }
    }
}
