package com.example.mopro_flutter

import android.util.Log
import androidx.annotation.NonNull

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import uniffi.mopro.generateNoirKeccakProofWithVk
import uniffi.mopro.verifyNoirKeccakProofWithVk
import uniffi.mopro.getNoirVerificationKeccakKey
import uniffi.mopro.proveSha256
import uniffi.mopro.verifySha256
import java.io.File
import java.io.FileOutputStream

/** MoproFlutterPlugin */
class MoproFlutterPlugin : FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var flutterPluginBinding: FlutterPlugin.FlutterPluginBinding

    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        this.flutterPluginBinding = flutterPluginBinding
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "mopro_flutter")
        channel.setMethodCallHandler(this)
    }

    private fun copyAssetToFileSystem(assetPath: String): String {
        val assetManager = flutterPluginBinding.applicationContext.assets
        val inputStream = assetManager.open(assetPath)
        val fileName = assetPath.split("/").last()
        val file = File(flutterPluginBinding.applicationContext.filesDir, fileName)
        val outputStream = FileOutputStream(file)
        inputStream.copyTo(outputStream)
        inputStream.close()
        outputStream.close()
        return file.absolutePath
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        when (call.method) {
            "generateNoirKeccakProofWithVk" -> {
                val circuitPath = call.argument<String>("circuitPath") ?: run {
                    result.error("ARGUMENT_ERROR", "Missing circuitPath", null)
                    return
                }
                val srsPath = call.argument<String>("srsPath")
                val vk = call.argument<ByteArray>("vk") ?: run {
                    result.error("ARGUMENT_ERROR", "Missing vk", null)
                    return
                }
                val inputs = call.argument<List<String>>("inputs") ?: run {
                    result.error("ARGUMENT_ERROR", "Missing inputs", null)
                    return
                }
                val disableZk = call.argument<Boolean>("disableZk") ?: false
                val lowMemoryMode = call.argument<Boolean>("lowMemoryMode") ?: false

                val res = generateNoirKeccakProofWithVk(circuitPath, srsPath, vk, inputs, disableZk, lowMemoryMode)
                result.success(res)
            }
            "verifyNoirKeccakProofWithVk" -> {
                val circuitPath = call.argument<String>("circuitPath") ?: run {
                    result.error("ARGUMENT_ERROR", "Missing circuitPath", null)
                    return
                }
                val vk = call.argument<ByteArray>("vk") ?: run {
                    result.error("ARGUMENT_ERROR", "Missing vk", null)
                    return
                }
                val proof = call.argument<ByteArray>("proof") ?: run {
                    result.error("ARGUMENT_ERROR", "Missing proof", null)
                    return
                }
                val disableZk = call.argument<Boolean>("disableZk") ?: false
                val lowMemoryMode = call.argument<Boolean>("lowMemoryMode") ?: false

                val res = verifyNoirKeccakProofWithVk(circuitPath, vk, proof, disableZk, lowMemoryMode)
                result.success(res)
            }
            "getNoirVerificationKeccakKey" -> {
                val circuitPath = call.argument<String>("circuitPath") ?: run {
                    result.error("ARGUMENT_ERROR", "Missing circuitPath", null)
                    return
                }
                val srsPath = call.argument<String>("srsPath")
                val disableZk = call.argument<Boolean>("disableZk") ?: false
                val lowMemoryMode = call.argument<Boolean>("lowMemoryMode") ?: false

                val res = getNoirVerificationKeccakKey(circuitPath, srsPath, disableZk, lowMemoryMode)
                result.success(res)
            }
            "prove_sha256" -> {
                Log.d("MoproPlugin", "prove_sha256 method called")
                try {
                    // Copy assets directly to expected file names in the files directory
                    val filesDir = flutterPluginBinding.applicationContext.filesDir
                    val assetManager = flutterPluginBinding.applicationContext.assets
                    
                    // Copy circuit file
                    val circuitFile = File(filesDir, "sha256.json")
                    val circuitInputStream = assetManager.open("flutter_assets/assets/sha256.json")
                    circuitFile.outputStream().use { output ->
                        circuitInputStream.copyTo(output)
                    }
                    circuitInputStream.close()
                    
                    // Copy SRS file
                    val srsFile = File(filesDir, "sha256.srs")
                    val srsInputStream = assetManager.open("flutter_assets/assets/sha256.srs")
                    srsFile.outputStream().use { output ->
                        srsInputStream.copyTo(output)
                    }
                    srsInputStream.close()
                    
                    // Copy VK file
                    val vkFile = File(filesDir, "sha256.vk")
                    val vkInputStream = assetManager.open("flutter_assets/assets/sha256.vk")
                    vkFile.outputStream().use { output ->
                        vkInputStream.copyTo(output)
                    }
                    vkInputStream.close()
                    
                    Log.d("MoproPlugin", "Files copied to: circuit=${circuitFile.absolutePath}, srs=${srsFile.absolutePath}, vk=${vkFile.absolutePath}")
                    
                    val circuitPath = File(filesDir, "sha256.json").absolutePath
                    val srsPath = File(filesDir, "sha256.srs").absolutePath
                    val vkPath = File(filesDir, "sha256.vk").absolutePath
                    
                    // Set both environment variables and Java system properties for Rust to access
                    System.setProperty("java.circuit.path", circuitPath)
                    System.setProperty("java.srs.path", srsPath)
                    System.setProperty("java.vk.path", vkPath)
                    
                    // Also try setting environment variables using ProcessBuilder approach
                    try {
                        val pb = ProcessBuilder()
                        val env = pb.environment()
                        env["MOPRO_CIRCUIT_PATH"] = circuitPath
                        env["MOPRO_SRS_PATH"] = srsPath
                    } catch (e: Exception) {
                        Log.w("MoproPlugin", "Could not set environment variables: ${e.message}")
                    }
                    
                    Log.d("MoproPlugin", "Set paths: circuit=$circuitPath, srs=$srsPath, vk=$vkPath")
                    
                    
                    val msg = call.argument<ByteArray>("msg") ?: byteArrayOf()
                    val expected = call.argument<ByteArray>("expected") ?: byteArrayOf()
                    
                    val proof = proveSha256(msg, expected)
                    Log.d("MoproPlugin", "Proof generated successfully, size: ${proof.size}")
                    result.success(proof)
                } catch (e: Exception) {
                    Log.e("MoproPlugin", "Proof generation failed", e)
                    result.error("PROOF_ERROR", e.message, null)
                }
            }
            "verify_sha256" -> {
                val args = call.arguments as? Map<String, Any>
                if (args == null) {
                    result.error("ARGUMENT_ERROR", "Missing arguments", null)
                    return
                }
                val msg = args["msg"] as? ByteArray
                if (msg == null) {
                    result.error("ARGUMENT_ERROR", "Missing 'msg'", null)
                    return
                }
                val proof = args["proof"] as? ByteArray
                if (proof == null) {
                    result.error("ARGUMENT_ERROR", "Missing 'proof'", null)
                    return
                }
                
                try {
                    // Copy circuit file for verification
                    val filesDir = flutterPluginBinding.applicationContext.filesDir
                    val assetManager = flutterPluginBinding.applicationContext.assets
                    
                    val circuitFile = File(filesDir, "sha256.json")
                    if (!circuitFile.exists()) {
                        val circuitInputStream = assetManager.open("flutter_assets/assets/sha256.json")
                        circuitFile.outputStream().use { output ->
                            circuitInputStream.copyTo(output)
                        }
                        circuitInputStream.close()
                    }
                    
                    // Set Java system property for Rust to find the circuit file
                    System.setProperty("java.circuit.path", circuitFile.absolutePath)
                    
                    Log.d("MoproPlugin", "Set Java system property: java.circuit.path=${circuitFile.absolutePath}")
                    
                    // Call the verification function
                    val verified = verifySha256(msg, proof)
                    result.success(verified)
                } catch (e: Exception) {
                    Log.e("MoproPlugin", "Verification failed", e)
                    result.error("VERIFY_ERROR", e.message, null)
                }
            }
            else -> result.notImplemented()
        }
    }


    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
