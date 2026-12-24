#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT
xcrun swiftc ListBatch/Listing.swift Tests/ModelChecks.swift -o "$build_dir/ModelChecks"
"$build_dir/ModelChecks"
