#!/usr/bin/env bash
# Recria os symlinks do Klippain dentro de klipper/voron.
#
# Um clone novo (ou reset --hard) de klipper-cfg nao traz esses links: eles
# estao no .gitignore. Sem eles o klippy morre no parse do printer.cfg
# ("Include file '.../config/kinematics/corexy.cfg' does not exist") e o
# moonraker cai em "No files matching include directive
# [include moonraker/base.conf]".
#
# Idempotente e silencioso quando tudo ja esta no lugar: roda como
# ExecStartPre dos units klipper.service e moonraker.service (drop-in
# system-cfg/systemd/relink.conf), entao sobrevive a re-clone, reboot e
# restart de servico sem depender de login.
set -euo pipefail

HOME="${HOME:-$(getent passwd "$(id -un)" | cut -d: -f6)}"
KLIPPAIN="${KLIPPAIN_CONFIG:-$HOME/klippain_config}"
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VORON="$REPO/klipper/voron"

for name in config macros moonraker scripts; do
    target="$KLIPPAIN/$name"
    if [ ! -d "$target" ]; then
        echo "relink: $target nao existe (Klippain instalado em outro caminho? export KLIPPAIN_CONFIG=...)" >&2
        exit 1
    fi
    if [ -L "$VORON/$name" ]; then
        [ "$(readlink -f "$VORON/$name")" = "$(readlink -f "$target")" ] && continue
    elif [ -e "$VORON/$name" ]; then
        # diretorio real no lugar do link: nao apaga nada, avisa
        echo "relink: $VORON/$name existe e nao e symlink - corrija a mao" >&2
        exit 1
    fi
    ln -sfn "$target" "$VORON/$name"
    echo "relink: $VORON/$name -> $target"
done

# shaketune.cfg aponta result_folder para ca; ele ignora pasta ausente criando,
# mas garantir aqui evita o aviso no primeiro run apos o clone.
mkdir -p "$VORON/ShakeTune_results"
