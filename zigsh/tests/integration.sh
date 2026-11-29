#!/bin/sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
BIN="$ROOT_DIR/zig-out/bin/zigsh"
TMP_DIR=$(mktemp -d)
SHELL_PID=""
cleanup() {
  if [ -n "$SHELL_PID" ]; then
    printf 'exit 0\n' >&3 2>/dev/null || true
    exec 3>&- 2>/dev/null || true
    wait "$SHELL_PID" 2>/dev/null || true
  fi
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT HUP INT TERM

if [ ! -x "$BIN" ]; then
  echo "Execute 'zig build' no diretório zigsh antes dos testes." >&2
  exit 1
fi

# Built-ins e atualização do diretório atual.
BUILTIN_OUTPUT=$(printf 'pwd\ncd /tmp\npwd\nhelp\nexit 0\n' | "$BIN")
printf '%s\n' "$BUILTIN_OUTPUT" | grep -q '/tmp'

# stdout -> arquivo; stdin <- arquivo; pipeline.
(
  cd "$TMP_DIR"
  printf '/bin/echo "linha um" > saida.txt\n/bin/cat saida.txt | /bin/grep "linha um"\n/bin/grep "linha um" < saida.txt\nexit\n' | "$BIN" > shell.out
  grep -q 'linha um' shell.out
  test -s saida.txt
)

# stderr -> arquivo.
(
  cd "$TMP_DIR"
  printf '/bin/ls /caminho_que_nao_existe_987654 2> erros.log\n/bin/cat erros.log\nexit\n' | "$BIN" > stderr.out
  test -s erros.log
)

# Confirma que o segundo prompt aparece antes de o processo em background terminar.
cd "$TMP_DIR"
mkfifo commands.fifo
"$BIN" < commands.fifo > background.out &
SHELL_PID=$!
exec 3>commands.fifo

wait_for_prompt_count() {
  expected="$1"
  attempts=30
  while [ "$attempts" -gt 0 ]; do
    count=$(grep -oF ']> ' background.out | wc -l | tr -d ' ')
    if [ "$count" -ge "$expected" ]; then
      return 0
    fi
    sleep 0.1
    attempts=$((attempts - 1))
  done
  return 1
}

wait_for_prompt_count 1
printf '/bin/sleep 4 &\n' >&3

attempts=20
while [ "$attempts" -gt 0 ]; do
  count=$(grep -oF ']> ' background.out | wc -l | tr -d ' ')
  if grep -q 'segundo plano' background.out && [ "$count" -ge 2 ]; then
    break
  fi
  sleep 0.1
  attempts=$((attempts - 1))
done
test "$attempts" -gt 0

printf 'exit 0\n' >&3
exec 3>&-
wait "$SHELL_PID"
SHELL_PID=""

echo "Testes de integração do zigsh concluídos."
