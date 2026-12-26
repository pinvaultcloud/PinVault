package com.pinvaultcloud.sample.networklibraries

import android.content.Context
import coil3.ImageLoader
import coil3.SingletonImageLoader
import coil3.network.okhttp.OkHttpNetworkFetcherFactory
import com.pinvaultcloud.pinvault.PinVault

// Needs io.coil-kt.coil3:coil (or coil-compose) and io.coil-kt.coil3:coil-network-okhttp.

/** An image loader that downloads through the pinned client. Only this loader is pinned: see [pinCoil] for the rest. */
fun pinnedCoilImageLoader(context: Context): ImageLoader = ImageLoader.Builder(context)
    .components { add(OkHttpNetworkFetcherFactory(callFactory = { PinVault.getClient() })) }
    .build()

/**
 * Makes the pinned loader the one the whole app uses. `AsyncImage`, `imageView.load(url)` and `context.imageLoader` take
 * Coil's single loader, and the one Coil makes by itself is **not** pinned. Call this before the first image is asked
 * for: it changes nothing once Coil has made its own loader.
 */
fun pinCoil(context: Context) {
    SingletonImageLoader.setSafe { pinnedCoilImageLoader(it) }
}
