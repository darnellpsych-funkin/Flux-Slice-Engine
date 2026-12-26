#!/bin/bash
# subir_android.sh CARPETA ETIQUETA: revisa el APK y lo pone en el release, con el LEEME en un zip aparte
set -e
. .github/release/datos.sh
bash .github/release/borrador.sh   # (por si lo borraron mientras se compilaba)
mkdir -p salida; A="$ARCHIVO-$VERSION-android.apk"; ls -la "$1"
cp "$1"/*.apk "salida/$A"; ls -la salida
H=$(ls -d "$ANDROID_HOME"/build-tools/3[5-9]* | tail -1)
"$H/aapt2" dump badging "salida/$A" | grep -E "^package|sdkVersion|native-code|application-label:"
"$H/apksigner" verify --print-certs "salida/$A" | head -5
gh release upload "$2" "salida/$A" -R "$GITHUB_REPOSITORY" --clobber
gh release view "$2" -R "$GITHUB_REPOSITORY" --json url,isDraft,assets --jq '.url, .isDraft, (.assets[] | [.name, .size] | @tsv)'
