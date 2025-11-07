#!/usr/bin/env bash

# Build for all supported platforms
# Uses zig cc for cross-compilation

set -e

# Change to script directory
cd "$(dirname "$0")"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Configuration
RUBY_SRC="hello.rb"
C_SRC="main.c"
BYTECODE_HEADER="hello_bytecode.h"
BUILD_DIR="build"

# All supported platforms
TARGETS=(
    "linux-x86_64"
    "linux-aarch64"
    "macos-x86_64"
    "macos-arm64"
    "windows-x86_64"
)

# Check prerequisites
echo -e "${BLUE}=== Building for All Platforms ===${NC}"
echo ""

if ! command -v zig &> /dev/null; then
    echo -e "${RED}Error: zig is not installed${NC}"
    echo "This script requires zig for cross-compilation."
    echo ""
    echo "Install zig:"
    echo "  macOS:   brew install zig"
    echo "  Linux:   https://ziglang.org/download/"
    exit 1
fi

if ! command -v mrbc &> /dev/null; then
    echo -e "${RED}Error: mrbc is not installed${NC}"
    echo "Please install mruby first."
    exit 1
fi

# Clean and create build directory
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Step 1: Generate bytecode once (platform-independent)
echo -e "${BLUE}Step 1: Compiling Ruby to bytecode...${NC}"
mrbc -B hello_bytecode -o "$BYTECODE_HEADER" "$RUBY_SRC"
echo -e "${GREEN}✓ Generated $BYTECODE_HEADER${NC}"
echo -e "${YELLOW}   (This bytecode works on all platforms!)${NC}"
echo ""

# Step 2: Build for each platform
echo -e "${BLUE}Step 2: Cross-compiling for each platform...${NC}"
echo ""

# Get mruby flags once
CFLAGS=$(mruby-config --cflags)
LDFLAGS=$(mruby-config --ldflags)
LIBS=$(mruby-config --libs)

SUCCESS_COUNT=0
FAIL_COUNT=0
declare -a FAILED_TARGETS

for TARGET in "${TARGETS[@]}"; do
    echo -e "${BLUE}Building for $TARGET...${NC}"

    # Map target to zig triple and output name
    case "$TARGET" in
        linux-x86_64)
            ZIG_TARGET="x86_64-linux-gnu"
            OUTPUT_NAME="hello-linux-x86_64"
            ;;
        linux-aarch64)
            ZIG_TARGET="aarch64-linux-gnu"
            OUTPUT_NAME="hello-linux-aarch64"
            ;;
        macos-x86_64)
            ZIG_TARGET="x86_64-macos"
            OUTPUT_NAME="hello-macos-x86_64"
            ;;
        macos-arm64)
            ZIG_TARGET="aarch64-macos"
            OUTPUT_NAME="hello-macos-arm64"
            ;;
        windows-x86_64)
            ZIG_TARGET="x86_64-windows-gnu"
            OUTPUT_NAME="hello-windows-x86_64.exe"
            ;;
    esac

    # Build
    if zig cc -target "$ZIG_TARGET" \
        $CFLAGS -I. \
        "$C_SRC" \
        $LDFLAGS $LIBS \
        -o "$BUILD_DIR/$OUTPUT_NAME" 2>&1 | grep -v "warning:"; then
        echo -e "${GREEN}✓ Built $OUTPUT_NAME${NC}"
        SUCCESS_COUNT=$((SUCCESS_COUNT + 1))
    else
        echo -e "${RED}✗ Failed to build $OUTPUT_NAME${NC}"
        FAIL_COUNT=$((FAIL_COUNT + 1))
        FAILED_TARGETS+=("$TARGET")
    fi
    echo ""
done

# Step 3: Summary
echo -e "${BLUE}Step 3: Build Summary${NC}"
echo ""

if [ -d "$BUILD_DIR" ] && [ "$(ls -A $BUILD_DIR)" ]; then
    echo -e "${GREEN}Successfully built $SUCCESS_COUNT/$((SUCCESS_COUNT + FAIL_COUNT)) binaries:${NC}"
    echo ""

    for binary in "$BUILD_DIR"/*; do
        if [ -f "$binary" ]; then
            SIZE=$(ls -lh "$binary" | awk '{print $5}')
            NAME=$(basename "$binary")
            TYPE=$(file "$binary" | cut -d: -f2 | xargs)
            echo -e "  ${BLUE}$NAME${NC} ($SIZE)"
            echo -e "    $TYPE"
        fi
    done
    echo ""
fi

if [ $FAIL_COUNT -gt 0 ]; then
    echo -e "${YELLOW}Failed to build:${NC}"
    for target in "${FAILED_TARGETS[@]}"; do
        echo "  - $target"
    done
    echo ""
fi

# Step 4: Verification suggestions
echo -e "${BLUE}Step 4: Testing Binaries${NC}"
echo ""
echo "Test Linux binaries with Docker:"
echo "  docker run --rm -v \$(pwd)/build:/app alpine /app/hello-linux-x86_64"
echo ""
echo "Test macOS binaries (if on macOS):"
echo "  ./build/hello-macos-arm64  # Apple Silicon"
echo "  ./build/hello-macos-x86_64 # Intel"
echo ""
echo "Test Windows binary with Wine:"
echo "  wine build/hello-windows-x86_64.exe"
echo ""

# Step 5: Distribution
echo -e "${BLUE}Step 5: Distribution${NC}"
echo ""
echo "Create release archives:"
echo "  cd build && for f in hello-*; do tar czf \"\$f.tar.gz\" \"\$f\"; done"
echo ""
echo "Or create a universal macOS binary:"
echo "  lipo -create build/hello-macos-x86_64 build/hello-macos-arm64 -output build/hello-macos-universal"
echo ""

if [ $SUCCESS_COUNT -gt 0 ]; then
    echo -e "${GREEN}Build complete! Binaries in: $BUILD_DIR/${NC}"
    exit 0
else
    echo -e "${RED}All builds failed!${NC}"
    exit 1
fi
