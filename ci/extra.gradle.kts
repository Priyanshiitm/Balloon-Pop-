
// ---- Added by ci/prepare_android.sh (signing + minSdk) ----
val popKeyFile = rootProject.file("key.properties")
val popKeys = java.util.Properties().apply {
    if (popKeyFile.exists()) popKeyFile.inputStream().use { load(it) }
}
android {
    defaultConfig {
        minSdk = 23
    }
    if (popKeyFile.exists()) {
        signingConfigs {
            create("upload") {
                keyAlias = popKeys.getProperty("keyAlias")
                keyPassword = popKeys.getProperty("keyPassword")
                storeFile = file(popKeys.getProperty("storeFile"))
                storePassword = popKeys.getProperty("storePassword")
            }
        }
        buildTypes {
            getByName("release") {
                signingConfig = signingConfigs.getByName("upload")
            }
        }
    }
}
