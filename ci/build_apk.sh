#!/bin/bash
# Pirate Blocks v7.2 - CI APK build for GitHub Actions (ubuntu-latest)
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
"$SDKM" 'platforms;android-36' 'platforms;android-34' 'build-tools;34.0.0' 'ndk;30.0.16248370'
printf 'sdk.dir=%s\n' "$ANDROID_HOME" > luanti/android/local.properties


# --- engine patches (touch HUD) ---
cd "$GITHUB_WORKSPACE/luanti"
sed -i 's|\tN_("Aux1"),|\tN_("Skill"),|' src/gui/touchscreenlayout.cpp
sed -i 's|\tN_("Overflow menu"),|\tN_("Menu"),|' src/gui/touchscreenlayout.cpp
sed -i 's|setDefault("touch_interaction_style", "tap");|setDefault("touch_interaction_style", "buttons_crosshair");|' src/defaultsettings.cpp
grep -q 'N_("Skill")' src/gui/touchscreenlayout.cpp || { echo "touch label patch failed"; exit 1; }
grep -q 'buttons_crosshair' src/defaultsettings.cpp || { echo "interaction style patch failed"; exit 1; }

# --- custom touch button: FORM (cycles the rubber form) ---
python3 - <<'PYEOF'
import sys
def patch(path, old, new):
    s = open(path).read()
    if new.strip().split("\n")[0] in s and old not in s:
        return  # already applied
    if old not in s:
        print("PATCH ANCHOR MISSING in", path, ":", old[:60]); sys.exit(1)
    open(path, "w").write(s.replace(old, new, 1))
    print("patched", path)

patch("src/client/keys.h", "\t\tDROP,\n", "\t\tDROP,\n\t\tPB_FORM,\n")
patch("src/gui/touchscreenlayout.h", "\tdrop_id,\n", "\tdrop_id,\n\tpb_form_id,\n")
patch("src/gui/touchscreenlayout.cpp", '\t"drop",\n', '\t"drop",\n\t"pb_form",\n')
patch("src/gui/touchscreenlayout.cpp", '\tN_("Drop"),\n', '\tN_("Drop"),\n\tN_("Form"),\n')
patch("src/gui/touchscreenlayout.cpp", '\t"drop_btn.png",\n', '\t"drop_btn.png",\n\t"form_btn.png",\n')
patch("src/gui/touchcontrols.cpp", "\t\tcase drop_id:\n\t\t\treturn KeyType::DROP;\n",
      "\t\tcase drop_id:\n\t\t\treturn KeyType::DROP;\n\t\tcase pb_form_id:\n\t\t\treturn KeyType::PB_FORM;\n")
patch("src/client/game.cpp", "\t} else if (wasKeyDown(KeyType::INVENTORY)) {",
      "\t} else if (wasKeyDown(KeyType::PB_FORM)) {\n"
      "\t\tif (client->modsLoaded())\n"
      "\t\t\tclient->sendChatMessage(L\"/formnext\");\n"
      "\t} else if (wasKeyDown(KeyType::INVENTORY)) {")
print("form button patch done")
PYEOF
# button icon: copy our own art into the engine texture pack so the button renders
cp "$GITHUB_WORKSPACE/pirateblocks/mods/pb_rubber/textures/pb_icon_cloud.png" "$GITHUB_WORKSPACE/luanti/textures/base/pack/form_btn.png"
test -f "$GITHUB_WORKSPACE/luanti/textures/base/pack/form_btn.png" || { echo "form button texture missing"; exit 1; }
grep -q 'pb_form_id' src/gui/touchscreenlayout.h || { echo "form button id patch failed"; exit 1; }
cd "$GITHUB_WORKSPACE"

# --- android patches ---
cd luanti/android
sed -i 's|<string name="label">Luanti</string>|<string name="label">Pirate Blocks</string>|' app/src/main/res/values/strings.xml
cp "$G/menu/icon.png" app/src/main/res/mipmap/ic_launcher.png
sed -i "s|applicationId 'net.minetest.minetest'|applicationId 'com.clipforge.pirateblocks'|" app/build.gradle
sed -i 's|targetSdkVersion 36|targetSdkVersion 34|' app/build.gradle
sed -i "s|include 'armeabi-v7a', 'arm64-v8a', 'x86', 'x86_64'|include 'arm64-v8a'|" app/build.gradle
python3 - <<'PYEOF'
p = "app/build.gradle"
s = open(p).read()
if "assetsFolder}/games" not in s:
    game_copy = '''		copy {
			from "${projRoot}/games" into "${assetsFolder}/games"
		}
		file("${assetsFolder}/minetest.conf").text = "default_game = pirateblocks\\ntouch_controls = true\\ntouch_interaction_style = buttons_crosshair\\ntouch_layout = {\\"version\\":1,\\"layout\\":{\\"overflow\\":{\\"position_x\\":1,\\"position_y\\":1,\\"offset_x\\":-0.75,\\"offset_y\\":-5.0},\\"jump\\":{\\"position_x\\":1,\\"position_y\\":1,\\"offset_x\\":-1.0,\\"offset_y\\":-0.5},\\"sneak\\":{\\"position_x\\":1,\\"position_y\\":1,\\"offset_x\\":-2.5,\\"offset_y\\":-0.5},\\"dig\\":{\\"position_x\\":1,\\"position_y\\":1,\\"offset_x\\":-1.0,\\"offset_y\\":-2.0},\\"place\\":{\\"position_x\\":1,\\"position_y\\":1,\\"offset_x\\":-2.5,\\"offset_y\\":-2.0},\\"aux1\\":{\\"position_x\\":1,\\"position_y\\":1,\\"offset_x\\":-1.0,\\"offset_y\\":-3.5},\\"drop\\":{\\"position_x\\":1,\\"position_y\\":1,\\"offset_x\\":-2.5,\\"offset_y\\":-3.5}}}\\n"
		file("${assetsFolder}/.nomedia").text = ""'''
    s = s.replace('''		file("${assetsFolder}/.nomedia").text = ""''', game_copy)
    open(p, "w").write(s)
print("gradle patched")
PYEOF

# --- build ---
./gradlew app:assembleDebug --no-daemon --console=plain

APK=$(ls app/build/outputs/apk/debug/*.apk | head -1)
cp "$APK" "$GITHUB_WORKSPACE/PirateBlocks-v7.2.apk"
echo "apk_size=$(stat -c%s "$GITHUB_WORKSPACE/PirateBlocks-v7.2.apk")" >> "$GITHUB_OUTPUT"
sha256sum "$GITHUB_WORKSPACE/PirateBlocks-v7.2.apk" | tee "$GITHUB_WORKSPACE/PirateBlocks-v7.2.apk.sha256"

# --- source zip (game dir + android local changes doc) ---
cd "$GITHUB_WORKSPACE"
cat > ANDROID-LOCAL-CHANGES.md <<'EOF'
# Android local build changes (on top of Luanti tag 5.18.1, unmodified otherwise)
- applicationId com.clipforge.pirateblocks, label "Pirate Blocks"
- arm64-v8a-only ABI split, compileSdk/targetSdk 34
- gradle copy step bundling luanti/games into APK assets + default minetest.conf with default_game, touch_controls, buttons_crosshair style and the touch button layout
- app icon replaced with Pirate Blocks original art
Build: JDK 17, Android SDK platform 34, NDK 30.0.16248370, ./gradlew app:assembleDebug
EOF
zip -qr pirate-blocks-v7.2-source.zip luanti/games/pirateblocks ANDROID-LOCAL-CHANGES.md
echo DONE
