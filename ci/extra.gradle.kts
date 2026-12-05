
// ---- Added by ci/prepare_android.sh (signing + minSdk) ----
val popKeyFile = rootProject.file("key.properties")
val popKeys: Map<String, String> =
    if (popKeyFile.exists())
        popKeyFile.readLines()
            .filter { it.contains("=") }
            .associate { it.substringBefore("=").trim() to it.substringAfter("=").trim() }
    else emptyMap()

android {
    defaultConfig {
        minSdk = 23
    }
    buildTypes {
        getByName("release") {
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
    if (popKeyFile.exists()) {
        signingConfigs {
            create("upload") {
                keyAlias = popKeys["keyAlias"]
                keyPassword = popKeys["keyPassword"]
                storeFile = file(popKeys["storeFile"] ?: "upload-keystore.jks")
                storePassword = popKeys["storePassword"]
            }
        }
        buildTypes {
            getByName("release") {
                signingConfig = signingConfigs.getByName("upload")
            }
        }
    }
}
