#!/bin/sh
set -eu

# The device test script intentionally refuses to run outside Alpine and
# requires an explicit opt-in. Load/unload the module manually in the VM.
if [ ! -f /etc/alpine-release ]; then
  echo "Refusing to test: this script must run inside the Alpine Linux VM." >&2
  exit 2
fi
if [ "${ZIGCALC_TEST_VM:-}" != "1" ]; then
  echo "Set ZIGCALC_TEST_VM=1 only after taking a VM snapshot." >&2
  exit 2
fi

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
CLIENT="$ROOT_DIR/client/zig-out/bin/zigcalc"
DEVICE="/dev/zigcalc"
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT HUP INT TERM

if [ ! -x "$CLIENT" ]; then
  echo "Client not found. Run 'cd client && zig build' first." >&2
  exit 1
fi
if [ ! -c "$DEVICE" ]; then
  echo "$DEVICE is not a character device. Build/load the module in this VM first." >&2
  exit 1
fi

expect_result() {
  expected="$1"
  shift
  output=$("$CLIENT" "$@" 2>&1) || {
    echo "Unexpected failure for: $*" >&2
    echo "$output" >&2
    return 1
  }
  printf '%s\n' "$output" | grep -F "Resultado: $expected" >/dev/null || {
    echo "Unexpected output for: $*" >&2
    echo "$output" >&2
    return 1
  }
}

expect_error() {
  expected="$1"
  shift
  set +e
  output=$("$CLIENT" "$@" 2>&1)
  status=$?
  set -e
  if [ "$status" -eq 0 ]; then
    echo "Expected an error for: $*" >&2
    return 1
  fi
  printf '%s\n' "$output" | grep -F "$expected" >/dev/null || {
    echo "Expected error '$expected' for: $*" >&2
    echo "$output" >&2
    return 1
  }
}

expect_result 30 soma 10 20
expect_result 35 sub 50 15
expect_result 56 mult 7 8
expect_result 25 div 100 4
expect_result -3 div -10 3

expect_error "divisão por zero" div 10 0
expect_error "overflow aritmético" soma 2147483647 1
expect_error "overflow aritmético" sub -2147483648 1
expect_error "overflow aritmético" mult 2147483647 2
expect_error "overflow aritmético" div -2147483648 -1
expect_error "Operação desconhecida" unknown 1 2

# Exercise concurrent independent callers against the same device.
pids=""
i=1
while [ "$i" -le 8 ]; do
  "$CLIENT" soma "$i" "$i" >"$TMP_DIR/job-$i.log" 2>&1 &
  pids="$pids $!"
  i=$((i + 1))
done
for pid in $pids; do
  wait "$pid"
done

i=1
while [ "$i" -le 8 ]; do
  expected=$((i * 2))
  grep -F "Resultado: $expected" "$TMP_DIR/job-$i.log" >/dev/null
  i=$((i + 1))
done

echo "zigcalc ioctl integration tests passed."
