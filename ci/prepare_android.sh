#!/usr/bin/env bash
# Creates the Android project files in CI (no Android Studio needed),
# then adds our manifest, icons, AdMob ID and Play Store signing.
set -euo pipefail

if [ ! -d android ]; then
  flutter create --platforms=android --org com.priyanshgames --project-name balloon_pop_kids .
fi

cp ci/AndroidManifest.xml android/app/src/main/AndroidManifest.xml
APP_ID="${ADMOB_APP_ID:-}"
if [ -z "$APP_ID" ]; then APP_ID="ca-app-pub-3940256099942544~3347511713"; fi   # Google test ID
sed -i "s|ADMOB_APP_ID_PLACEHOLDER|$APP_ID|" android/app/src/main/AndroidManifest.xml

for d in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  cp "ci/icons/ic_launcher-$d.png" "android/app/src/main/res/mipmap-$d/ic_launcher.png"
done

if ! grep -q "Added by ci/prepare_android.sh" android/app/build.gradle* ; then
  if [ -f android/app/build.gradle.kts ]; then
    cat ci/extra.gradle.kts >> android/app/build.gradle.kts
  else
    cat ci/extra.gradle >> android/app/build.gradle
  fi
fi

if [ -n "${KEYSTORE_BASE64:-}" ]; then
  echo "$KEYSTORE_BASE64" | base64 -d > android/app/upload-keystore.jks
  cat > android/key.properties <<EOF
storePassword=${STORE_PASSWORD}
keyPassword=${KEY_PASSWORD}
keyAlias=${KEY_ALIAS}
storeFile=upload-keystore.jks
EOF
  echo "Release signing: upload key"
else
  echo "No KEYSTORE_BASE64 secret: release is signed with a debug key (fine for testing, NOT for Play Store)"
fi
