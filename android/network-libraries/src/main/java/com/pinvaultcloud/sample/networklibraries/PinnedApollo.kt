package com.pinvaultcloud.sample.networklibraries

import com.apollographql.apollo.ApolloClient
import com.apollographql.apollo.network.okHttpClient
import com.pinvaultcloud.pinvault.PinVault

// Needs com.apollographql.apollo:apollo-runtime, version 4.

/** Apollo Kotlin (GraphQL) over the pinned client. Call it after `PinVault.init` answered `InitResult.Ready`. */
fun pinnedApolloClient(serverUrl: String): ApolloClient = ApolloClient.Builder()
    .serverUrl(serverUrl)
    .okHttpClient(PinVault.getClient())
    .build()
