#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
swiftc -O main.swift -o CpfHostMac -framework AppKit -framework WebKit
echo "EXE $(pwd)/CpfHostMac"
