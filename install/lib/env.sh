# shellcheck shell=bash
# Reads .env the way docker compose does. Sourced by the host scripts.

# env_file_value FILE KEY: the last value of KEY without quotes or a trailing comment; empty when absent.
env_file_value() {
  [ -f "$1" ] || return 0
  sed -n "s/^$2=//p" "$1" | tail -n 1 | tr -d '\r' | sed -E \
    -e 's/^[[:space:]]*"([^"]*)".*$/\1/;t' \
    -e "s/^[[:space:]]*'([^']*)'.*\$/\1/;t" \
    -e 's/(^|[[:space:]]+)#.*$//' -e 's/^[[:space:]]+//' -e 's/[[:space:]]+$//'
}
