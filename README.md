# klipper-cfg
Configuration for Klipper (Voron 2.4, host `voronpi`)

`klipper/voron/` e o diretorio de config do Klipper (`~/printer_data/config`
aponta para ele). Quatro entradas sao symlinks para o Klippain, criados por
`relink.sh` e ignorados pelo git (`config`, `macros`, `moonraker`, `scripts`).

Depois de um clone novo / `reset --hard` nesta maquina, rode:

    ./relink.sh

Sem isso o klippy nao inicia (`config/kinematics/corexy.cfg` nao existe) e o
moonraker nao sobe (`[include moonraker/base.conf]`). O `relink.sh` tambem roda
como `ExecStartPre` dos units klipper e moonraker (drop-in em
`system-cfg/systemd/relink.conf`), entao um re-clone seguido de restart dos
servicos se conserta sozinho.
