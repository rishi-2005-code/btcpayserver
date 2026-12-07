#!/bin/bash
# Regression checks for the developer scripts; no Docker or .NET required.
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
project="$work/project with spaces"
mkdir -p "$project/BTCPayServer/bin/Release/publish" "$work/bin" "$work/outside"
cp "$repo_root/build.sh" "$repo_root/run.sh" "$repo_root/BTCPayServer.Tests/docker-bitcoin-generate.sh" "$project/"
export PATH="$work/bin:$PATH"
export CALL_LOG="$work/calls"
export MOCK_STATUS=0
export MOCK_CONTAINER=container123
export MOCK_ADDRESS=bcrt1testaddress
export MOCK_PS_STATUS=0
export MOCK_ADDRESS_STATUS=0

cat > "$work/bin/dotnet" <<'MOCK'
#!/bin/bash
printf '%s\n' "$PWD" "$@" > "$CALL_LOG"
exit "$MOCK_STATUS"
MOCK
cat > "$work/bin/docker" <<'MOCK'
#!/bin/bash
case "$1" in
    ps) printf '%s\n' "$MOCK_CONTAINER"; exit "$MOCK_PS_STATUS" ;;
    exec)
        if [[ "${@: -1}" == getnewaddress ]]; then
            printf '%s\r\n' "$MOCK_ADDRESS"
            exit "$MOCK_ADDRESS_STATUS"
        fi
        printf '%s\n' "$@" > "$CALL_LOG"
        exit "$MOCK_STATUS"
        ;;
    *) exit 99 ;;
esac
MOCK
chmod +x "$work/bin/dotnet" "$work/bin/docker"
cd "$work/outside"

expect_status() {
    local expected=$1 actual=0
    shift
    "$@" || actual=$?
    if [[ "$actual" != "$expected" ]]; then
        printf 'Expected exit %s, got %s: %s\n' "$expected" "$actual" "$*" >&2
        exit 1
    fi
}

bash "$project/build.sh"
printf '%s\n' "$project" publish --no-cache -o BTCPayServer/bin/Release/publish/ -c Release BTCPayServer/BTCPayServer.csproj > "$work/expected"
diff -u "$work/expected" "$CALL_LOG"
MOCK_STATUS=42 expect_status 42 bash "$project/build.sh"

bash "$project/run.sh" --example 'two words' '' '*'
printf '%s\n' "$project/BTCPayServer/bin/Release/publish" BTCPayServer.dll --example 'two words' '' '*' > "$work/expected"
diff -u "$work/expected" "$CALL_LOG"
MOCK_STATUS=42 expect_status 42 bash "$project/run.sh"
rm -rf "$project/BTCPayServer/bin/Release/publish" "$CALL_LOG"
expect_status 1 bash "$project/run.sh" 2>/dev/null
[[ ! -e "$CALL_LOG" ]]

bash "$project/docker-bitcoin-generate.sh" 3
printf '%s\n' exec container123 bitcoin-cli -datadir=/data generatetoaddress 3 bcrt1testaddress > "$work/expected"
diff -u "$work/expected" "$CALL_LOG"
MOCK_STATUS=42 expect_status 42 bash "$project/docker-bitcoin-generate.sh" 3
rm -f "$CALL_LOG"
MOCK_CONTAINER='' expect_status 1 bash "$project/docker-bitcoin-generate.sh" 3 2>/dev/null
MOCK_CONTAINER=$'one\ntwo' expect_status 1 bash "$project/docker-bitcoin-generate.sh" 3 2>/dev/null
MOCK_PS_STATUS=17 expect_status 17 bash "$project/docker-bitcoin-generate.sh" 3
MOCK_ADDRESS='' expect_status 1 bash "$project/docker-bitcoin-generate.sh" 3 2>/dev/null
MOCK_ADDRESS_STATUS=23 expect_status 23 bash "$project/docker-bitcoin-generate.sh" 3
[[ ! -e "$CALL_LOG" ]]
printf 'All developer shell script regression checks passed.\n'
