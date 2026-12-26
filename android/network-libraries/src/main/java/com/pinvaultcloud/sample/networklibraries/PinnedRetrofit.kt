package com.pinvaultcloud.sample.networklibraries

import com.pinvaultcloud.pinvault.PinVault
import retrofit2.Retrofit
import retrofit2.converter.scalars.ScalarsConverterFactory

// Needs com.squareup.retrofit2:retrofit, and the converter you use (here converter-scalars).

/**
 * Retrofit over the pinned client. Call it after `PinVault.init` answered `InitResult.Ready`: before that `getClient()`
 * throws. The client follows your pin list by itself, so one Retrofit for the whole app is fine. Build a new one after
 * `PinVault.reset()`.
 */
fun pinnedRetrofit(baseUrl: String): Retrofit = Retrofit.Builder()
    .baseUrl(baseUrl)
    .client(PinVault.getClient())
    .addConverterFactory(ScalarsConverterFactory.create())
    .build()
