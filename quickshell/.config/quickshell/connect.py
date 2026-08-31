#!/usr/bin/env python3

import sys
import subprocess


IFACE = "wlan0"


def main():

    if len(sys.argv) < 2:
        print("ERROR: falta el nombre de la red")
        return 1

    ssid = sys.argv[1]

    try:

        result = subprocess.run(
            [
                "iwctl",
                "station",
                IFACE,
                "connect",
                ssid
            ],
            input=None,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE
        )

        if result.returncode == 0:

            print("CONNECTED")

            return 0

        print(
            "ERROR:",
            result.stderr.strip()
            or result.stdout.strip()
        )

        return result.returncode

    except Exception as e:

        print(
            "ERROR:",
            str(e)
        )

        return 1


if __name__ == "__main__":
    sys.exit(main())
