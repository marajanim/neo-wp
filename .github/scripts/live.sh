#!/usr/bin/env bash
# Moves code between this repository and the live site (neo-bd.com) over FTPS.
#
#   live.sh check        compare live code with Git; changes nothing
#   live.sh deploy       check, upload, then verify the site
#   live.sh deploy-full  same, but re-upload every image/video/font as well
#   live.sh pull         copy the live code into the working tree
#
# Needs FTP_HOST, FTP_PORT, FTP_USERNAME, FTP_PASSWORD and SITE_URL. The FTP
# account's root must be the live site's wp-content directory.
set -euo pipefail

action="${1:?usage: live.sh check|deploy|deploy-full|pull}"
cd "$(git rev-parse --show-toplevel)"
live="$(mktemp -d)"
trap 'rm -rf "$live"' EXIT

# repository directory : directory on the server
dirs=(
  plugins/neo-content:plugins/neo-content
  plugins/neo-pencil:plugins/neo-pencil
  theme/neo:themes/neo
)
# Files the hosting server creates by itself.
# Quoted for lftp, which would otherwise read | as a pipe.
junk='"(^|/)(error_log|[.]ftpquota)$"'

ftp() {
  {
    cat <<'LFTP'
set cmd:fail-exit true
set ftp:ssl-force true
set ftp:ssl-protect-data true
set ssl:verify-certificate true
set net:max-retries 3
set net:timeout 30
set xfer:use-temp-file true
LFTP
    cat
    echo bye
  } | lftp -u "$FTP_USERNAME","$FTP_PASSWORD" -p "$FTP_PORT" "$FTP_HOST"
}

# Everything except theme/neo/assets, which is large and handled separately.
fetch_live_code() {
  echo "Reading live code..."
  for d in "${dirs[@]}"; do
    mkdir -p "$live/${d%%:*}"
    echo "mirror --no-perms --parallel=4 --exclude ^assets/ --exclude $junk ${d#*:}/ $live/${d%%:*}/"
  done | ftp
}

# A live file is safe to replace only if that exact version is in Git history.
# Anything else was edited on the server, and deploying would destroy the edit.
check_for_server_edits() {
  local known edited=0 file path
  known="$(mktemp)"
  git -c core.quotePath=false log -m --format= --raw --no-abbrev --no-renames HEAD -- theme plugins |
    awk -F'\t' '{ split($1, f, " "); print f[4] "\t" $2 }' | sort -u > "$known"

  while IFS= read -r -d '' file; do
    path="${file#"$live"/}"
    if ! grep -qxF "$(git hash-object --no-filters "$file")"$'\t'"$path" "$known" &&
       ! grep -qxF "$(tr -d '\r' < "$file" | git hash-object --stdin)"$'\t'"$path" "$known"; then
      echo "::error::Edited on the live server but not in Git: $path"
      edited=1
    fi
  done < <(find "$live" -type f -print0)
  rm -f "$known"

  if [ "$edited" = 1 ]; then
    echo "Nothing was deployed. Run this workflow with the action 'pull' to save the live edits to Git."
    return 1
  fi
  echo "Live code has no unsaved server edits."
}

list_pending_changes() {
  local d
  echo "Differences between live and this commit:"
  for d in "${dirs[@]}"; do
    diff -rq --exclude=assets "$live/${d%%:*}" "${d%%:*}" || true
  done
}

lint_php() {
  local out
  if ! out="$(find theme plugins -name '*.php' -print0 | xargs -0 -n1 -P4 php -l 2>&1)"; then
    grep -v '^No syntax errors' <<< "$out"
    echo "::error::PHP syntax error. Nothing was deployed."
    return 1
  fi
  echo "PHP syntax is valid."
}

upload() {
  # Without times to compare, assets are uploaded when missing or a different size.
  local assets_flag="--ignore-time" d
  [ "$action" = deploy-full ] && assets_flag="--transfer-all"
  {
    # Assets go first so new code never points at a file that is not there yet.
    echo "mirror --reverse $assets_flag --no-perms --parallel=4 --verbose theme/neo/assets/ themes/neo/assets/"
    for d in "${dirs[@]}"; do
      echo "mirror --reverse --delete --transfer-all --no-perms --parallel=4 --verbose --exclude ^assets/ --exclude $junk ${d%%:*}/ ${d#*:}/"
    done
  } | ftp
}

verify_site() {
  local failed=0 file url page body
  sleep 5
  for file in theme/neo/*.css theme/neo/*.js; do
    url="$SITE_URL/wp-content/themes/neo/${file##*/}?deploy=$(git rev-parse HEAD)"
    curl -fsS --retry 3 --max-time 40 "$url" | cmp -s - "$file" || { echo "::error::Live copy does not match: $file"; failed=1; }
  done
  for page in / /about/ /products-services/ /associates/ /gallery/ /team-organogram/ /contact/; do
    body="$(curl -fsSL --retry 3 --max-time 40 "$SITE_URL$page")" || { echo "::error::Page failed to load: $page"; failed=1; continue; }
    if ! grep -q '</html>' <<< "$body" || grep -qi 'critical error on this website' <<< "$body"; then
      echo "::error::Page is broken: $page"; failed=1
    fi
  done
  [ "$failed" = 0 ] || { echo "The upload finished but the site did not pass its checks. Revert the commit and push to roll back."; return 1; }
  echo "Live site verified: $SITE_URL"
}

case "$action" in
  check)
    fetch_live_code; list_pending_changes; check_for_server_edits ;;
  deploy | deploy-full)
    lint_php; fetch_live_code; check_for_server_edits; upload; verify_site ;;
  pull)
    fetch_live_code
    for d in "${dirs[@]}"; do
      rsync -r --checksum --delete --exclude=/assets/ "$live/${d%%:*}/" "${d%%:*}/"
    done
    echo "mirror --no-perms --ignore-time --parallel=4 --exclude $junk themes/neo/assets/ theme/neo/assets/" | ftp
    git add -A theme plugins
    git diff --cached --stat ;;
  *)
    echo "Unknown action: $action" >&2; exit 2 ;;
esac
