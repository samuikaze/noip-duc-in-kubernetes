#!/bin/ash

if [ -f .env ]; then
    echo "./.env exists!"
    echo "[Warn] You're in develop mode now, all the credentials and domains will be print to terminal."
    echo "[Warn] If you want to run in production mode, please remove .env file in scripts directory and set all the credentials in environment variables."
    echo ""
    while IFS="=" read -r env_key env_val; do
        eval "$env_key=$env_val"
        printf "%s=%s from dotenv file\n" "$env_key" "$env_val"
    done < .env
fi

# Pass credentials by environment variables so they won't show up in process arguments.
# Line breaks are removed because secrets may be encoded with a trailing newline.
strip_newlines() {
    printf '%s' "$1" | tr -d '\r\n'
}

NOIP_USERNAME="$(strip_newlines "$USERNAME")"
NOIP_PASSWORD="$(strip_newlines "$PASSWORD")"
NOIP_HOSTNAMES="$(strip_newlines "$DOMAINS")"
export NOIP_USERNAME NOIP_PASSWORD NOIP_HOSTNAMES

exec /usr/local/bin/noip-duc
