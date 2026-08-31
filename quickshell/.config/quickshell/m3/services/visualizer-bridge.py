#!/usr/bin/env python3
"""Lee la salida raw de cava y emite un único valor escalar (media) por tick.

Quickshell no parsea bytes binarios fácilmente, así que condensamos el frame
raw (N barras int16 LE) a un número en una línea. El visualizador QML lo
reinterpreta como alturas pseudo-aleatorias pero proporcionales a la señal.
"""
import struct
import subprocess
import sys

BARS = 20
cava = subprocess.Popen(
    ["cava", "-p", sys.argv[1] if len(sys.argv) > 1 else "/home/walo/.config/cava/config"],
    stdout=subprocess.PIPE,
    stderr=subprocess.DEVNULL,
)

while True:
    raw = cava.stdout.read(BARS * 2)
    if not raw or len(raw) < BARS * 2:
        break
    vals = struct.unpack("<%dh" % BARS, raw[: BARS * 2])
    # media como proxy de intensidad (0..32767 normalmente)
    mean = sum(max(0, v) for v in vals) / BARS
    print(int(mean))
    sys.stdout.flush()
