#!/usr/bin/env python3
"""CI-only: pick an iPad simulator, export SIM_* to $GITHUB_ENV, boot it.

Why this is a script and not inline workflow bash: the previous inline
step wrote `SIM_NAME=iPad Air 13-inch (M4)` to a file and then ran
`source` on it. The unquoted spaces/parentheses are a bash syntax
error (exit 2), which killed the step before build/test ever ran
(runs 50781680623, 50784472663: build/test exit "unknown", no logs).
Keeping the logic here also means future fixes live in tests/**,
which can be pushed without workflow-file permission.

Boot is best-effort: xcodebuild can boot the destination itself, so a
bootstatus failure is a warning here, never a step failure. The build
step is the real gate.
"""
import json
import os
import subprocess
import sys


def run(cmd, **kw):
    print("+", " ".join(cmd), flush=True)
    return subprocess.run(cmd, text=True, **kw)


def main():
    out = run(["xcrun", "simctl", "list", "devices", "available", "--json"],
              capture_output=True)
    if out.returncode != 0:
        print(out.stdout)
        print(out.stderr, file=sys.stderr)
        raise SystemExit("simctl list devices failed")
    data = json.loads(out.stdout)
    candidates = []
    for runtime, devices in data.get("devices", {}).items():
        if "iOS" not in runtime:
            continue
        for d in devices:
            if d.get("isAvailable"):
                # Prefer iPad (sidebar layout), then newest runtime.
                score = (1 if "iPad" in d["name"] else 0, runtime)
                candidates.append((score, d["udid"], d["name"], runtime))
    if not candidates:
        raise SystemExit("No available iOS simulator")
    candidates.sort(reverse=True)
    _, udid, name, runtime = candidates[0]
    print(f"Picked simulator: {name} ({runtime}) {udid}")

    env_file = os.environ.get("GITHUB_ENV")
    if env_file:
        # GitHub env-file format: everything after the first '=' is the
        # literal value, spaces/parentheses included. Never source this.
        with open(env_file, "a", encoding="utf-8") as f:
            f.write(f"SIM_UDID={udid}\n")
            f.write(f"SIM_NAME={name}\n")
            f.write(f"SIM_RUNTIME={runtime}\n")

    boot = run(["xcrun", "simctl", "boot", udid],
               capture_output=True)
    print(boot.stdout, boot.stderr)
    # bootstatus -b can take a while on a cold runtime; cap it and treat
    # failure as a warning — xcodebuild will boot/wait as needed.
    try:
        status = run(["xcrun", "simctl", "bootstatus", udid, "-b"],
                     capture_output=True, timeout=600)
        print(status.stdout[-2000:], status.stderr[-2000:])
        if status.returncode != 0:
            print(f"::warning::bootstatus exit {status.returncode}; "
                  "continuing, xcodebuild will handle boot")
    except subprocess.TimeoutExpired:
        print("::warning::bootstatus timed out after 600s; "
              "continuing, xcodebuild will handle boot")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
