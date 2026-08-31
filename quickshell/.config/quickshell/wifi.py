#!/usr/bin/env python3

import subprocess
import re
import json
import time


IFACE = "wlan0"
DEVICE = "/net/connman/iwd/0/4"


def clean_ansi(text):
    return re.sub(
        r'\x1B(?:[@-Z\\-_]|\[[0-?]*[ -/]*[@-~])',
        '',
        text
    )


def get_networks():

    result = subprocess.run(
        [
            "iwctl",
            "station",
            IFACE,
            "get-networks"
        ],
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        text=True
    )

    output = clean_ansi(result.stdout)

    networks = []

    for raw_line in output.splitlines():

        line = raw_line.strip()

        if not line:
            continue

        if " psk " not in line:
            continue

        if "****" not in line:
            continue

        connected = False

        if line.startswith(">"):
            connected = True
            line = line[1:].strip()

        parts = re.split(r"\s+", line)

        if len(parts) < 3:
            continue

        if parts[-2] != "psk":
            continue

        name = " ".join(parts[:-2]).strip()

        if not name:
            continue

        networks.append({
            "name": name,
            "connected": connected,
            "security": "psk"
        })

    return networks


def get_signal_data():

    result = subprocess.run(
        [
            "busctl",
            "call",
            "net.connman.iwd",
            DEVICE,
            "net.connman.iwd.Station",
            "GetOrderedNetworks"
        ],
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        text=True
    )

    output = result.stdout

    signal_data = {}

    # Buscar:
    #
    # "/net/connman/iwd/0/4/54504c352e30_psk" -4100
    #
    matches = re.findall(
        r'"([^"]+)"\s+(-?\d+)',
        output
    )

    for path, value in matches:

        try:
            signal = int(value) / 100
        except ValueError:
            continue

        # Obtener SSID desde el path
        encoded = path.split("/")[-1]

        # Quitar _psk
        hex_name = encoded.rsplit("_", 1)[0]

        try:

            name = bytes.fromhex(
                hex_name
            ).decode(
                "utf-8",
                errors="replace"
            )

        except ValueError:
            continue

        signal_data[name] = signal

    return signal_data


# --------------------------------------------------
# ESCANEAR
# --------------------------------------------------

subprocess.run(
    [
        "iwctl",
        "station",
        IFACE,
        "scan"
    ],
    stdout=subprocess.DEVNULL,
    stderr=subprocess.DEVNULL
)


# --------------------------------------------------
# ESPERAR A QUE APAREZCAN REDES
# --------------------------------------------------

best = []

for _ in range(10):

    networks = get_networks()

    if len(networks) > len(best):
        best = networks

    if len(best) >= 5:
        break

    time.sleep(1)


# --------------------------------------------------
# OBTENER RSSI
# --------------------------------------------------

signal_data = get_signal_data()


# --------------------------------------------------
# COMBINAR INFORMACIÓN
# --------------------------------------------------

for network in best:

    name = network["name"]

    network["signal"] = signal_data.get(
        name,
        None
    )


# --------------------------------------------------
# RESULTADO
# --------------------------------------------------

print(
    json.dumps(
        best,
        ensure_ascii=False
    )
)
