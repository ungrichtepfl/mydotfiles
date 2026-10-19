#!/bin/sh
# Prints a fresh Gmail access token for the work account.
# Secrets are kept outside the repo, see home/dot-config/neomutt/README.md.

set -eu

secrets="$HOME/.config/google-oauth/work"
if [ ! -r "$secrets" ]; then
  echo "google-oauth-work: cannot read $secrets" >&2
  exit 1
fi
. "$secrets"

exec "$HOME/mydotfiles/scripts/google_oauth2.py" --quiet \
  --user=c.ungricht@scewo.com \
  --client_id="$CLIENT_ID" \
  --client_secret="$CLIENT_SECRET" \
  --refresh_token="$REFRESH_TOKEN"
