#!/bin/sh
# Fetch JVM Clojure oracle jars into harness/lib/.
# Pinned coordinates (Clojure 1.13.0-alpha11 declares spec.alpha 0.6.249 and
# core.specs.alpha 0.6.148-alpha12 in its POM), verified against pinned
# SHA-256 hashes.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
LIB="$ROOT/harness/lib"
mkdir -p "$LIB"
BASE=https://repo1.maven.org/maven2/org/clojure
if command -v sha256sum >/dev/null 2>&1; then
  SHA256="sha256sum"
elif command -v shasum >/dev/null 2>&1; then
  SHA256="shasum -a 256"
else
  echo "need sha256sum or shasum" >&2
  exit 1
fi
verify() {
  jar="$1"; want="$2"
  got=$($SHA256 "$LIB/$jar" | awk '{print $1}')
  if [ "$got" != "$want" ]; then
    echo "checksum mismatch: $jar (want $want, got $got)" >&2
    rm -f "$LIB/$jar"
    exit 1
  fi
}
fetch() {
  artifact="$1"; version="$2"; want="$3"
  jar="$artifact-$version.jar"
  url="$BASE/$artifact/$version/$jar"
  if [ -f "$LIB/$jar" ]; then
    echo "cached: $jar"
  else
    echo "fetch: $url"
    curl -fsSL --retry 3 -o "$LIB/$jar" "$url"
  fi
  verify "$jar" "$want"
}
fetch clojure 1.13.0-alpha11 8fa6f204adc5b218c76754c0ebeabf3d5de5b8ea267da999444917a86339780e
fetch spec.alpha 0.6.249 022d864baa5d943c19ed9d5858f1909a66029ccaf88396e391a5236f6e5c5364
fetch core.specs.alpha 0.6.148-alpha12 1e26bf7519663e936ee2d5ca9acda918b35fb3350251d577bb7761c8d3815ea5
ls -la "$LIB"
