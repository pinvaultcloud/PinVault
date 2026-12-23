package com.pinvaultcloud.sample

import android.os.Bundle
import android.view.View
import android.widget.Button
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import com.pinvaultcloud.pinvault.PinVault
import com.pinvaultcloud.pinvault.model.InitResult
import com.pinvaultcloud.pinvault.model.UpdateResult
import com.pinvaultcloud.pinvault.model.VaultFileResult
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import okhttp3.Request

class MainActivity : AppCompatActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        val status = findViewById<TextView>(R.id.status)
        val retry = findViewById<Button>(R.id.retry)
        val actions = findViewById<View>(R.id.actions)
        val vault = findViewById<View>(R.id.vault)
        vault.visibility = if (SampleConfig.VAULT_FILE.isEmpty()) View.GONE else View.VISIBLE

        retry.setOnClickListener { (application as App).startPinVault() }
        onClick(R.id.request, R.id.request_result) { request() }
        onClick(R.id.update, R.id.update_result) { update() }
        onClick(R.id.file, R.id.file_result) { file() }

        lifecycleScope.launch {
            (application as App).start.collect { result ->
                status.text = when (result) {
                    null -> getString(R.string.starting)
                    is InitResult.Ready -> getString(R.string.ready, result.version)
                    is InitResult.Failed -> getString(R.string.start_failed, result.reason)
                }
                // Fail closed: no request leaves the app until PinVault is ready.
                actions.visibility = if (result is InitResult.Ready) View.VISIBLE else View.GONE
                retry.visibility = if (result is InitResult.Failed) View.VISIBLE else View.GONE
            }
        }
    }

    /** A request through the pinned client. A server with another key is refused here. */
    private suspend fun request(): String = withContext(Dispatchers.IO) {
        val request = Request.Builder().url(SampleConfig.REQUEST_URL).build()
        PinVault.getClient().newCall(request).execute().use { "HTTP ${it.code}" }
    }

    /** Asks the server now. The library also asks every few hours by itself. */
    private suspend fun update(): String = when (val result = PinVault.updateNow()) {
        is UpdateResult.Updated -> getString(R.string.updated, result.newVersion)
        UpdateResult.AlreadyCurrent -> getString(R.string.current, PinVault.currentVersion())
        is UpdateResult.Failed -> result.reason
    }

    /** Downloads the file if there is a newer one, then reads the copy stored on the phone. */
    private suspend fun file(): String = withContext(Dispatchers.IO) {
        val fetched = PinVault.fetchFile(SampleConfig.VAULT_FILE)
        val text = PinVault.loadFileAsString(SampleConfig.VAULT_FILE)
        when {
            text != null -> getString(R.string.file, PinVault.fileVersion(SampleConfig.VAULT_FILE), text)
            fetched is VaultFileResult.Failed -> fetched.reason
            else -> PinVault.fileStatus(SampleConfig.VAULT_FILE).name
        }
    }

    private fun onClick(buttonId: Int, resultId: Int, action: suspend () -> String) {
        val button = findViewById<Button>(buttonId)
        val output = findViewById<TextView>(resultId)
        button.setOnClickListener {
            button.isEnabled = false
            lifecycleScope.launch {
                output.text = try {
                    action()
                } catch (e: Exception) {
                    getString(R.string.refused, e.javaClass.simpleName, e.message.orEmpty())
                }
                button.isEnabled = true
            }
        }
    }
}
