package com.pinvaultcloud.sample.networklibraries

import android.content.Context
import com.bumptech.glide.Glide
import com.bumptech.glide.GlideBuilder
import com.bumptech.glide.Registry
import com.bumptech.glide.annotation.GlideModule
import com.bumptech.glide.integration.okhttp3.OkHttpUrlLoader
import com.bumptech.glide.load.model.GlideUrl
import com.bumptech.glide.module.AppGlideModule
import com.pinvaultcloud.pinvault.PinVault
import java.io.InputStream

// Needs com.github.bumptech.glide:glide and com.github.bumptech.glide:okhttp3-integration. Use one of the two ways below.

/**
 * While the app runs: call it once, after `PinVault.init` answered `InitResult.Ready` and before the first image. An
 * image loaded earlier went through Glide's own client, which is **not** pinned.
 */
fun pinGlide(context: Context) {
    Glide.get(context).registry.replace(
        GlideUrl::class.java, InputStream::class.java, OkHttpUrlLoader.Factory(PinVault.getClient())
    )
}

/**
 * With Glide's annotation processor (`com.github.bumptech.glide:compiler`): the same line in your app's module, so no
 * image can go out before it. Glide reads the module on the first `Glide.with(...)`. PinVault must be ready by then:
 * before that `getClient()` throws.
 */
@GlideModule
class PinVaultGlideModule : AppGlideModule() {
    override fun registerComponents(context: Context, glide: Glide, registry: Registry) {
        registry.replace(GlideUrl::class.java, InputStream::class.java, OkHttpUrlLoader.Factory(PinVault.getClient()))
    }

    override fun applyOptions(context: Context, builder: GlideBuilder) {}
}
