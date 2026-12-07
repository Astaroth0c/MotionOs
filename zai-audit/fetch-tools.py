#!/usr/bin/env python3
"""ZAI-001: baixa .debs do trixie (main, amd64) e extrai num prefixo local.
Nao instala nada no sistema (nao exige root). Uso: python3 fetch-tools.py <pkg>...
"""
import gzip
import os
import subprocess
import sys
import urllib.request

BASE = "https://deb.debian.org/debian"
INDEX = f"{BASE}/dists/trixie/main/binary-amd64/Packages.gz"
HERE = os.path.dirname(os.path.abspath(__file__))
DEBS = os.path.join(HERE, "debs")
PREFIX = os.path.join(HERE, "prefix")


def load_index():
    print(f"baixando indice {INDEX} ...")
    with urllib.request.urlopen(INDEX, timeout=120) as r:
        raw = gzip.decompress(r.read()).decode("utf-8", "replace")
    pkgs = {}
    for block in raw.split("\n\n"):
        name = fname = None
        for line in block.splitlines():
            if line.startswith("Package: "):
                name = line[9:].strip()
            elif line.startswith("Filename: "):
                fname = line[10:].strip()
        if name and fname:
            pkgs.setdefault(name, fname)
    return pkgs


def main():
    wanted = sys.argv[1:]
    os.makedirs(DEBS, exist_ok=True)
    os.makedirs(PREFIX, exist_ok=True)
    idx = load_index()
    print(f"indice carregado: {len(idx)} pacotes")
    missing, ok = [], 0
    for p in wanted:
        fname = idx.get(p)
        if not fname:
            missing.append(p)
            continue
        out = os.path.join(DEBS, os.path.basename(fname))
        if not os.path.exists(out):
            url = f"{BASE}/{fname}"
            print(f"  baixando {p}: {os.path.basename(fname)}")
            with urllib.request.urlopen(url, timeout=300) as r, open(out, "wb") as f:
                f.write(r.read())
        subprocess.run(["dpkg-deb", "-x", out, PREFIX], check=True)
        ok += 1
    print(f"extraidos: {ok}/{len(wanted)} em {PREFIX}")
    if missing:
        print("NAO ENCONTRADOS:", ", ".join(missing))
        sys.exit(2)


if __name__ == "__main__":
    main()
