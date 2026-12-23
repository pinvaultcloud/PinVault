package com.pinvaultcloud.sample

import android.app.Application
import com.pinvaultcloud.pinvault.PinVault
import com.pinvaultcloud.pinvault.config.SecurityFileOptions
import com.pinvaultcloud.pinvault.model.InitResult
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow

class App : Application() {

    private val _start = MutableStateFlow<InitResult?>(null)

    /** Null while PinVault is starting. Screens wait for it before their first request. */
    val start: StateFlow<InitResult?> = _start

    override fun onCreate() {
        super.onCreate()
        startPinVault()
    }

    /** The server's address, its pins and its signing keys come from `assets/pinvault_security.json`. */
    fun startPinVault() {
        _start.value = null
        val options = SecurityFileOptions.Builder().updateIntervalHours(4).build()
        PinVault.init(this, options) { result ->
            // Without this call the update interval above never runs.
            if (result is InitResult.Ready) PinVault.schedulePeriodicUpdates()
            _start.value = result
        }
    }
}
