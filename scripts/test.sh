#!/usr/bin/env bash
# Compiles the detector out of Sources/main.swift together with Tests/DetectorTests.swift and runs it.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
source scripts/sdk.sh
# Everything before the event-tap section is free of app start-up code.
sed '/^\/\/ MARK: - Keyboard event tap/,$d' Sources/main.swift > build/Detector.swift
cp Tests/DetectorTests.swift build/main.swift
swiftc -swift-version 5 -sdk "$SDKROOT" build/Detector.swift build/main.swift -o build/detector-tests
./build/detector-tests
