#!/bin/sh
# ZAI-001: baixa os arquivos do escopo da auditoria no SHA congelado do PR #2.
set -eu
SHA=ef2fd8f541cc8aa11072531df57bd104be38bc8e
BASE="https://raw.githubusercontent.com/Astaroth0c/MotionOs/$SHA"
HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DEST="$HERE/audit-files"
mkdir -p "$DEST"
fetch() {  # <caminho-no-repo> <nome-local>
    echo "baixando $1 -> $2"
    curl -fsSL "$BASE/$1" -o "$DEST/$2"
}
fetch scripts/build-live.sh build-live.sh
fetch scripts/verify-iso.sh verify-iso.sh
fetch scripts/build-helpers/xorriso helper-xorriso
fetch scripts/build-helpers/ia32-inject.sh ia32-inject.sh
fetch auto/config auto-config
fetch auto/build auto-build
fetch auto/clean auto-clean
fetch .github/workflows/build-live-iso.yml build-live-iso.yml

echo "OK: arquivos em $DEST"
echo
echo "=== Validacao de sintaxe (criterio 1 da Issue #6) ==="
for f in build-live.sh verify-iso.sh helper-xorriso ia32-inject.sh auto-config auto-build auto-clean; do
    bash -n "$DEST/$f" && echo "bash -n OK: $f" || echo "bash -n FALHOU: $f"
    sh -n "$DEST/$f" && echo "sh -n OK: $f" || echo "sh -n FALHOU: $f"
done
echo
echo "=== Validacao YAML (criterio 2) ==="
python3 -c "import yaml; yaml.safe_load(open('$DEST/build-live-iso.yml')); print('YAML parse OK')" 2>/dev/null \
    || echo "(instale PyYAML: pip3 install pyyaml)"
