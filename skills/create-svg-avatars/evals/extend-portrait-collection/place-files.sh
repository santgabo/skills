#!/usr/bin/env bash
set -eu

assets="$(dirname "$0")/../../assets"
cp "$assets/09-frida.svg" "$assets/29-amelia-earhart.svg" .
