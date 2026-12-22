#!/usr/bin/env python3
import argparse
import fcntl
import json
import os
from pathlib import Path
import re
import stat
import subprocess
import sys
import tempfile

CONFIG = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
IDLE = CONFIG / "hypr/hypridle.conf"
HUD = CONFIG / "MangoHud/MangoHud.conf"
LISTENER = re.compile(r"^[ \t]*listener\s*\{\n(?P<body>.*?)^[ \t]*\}", re.M | re.S)
DPMS = re.compile(
    r"^([ \t]*)(# mis-ajustes: )?(on-timeout\s*=\s*[^\n#]*\bdpms\b[^\n]*)$",
    re.M,
)
TIMEOUT = re.compile(r"^([ \t]*timeout\s*=\s*)([1-9][0-9]*)(?=\s*(?:#|$))", re.M)
FPS = re.compile(r"^\d{1,5}(?:\.\d{1,3})?(?:\s*,\s*\d{1,5}(?:\.\d{1,3})?)*$")


def read(path):
    return path.read_bytes().decode("utf-8")


def save(path, contents):
    target = path.resolve(strict=True)
    mode = stat.S_IMODE(target.stat().st_mode)
    with tempfile.NamedTemporaryFile(dir=target.parent, delete=False) as temp:
        pending = Path(temp.name)
        try:
            temp.write(contents.encode("utf-8"))
            temp.flush()
            os.fchmod(temp.fileno(), mode)
            os.fsync(temp.fileno())
            pending.replace(target)
        finally:
            pending.unlink(missing_ok=True)


def display_rule(contents):
    rules = []
    for block in LISTENER.finditer(contents):
        actions = list(DPMS.finditer(block["body"]))
        timeouts = list(TIMEOUT.finditer(block["body"]))
        if len(actions) == len(timeouts) == 1:
            rules.append((block, actions[0], timeouts[0]))
    if len(rules) != 1:
        raise ValueError("No se encontró una regla de apagado de pantalla única en hypridle.conf.")
    return rules[0]


def restart_idle():
    for action in ("restart", "is-active"):
        subprocess.run(
            ["systemctl", "--user", action, "hypridle.service"],
            check=True, capture_output=True, text=True, timeout=10,
        )


def set_display(seconds):
    contents = read(IDLE)
    block, action, timeout = display_rule(contents)
    body = block["body"]
    if seconds:
        body = body[:timeout.start(2)] + str(seconds) + body[timeout.end(2):]
    body = DPMS.sub(lambda match: match[1] + ("" if seconds else "# mis-ajustes: ") + match[3], body)
    updated = contents[:block.start("body")] + body + contents[block.end("body"):]
    updated = re.sub(
        r"^# Apaga las pantallas tras \d+ minutos y suspende tras 30 minutos de inactividad\.$",
        "# Reglas de apagado de pantalla y suspensión por inactividad.", updated, flags=re.M,
    )
    if updated == contents:
        return
    save(IDLE, updated)
    try:
        restart_idle()
    except (OSError, subprocess.SubprocessError):
        save(IDLE, contents)
        try:
            restart_idle()
        except (OSError, subprocess.SubprocessError):
            raise ValueError("Se restauró hypridle.conf, pero hypridle no pudo iniciarse.") from None
        raise ValueError("No se pudo aplicar el tiempo de apagado. Se restauró el valor anterior.") from None


def hud_values(contents):
    options = {}
    for line in contents.splitlines():
        setting = line.split("#", 1)[0].strip()
        if setting:
            key, separator, value = setting.partition("=")
            options[key.strip()] = value.strip() if separator else "1"
    return options


def set_hud(key, value):
    contents = read(HUD)
    pattern = re.compile(r"^([ \t]*)" + key + r"(?:[ \t]*=[ \t]*[^#\r\n]*?)?([ \t]*(?:#[^\r\n]*)?)(\r?\n|$)", re.M)
    line = key if key == "no_display" and value == "1" else f"{key}={value}"
    if pattern.search(contents):
        updated = pattern.sub(lambda match: match[1] + line + match[2] + match[3], contents)
    else:
        updated = contents + ("" if not contents or contents.endswith("\n") else "\n") + line + "\n"
    if updated != contents:
        save(HUD, updated)


def status():
    result = {}
    try:
        _, action, timeout = display_rule(read(IDLE))
        result["displaySeconds"] = 0 if action[2] else int(timeout[2])
    except (OSError, ValueError, UnicodeError) as error:
        result["displayError"] = str(error)
    try:
        options = hud_values(read(HUD))
        result.update(
            hudVisible=int(options.get("no_display", "0")) == 0,
            fpsLimits=options.get("fps_limit", "0"),
            hudShortcut=options.get("toggle_hud", "Shift_R+F12"),
            fpsShortcut=options.get("toggle_fps_limit", "Shift_L+F1"),
        )
    except (OSError, ValueError, UnicodeError) as error:
        result["hudError"] = str(error)
    return result


def main():
    parser = argparse.ArgumentParser()
    commands = parser.add_subparsers(dest="action", required=True)
    commands.add_parser("read")
    commands.add_parser("display").add_argument("seconds", type=int, choices=(0, 300, 600, 900, 1200, 1800, 3600))
    commands.add_parser("hud").add_argument("visible", choices=("0", "1"))
    commands.add_parser("fps").add_argument("limits")
    args = parser.parse_args()

    if args.action == "read":
        print(json.dumps(status()))
        return

    with (Path(os.environ["XDG_RUNTIME_DIR"]) / "quickshell-personal-settings.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if args.action == "display":
            set_display(args.seconds)
        elif args.action == "hud":
            set_hud("no_display", "0" if args.visible == "1" else "1")
        else:
            limits = args.limits.strip()
            if not FPS.fullmatch(limits):
                raise ValueError("Escribe los límites de FPS separados por comas. Usa 0 para jugar sin límite.")
            set_hud("fps_limit", ",".join(value.strip() for value in limits.split(",")))
        print(json.dumps(status()))


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError) as error:
        sys.exit(str(error))
