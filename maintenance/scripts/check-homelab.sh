#!/usr/bin/env bash
set -u

usage() {
    cat <<'EOF'
Usage: bash maintenance/scripts/check-homelab.sh [--mount PATH UUID] [--url URL] [--ca FILE] [--backup]

Report local systemd and Docker status on Linux. Repeat --mount and --url
to check an exact filesystem mount or a credential-free LAN endpoint.
EOF
}

mount_paths=()
mount_uuids=()
urls=()
ca_options=()
check_backup=false
failed=0

invalid() { usage >&2; exit 2; }
pass() { printf 'PASS %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; failed=1; }

while (( $# )); do
    case "$1" in
        --mount)
            (( $# >= 3 )) && [[ $2 == /* && -n $3 ]] || invalid
            mount_paths+=("$2"); mount_uuids+=("$3"); shift 3 ;;
        --url)
            (( $# >= 2 )) && [[ $2 =~ ^https?://[^/@?#[:space:]]+(/[^?#[:space:]]*)?$ ]] || invalid
            urls+=("$2"); shift 2 ;;
        --ca)
            (( $# >= 2 )) && [[ -r $2 ]] || invalid
            ca_options=(--cacert "$2"); shift 2 ;;
        --backup) check_backup=true; shift ;;
        --help|-h) usage; exit 0 ;;
        *) invalid ;;
    esac
done

printf 'Host %s\n' "$(uname -n)"
if command -v systemctl >/dev/null; then
    for service in ssh avahi-daemon docker; do
        state=$(systemctl is-active "$service.service" 2>/dev/null) || true
        printf 'INFO %s %s\n' "$service" "${state:-unavailable}"
    done
fi

if command -v docker >/dev/null; then
    if projects=$(docker compose ls --all 2>/dev/null); then
        pass 'Docker Compose project listing'
        printf '%s\n' "$projects"
    else
        fail 'Docker Compose project listing (check engine and account access)'
    fi
fi

for index in "${!mount_paths[@]}"; do
    path=${mount_paths[$index]}
    if actual=$(findmnt -rn --mountpoint "$path" -o UUID 2>/dev/null) && [[ $actual == "${mount_uuids[$index]}" ]]; then
        pass "expected filesystem at $path"
    else
        fail "missing or unexpected filesystem at $path"
    fi
done

for url in "${urls[@]}"; do
    if status=$(curl --disable --silent --fail --noproxy '*' --connect-timeout 4 --max-time 10 \
        --output /dev/null --write-out '%{http_code}' "${ca_options[@]}" -- "$url" 2>/dev/null); then
        pass "HTTP $status $url"
    else
        fail "HTTP ${status:-unavailable} $url"
    fi
done

if $check_backup; then
    if systemctl is-active --quiet homelab-files-backup.timer 2>/dev/null; then
        pass 'nightly backup timer active'
        systemctl list-timers --all homelab-files-backup.timer --no-pager
    else
        fail 'nightly backup timer inactive or unavailable'
    fi
    if result=$(systemctl show homelab-files-backup.service --no-pager \
        -p Result -p ExecMainStartTimestamp -p ExecMainExitTimestamp 2>/dev/null) &&
        [[ $result == *'Result=success'* && $result =~ ExecMainExitTimestamp=[^[:space:]] ]]; then
        pass 'last recorded backup unit run succeeded'
        printf '%s\n' "$result"
    else
        fail 'backup unit has no recorded successful last run'
    fi
fi

exit "$failed"
