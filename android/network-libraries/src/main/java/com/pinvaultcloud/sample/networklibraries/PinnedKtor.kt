package com.pinvaultcloud.sample.networklibraries

import com.pinvaultcloud.pinvault.PinVault
import io.ktor.client.HttpClient
import io.ktor.client.engine.okhttp.OkHttp

// Needs io.ktor:ktor-client-okhttp. Ktor's other engines are not pinned.

/**
 * Ktor's OkHttp engine over the pinned client. Call it after `PinVault.init` answered `InitResult.Ready`.
 *
 * Keep `followRedirects = false`. Ktor follows redirects itself, and on the way to another host it removes only the
 * `Authorization` header: an API key or a session header of your own would go to the host the redirect names. With this
 * line your code gets the 3xx answer and decides.
 */
fun pinnedKtorClient(): HttpClient = HttpClient(OkHttp) {
    engine { preconfigured = PinVault.getClient() }
    followRedirects = false
}
