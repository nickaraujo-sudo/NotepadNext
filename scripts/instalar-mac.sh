#!/bin/bash
# Instala o NotepadNext (e o voicelab, usado pelo Meeting Assistant) num Mac com Apple Silicon.
#
# Dois jeitos de usar:
#   1. De dentro da pasta do zip:   ./instalar.sh
#   2. Direto da internet:          curl -fsSL https://raw.githubusercontent.com/nickaraujo-sudo/NotepadNext/notepadnext-v0.3/scripts/instalar-mac.sh | bash
set -euo pipefail

REPO="nickaraujo-sudo/NotepadNext"
TAG="mac-latest"
ZIP_URL="https://github.com/$REPO/releases/download/$TAG/NotepadNext-mac.zip"

if [ "$(uname -m)" != "arm64" ]; then
  echo "Este instalador é para Mac com Apple Silicon (M1 ou mais novo)." >&2
  exit 1
fi

# Onde está o pacote? Ao lado do script, ou baixa a última versão.
SRC=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  [ -d "$HERE/NotepadNext.app" ] && SRC="$HERE"
fi
if [ -z "$SRC" ]; then
  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT
  echo "Baixando a última versão…"
  curl -fL --progress-bar "$ZIP_URL" -o "$TMP/NotepadNext-mac.zip"
  ditto -x -k "$TMP/NotepadNext-mac.zip" "$TMP"
  SRC="$TMP/NotepadNext-mac"
fi

# 1. App
if pgrep -x NotepadNext >/dev/null; then
  echo "Fechando o NotepadNext aberto…"
  osascript -e 'quit app "NotepadNext"' || true
  sleep 2
fi
echo "Instalando NotepadNext.app em /Applications…"
rm -rf /Applications/NotepadNext.app
ditto "$SRC/NotepadNext.app" /Applications/NotepadNext.app
xattr -dr com.apple.quarantine /Applications/NotepadNext.app 2>/dev/null || true

# 2. voicelab (o Meeting Assistant procura em /opt/homebrew/bin e /usr/local/bin)
if [ -f "$SRC/voicelab" ]; then
  if [ -d /opt/homebrew/bin ] && [ -w /opt/homebrew/bin ]; then
    DEST=/opt/homebrew/bin
    cp "$SRC/voicelab" "$DEST/voicelab"
  else
    DEST=/usr/local/bin
    echo "Instalando voicelab em $DEST (pode pedir a senha do Mac)…"
    sudo mkdir -p "$DEST"
    sudo cp "$SRC/voicelab" "$DEST/voicelab"
  fi
  chmod +x "$DEST/voicelab" 2>/dev/null || sudo chmod +x "$DEST/voicelab"
  xattr -d com.apple.quarantine "$DEST/voicelab" 2>/dev/null || true
  echo "voicelab instalado em $DEST/voicelab"
fi

[ -f "$SRC/VERSAO.txt" ] && echo "Versão (commit): $(cat "$SRC/VERSAO.txt")"
echo "Pronto. Abrindo o NotepadNext…"
open /Applications/NotepadNext.app
