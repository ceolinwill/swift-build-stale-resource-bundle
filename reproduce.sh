#!/bin/bash
# Usage: ./reproduce.sh [jobs] [rounds]
# Each round starts from an up-to-date build, adds one resource, and runs `swift build --build-tests`
# once. It then looks for the new file in the resource bundle and in the test bundle's copy of it.
set -euo pipefail

jobs=${1:-1}
rounds=${2:-5}
cd "$(dirname "$0")"

work=work/jobs-$jobs
rm -rf "$work"
mkdir -p "$work"
cp -R Package.swift Sources Tests "$work"
cd "$work"

build() {
  swift build --build-tests -j "$jobs" > build.log 2>&1 || { cat build.log; exit 1; }
}

swift --version 2>&1 | head -1
build
bundle=Pkg_Lib.bundle/Contents/Resources
products=.build/out/Products/Debug
missed=0

for round in $(seq 1 "$rounds"); do
  # Nothing changed: these let the build settle. Without them the bug stays hidden, because the
  # previous build's signing still looks like a change.
  build
  build

  file=added-$round.json
  echo '{}' > "Sources/Lib/$file"
  sed -i '' "s|^            .copy(\"a.json\"),|&\n            .copy(\"$file\"),|" Package.swift
  build

  built=missing
  copied=missing
  [[ -f "$products/$bundle/$file" ]] && built=present
  [[ -f "$products/LibTests.xctest/Contents/Resources/$bundle/$file" ]] && copied=present
  [[ $copied == present ]] || missed=$((missed + 1))
  echo "$file: Pkg_Lib.bundle $built, LibTests.xctest/.../Pkg_Lib.bundle $copied"
done

echo "$missed of $rounds builds left the test bundle stale (jobs: $jobs)"
[[ $missed == 0 ]]
