#!/bin/bash

BACKUP_ITEMS=(
    "/home/talanetw/public_html/GlyNet"
)

BACKUP_DIR="$HOME/.bak2tg"
ZIP_BASENAME="backup_$(date +%Y-%m-%d_%H-%M-%S)"
ZIP_PATH="$BACKUP_DIR/$ZIP_BASENAME.zip"

TELEGRAM_TOKEN=""
CHAT_ID=""

mkdir -p "$BACKUP_DIR"


echo "[*] Creating split ZIP archive..."
cd /
zip -s 45m -r "$ZIP_PATH" "${BACKUP_ITEMS[@]}"

if [ $? -ne 0 ]; then
  echo "[!] ZIP creation failed!"
  exit 1
fi


echo "[*] Sending parts to Telegram..."
SUCCESS=true
PARTS=("$BACKUP_DIR"/"$ZIP_BASENAME"*)

for part in "${PARTS[@]}"; do
  echo "   -> Sending $(basename "$part") ($(du -h "$part" | cut -f1))"
  RESP=$(curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_TOKEN}/sendDocument" \
    -F chat_id="$CHAT_ID" \
    -F document=@"$part" \
    -F caption="Backup Part: $(basename "$part")")

  if [[ $RESP != *'"ok":true'* ]]; then
    echo "[!] Failed to send $(basename "$part")"
    SUCCESS=false
  fi
done


if [ "$SUCCESS" = true ]; then
  echo "[*] Cleaning up created backup files..."
  rm -f "${PARTS[@]}"
  echo "[✓] Backup parts removed from server."
else
  echo "[!] Some parts failed to send. Files kept for safety."
fi

echo "[✓] Done!" 

