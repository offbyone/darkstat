# darkstat build tasks
# vim:set ft=make:

# Alpine version pinned for reproducible musl/libpcap/zlib versions.
alpine_image := "alpine:3.20"

# Show available recipes.
default:
    @just --list

# Cross-compile a fully-static aarch64/musl darkstat binary for the UDM Pro.
# Runs natively on arm64 hosts (no QEMU); output lands in ./dist/.
build-udmpro:
    #!/usr/bin/env sh
    set -eu
    mkdir -p dist
    docker run --rm --platform linux/arm64 \
        -v "$(pwd):/src:ro" \
        -v "$(pwd)/dist:/out" \
        -w /src \
        {{alpine_image}} \
        sh /src/scripts/build-udmpro.sh
    echo
    echo "Built: dist/darkstat-udmpro-aarch64"
    echo "Copy to the router with, e.g.:"
    echo "    scp dist/darkstat-udmpro-aarch64 root@UDMPRO:/tmp/darkstat"

# Remove build output.
clean-dist:
    rm -rf dist
