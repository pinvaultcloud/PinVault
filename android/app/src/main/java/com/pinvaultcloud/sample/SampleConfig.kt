package com.pinvaultcloud.sample

/**
 * What to change before the first run, besides putting `pinvault_security.json`
 * (from your panel) into `app/src/main/assets/`.
 */
object SampleConfig {

    /** An address you pinned in the panel (Protected addresses). */
    const val REQUEST_URL = "https://api.example.com/"

    /**
     * Optional: the name of a vault file the security file declares.
     * Empty hides the vault part of the screen.
     */
    const val VAULT_FILE = ""
}
