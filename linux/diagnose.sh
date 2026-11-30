#!/usr/bin/env bash
# Diagnostico somente de leitura para ADB/Fastboot.
set -u

REPORT_PATH="${1:-}"
TMP_REPORT="$(mktemp)"
trap 'rm -f "$TMP_REPORT"' EXIT

log() {
  printf '%s\n' "$1" | tee -a "$TMP_REPORT"
}
warn() { printf '[AVISO] %s\n' "$1" >&2; }
fail() { printf '[ERRO] %s\n' "$1" >&2; }

log "=== Diagnostico Redmi 13C / ADB-Fastboot ==="
log "Data: $(date '+%Y-%m-%d %H:%M:%S %z')"
log "Sistema: $(uname -a)"

if command -v adb >/dev/null 2>&1; then
  log "ADB: $(command -v adb)"
  log "ADB version:"
  adb version 2>&1 | tee -a "$TMP_REPORT"
  log "--- adb devices -l ---"
  adb devices -l 2>&1 | tee -a "$TMP_REPORT"
  rc=${PIPESTATUS[0]}
  (( rc == 0 )) || warn "ADB retornou codigo $rc."
else
  fail "adb nao encontrado no PATH. Instale Android SDK Platform-Tools."
fi

if command -v fastboot >/dev/null 2>&1; then
  log "Fastboot: $(command -v fastboot)"
  log "Fastboot version:"
  fastboot --version 2>&1 | tee -a "$TMP_REPORT"
  log "--- fastboot devices ---"
  FB_OUTPUT="$(fastboot devices 2>&1)"
  printf '%s\n' "$FB_OUTPUT" | tee -a "$TMP_REPORT"

  if printf '%s\n' "$FB_OUTPUT" | grep -Eq '^[^[:space:]]+[[:space:]]+fastboot$'; then
    log "--- fastboot getvar product (somente leitura) ---"
    fastboot getvar product 2>&1 | tee -a "$TMP_REPORT"
    log "--- fastboot getvar unlocked (somente leitura) ---"
    fastboot getvar unlocked 2>&1 | tee -a "$TMP_REPORT"
  else
    warn "Nenhum dispositivo Fastboot detectado. Verifique modo, cabo e permissao USB/udev."
  fi
else
  fail "fastboot nao encontrado no PATH. Instale Android SDK Platform-Tools."
fi

log "=== Fim: nenhum comando de gravacao foi executado. ==="

if [[ -n "$REPORT_PATH" ]]; then
  if cp "$TMP_REPORT" "$REPORT_PATH"; then
    printf '[INFO] Relatorio salvo em: %s\n' "$REPORT_PATH"
    warn "Revise e remova serial/identificadores antes de compartilhar."
  else
    fail "Nao foi possivel salvar o relatorio em: $REPORT_PATH"
    exit 1
  fi
fi
