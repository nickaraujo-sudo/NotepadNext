#!/bin/bash
# Compila o NotepadNext e o voicelab NESTE Mac, monta o NotepadNext-mac.zip
# e (opcional) publica na release "mac-latest" do GitHub.
#
# Uso, de dentro do repositório:
#   ./scripts/empacotar-mac.sh            # só gera o zip em dist/
#   ./scripts/empacotar-mac.sh --publicar # gera e publica (precisa do gh: brew install gh; gh auth login)
set -euo pipefail

REPO="nickaraujo-sudo/NotepadNext"
TAG="mac-latest"
PKG="NotepadNext-mac"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

PUBLICAR=0
[ "${1:-}" = "--publicar" ] && PUBLICAR=1

# Garante que o zip corresponde a um commit que está no GitHub
if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  echo "Há alterações não enviadas ao Git. Faça commit/push antes de empacotar." >&2
  exit 1
fi
SHA="$(git rev-parse --short HEAD)"

# Qt: usa o do Homebrew se não houver outro no PATH
if ! command -v macdeployqt >/dev/null; then
  if command -v brew >/dev/null && [ -d "$(brew --prefix qt 2>/dev/null)/bin" ]; then
    export PATH="$(brew --prefix qt)/bin:$PATH"
  fi
fi
command -v macdeployqt >/dev/null || { echo "macdeployqt não encontrado (Qt 6). Instale com: brew install qt" >&2; exit 1; }
command -v cmake >/dev/null || { echo "cmake não encontrado. Instale com: brew install cmake ninja" >&2; exit 1; }
GEN=(); command -v ninja >/dev/null && GEN=(-G Ninja)

echo "==> Compilando o app (commit $SHA)…"
BUILD="$ROOT/build-release"
cmake -S . -B "$BUILD" "${GEN[@]}" -DCMAKE_BUILD_TYPE=Release -DAPP_DISTRIBUTION=zip
cmake --build "$BUILD" --parallel
rm -rf "$BUILD/install"
cmake --build "$BUILD" --target install_local
APP="$BUILD/install/NotepadNext.app"
macdeployqt "$APP"
QT_TR="$(qtpaths6 --query QT_INSTALL_TRANSLATIONS 2>/dev/null || qtpaths --query QT_INSTALL_TRANSLATIONS 2>/dev/null || true)"
if [ -n "$QT_TR" ] && [ -f "$QT_TR/qtbase_pt_BR.qm" ]; then
  mkdir -p "$APP/Contents/translations"
  cp "$QT_TR/qtbase_pt_BR.qm" "$APP/Contents/translations/"
fi
codesign --force --deep --sign - "$APP"

echo "==> Compilando o voicelab…"
( cd tools/voicelab && swift build -c release )

echo "==> Montando o zip…"
DIST="$ROOT/dist"
rm -rf "$DIST"; mkdir -p "$DIST/$PKG"
ditto "$APP" "$DIST/$PKG/NotepadNext.app"
cp tools/voicelab/.build/release/voicelab "$DIST/$PKG/voicelab"
cp scripts/instalar-mac.sh "$DIST/$PKG/instalar.sh"
cp INSTALAR.md "$DIST/$PKG/LEIA-ME.md"
chmod +x "$DIST/$PKG/instalar.sh" "$DIST/$PKG/voicelab"
echo "$SHA" > "$DIST/$PKG/VERSAO.txt"
( cd "$DIST" && ditto -c -k --sequesterRsrc --keepParent "$PKG" "$PKG.zip" )
echo "Zip pronto: $DIST/$PKG.zip"

if [ "$PUBLICAR" = 1 ]; then
  command -v gh >/dev/null || { echo "Para publicar: brew install gh && gh auth login" >&2; exit 1; }
  echo "==> Publicando na release $TAG…"
  gh release delete "$TAG" --repo "$REPO" --cleanup-tag --yes 2>/dev/null || true
  gh release create "$TAG" "$DIST/$PKG.zip" --repo "$REPO" \
    --target "$(git rev-parse HEAD)" \
    --title "NotepadNext para Mac ($SHA)" \
    --notes "Compilado no Mac do commit $(git rev-parse HEAD) em $(date +%Y-%m-%d). Para instalar, veja INSTALAR.md."
  echo "Publicado: https://github.com/$REPO/releases/tag/$TAG"
fi
