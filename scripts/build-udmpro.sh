#!/bin/sh
# Build a fully-static aarch64/musl darkstat binary for the UDM Pro.
#
# This runs *inside* an arm64 alpine container (see the justfile
# `build-udmpro` recipe). The repo is mounted read-only at /src; all
# build artifacts stay in /build so the host source tree is untouched.
#
# Output: /out/darkstat-udmpro-aarch64  (stripped, statically linked)
set -eu

SRC=/src
BUILD=/build
OUT=/out

echo ">> Installing build dependencies (musl toolchain, zlib, libpcap)"
apk add --no-cache \
	build-base \
	autoconf \
	zlib-dev \
	zlib-static \
	libpcap-dev >/dev/null

echo ">> Copying source into isolated build dir"
mkdir -p "$BUILD"
cp -a "$SRC"/. "$BUILD"/
cd "$BUILD"

echo ">> Generating configure script"
# darkstat ships a hand-written Makefile.in (not automake), so plain
# autoconf/autoheader is enough -- no aclocal/automake needed.
autoheader
autoconf

echo ">> Configuring for static aarch64/musl build"
# -static linking; darkstat needs libpcap and zlib. On Alpine, libz.a
# lives in /lib and libpcap.a in /usr/lib, both found via -l flags.
./configure \
	--disable-debug \
	CFLAGS="-O2 -static" \
	LDFLAGS="-static" \
	LIBS="-lpcap -lz"

echo ">> Building"
make

echo ">> Stripping and exporting binary"
strip darkstat
mkdir -p "$OUT"
cp darkstat "$OUT/darkstat-udmpro-aarch64"

echo ">> Done. Binary details:"
file "$OUT/darkstat-udmpro-aarch64"
