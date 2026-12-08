#!/bin/bash
# Pirate Blocks v6 - CI APK build for GitHub Actions (ubuntu-latest)
set -e
cd "$GITHUB_WORKSPACE"

# --- tools ---
sudo apt-get update -qq
sudo apt-get install -y -qq gettext zip

# --- sources ---
git clone --depth 1 --branch 5.18.1 https://github.com/luanti-org/luanti.git luanti
git clone --depth 1 https://codeberg.org/mineclonia/mineclonia.git mineclonia

# --- assemble game ---
G="$GITHUB_WORKSPACE/luanti/games/pirateblocks"
mkdir -p "$GITHUB_WORKSPACE/luanti/games"
cp -r mineclonia "$G"
rm -rf "$G/.git"
cp -r "$GITHUB_WORKSPACE/pirateblocks/." "$G/"

# --- android SDK/NDK ---
SDKM=$(ls "$ANDROID_HOME"/cmdline-tools/*/bin/sdkmanager 2>/dev/null | sort -V | tail -1)
echo "sdkmanager: $SDKM"
yes | "$SDKM" --licenses > /dev/null 2>&1 || true
"$SDKM" 'platforms;android-34' 'build-tools;34.0.0' 'ndk;30.0.16248370'
printf 'sdk.dir=%s\n' "$ANDROID_HOME" > luanti/android/local.properties

# --- android patches ---
cd luanti/android
sed -i 's|<string name="label">Luanti</string>|<string name="label">Pirate Blocks</string>|' app/src/main/res/values/strings.xml
cp "$G/menu/icon.png" app/src/main/res/mipmap/ic_launcher.png
sed -i "s|applicationId 'net.minetest.minetest'|applicationId 'com.clipforge.pirateblocks'|" app/build.gradle
sed -i 's|compileSdk = 36|compileSdk = 34|; s|targetSdkVersion 36|targetSdkVersion 34|' app/build.gradle
sed -i "s|include 'armeabi-v7a', 'arm64-v8a', 'x86', 'x86_64'|include 'arm64-v8a'|" app/build.gradle
python3 - <<'PYEOF'
p = "app/build.gradle"
s = open(p).read()
if "assetsFolder}/games" not in s:
    game_copy = '''		copy {
			from "${projRoot}/games" into "${assetsFolder}/games"
		}
		file("${assetsFolder}/minetest.conf").text = "default_game = pirateblocks\\n"
		file("${assetsFolder}/.nomedia").text = ""'''
    s = s.replace('''		file("${assetsFolder}/.nomedia").text = ""''', game_copy)
    open(p, "w").write(s)
print("gradle patched")
PYEOF

# --- build ---
./gradlew app:assembleDebug --no-daemon --console=plain

APK=$(ls app/build/outputs/apk/debug/*.apk | head -1)
cp "$APK" "$GITHUB_WORKSPACE/PirateBlocks-v6.0.apk"
echo "apk_size=$(stat -c%s "$GITHUB_WORKSPACE/PirateBlocks-v6.0.apk")" >> "$GITHUB_OUTPUT"
sha256sum "$GITHUB_WORKSPACE/PirateBlocks-v6.0.apk" | tee "$GITHUB_WORKSPACE/PirateBlocks-v6.0.apk.sha256"

# --- source zip (game dir + android local changes doc) ---
cd "$GITHUB_WORKSPACE"
cat > ANDROID-LOCAL-CHANGES.md <<'EOF'
# Android local build changes (on top of Luanti tag 5.18.1, unmodified otherwise)
- applicationId com.clipforge.pirateblocks, label "Pirate Blocks"
- arm64-v8a-only ABI split, compileSdk/targetSdk 34
- gradle copy step bundling luanti/games into APK assets + default minetest.conf with default_game = pirateblocks
- app icon replaced with Pirate Blocks original art
Build: JDK 17, Android SDK platform 34, NDK 30.0.16248370, ./gradlew app:assembleDebug
EOF
zip -qr pirate-blocks-v6.0-source.zip luanti/games/pirateblocks ANDROID-LOCAL-CHANGES.md
echo DONE
