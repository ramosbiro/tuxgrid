#!/usr/bin/bash
# Compila o mouse/dedo de teste num conteiner do Fedora
cd "$(dirname "$0")"
docker run --rm --security-opt label=disable -v "$PWD:/t" "${IMAGEM:-fedora:45}" sh -c 'cd /tmp; dnf -q -y install gcc wayland-devel plasma-wayland-protocols-devel >/dev/null 2>&1; X=/usr/share/plasma-wayland-protocols/fake-input.xml
wayland-scanner client-header $X fake.h && wayland-scanner private-code $X fake.c && gcc -I. /t/mouse.c fake.c -lwayland-client -lm -o /t/mouse && chown '"$(id -u):$(id -g)"' /t/mouse'
