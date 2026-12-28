#!/usr/bin/env bash
# Makes the key all finished versions for Android are signed with. Has to be
# run only once: whoever loses the key can never again update the app.
set -euo pipefail
folder="$HOME/.config/fogfront"
store="$folder/fogfront.jks"
if [[ -e "$store" || -e "$folder/key.properties" ]]; then
  echo "There is a key already in $folder. Nothing was changed." >&2
  exit 1
fi
read -rsp 'New password (at least 12 letters or digits): ' password; echo
read -rsp 'Once more: ' again; echo
if [[ "$password" != "$again" ]]; then echo 'Not the same.' >&2; exit 1; fi
# Other characters would mean something else in the file Gradle reads.
if [[ ! "$password" =~ ^[A-Za-z0-9_.-]{12,}$ ]]; then
  echo 'Please use at least 12 letters, digits, dots, hyphens or underscores.' >&2
  exit 1
fi
umask 077
mkdir -p "$folder"
export password
keytool -genkeypair -keystore "$store" -storetype PKCS12 -alias fogfront \
  -keyalg RSA -keysize 4096 -validity 20000 -dname 'CN=Fogfront' \
  -storepass:env password
cat > "$folder/key.properties" <<EOF
storeFile=$store
storePassword=$password
keyAlias=fogfront
EOF
keytool -list -v -keystore "$store" -storepass:env password | grep 'SHA256:'
echo "Done. Copy the folder $folder to a safe place outside of this computer."
