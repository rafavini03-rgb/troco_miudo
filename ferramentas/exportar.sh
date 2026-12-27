#!/usr/bin/env bash
# Gera os APKs assinados. Roda no Actions; no computador, precisa do Godot em
# $GODOT, do Android SDK em $ANDROID_HOME, do JDK em $JAVA_HOME e da chave em
# $ANDROID_CHAVE_ARQUIVO com a senha em $ANDROID_SENHA.
set -euo pipefail
cd "$(dirname "$0")/.."
versao="$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)"
IFS=. read -r a b c <<<"$versao"
codigo=$((10#$a * 10000 + 10#$b * 100 + 10#$c))
sed -i "s/^version\/code=.*/version\/code=$codigo/; s/^version\/name=.*/version\/name=\"$versao\"/" export_presets.cfg

# A chave pode ter sido criada para outro app: usa o alias que estiver nela.
mapfile -t aliases < <(keytool -J-Duser.language=en -list -keystore "$ANDROID_CHAVE_ARQUIVO" -storepass:env ANDROID_SENHA 2>/dev/null | sed -n 's/^\([^,]*\), .*PrivateKeyEntry.*/\1/p')
[ "${#aliases[@]}" = 1 ] || { echo "::error::Esperava uma chave no arquivo e achei ${#aliases[@]}. Confira ANDROID_CHAVE_BASE64 e ANDROID_SENHA."; exit 1; }
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$ANDROID_CHAVE_ARQUIVO"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER="${aliases[0]}"
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$ANDROID_SENHA"

ajustes="${XDG_CONFIG_HOME:-$HOME/.config}/godot/editor_settings-4.7.tres"
mkdir -p "$(dirname "$ajustes")" saida
[ -f "$ajustes" ] || printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\nexport/android/android_sdk_path = "%s"\nexport/android/java_sdk_path = "%s"\n' "$ANDROID_HOME" "$JAVA_HOME" > "$ajustes"
"$GODOT" --headless --import
"$GODOT" --headless --export-release Android saida/troco-miudo.apk
"$GODOT" --headless --export-release Emulador saida/troco-miudo-emulador.apk
ls -la saida
[ -s saida/troco-miudo.apk ] && [ -s saida/troco-miudo-emulador.apk ]
