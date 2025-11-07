#!/usr/bin/env bash

# Zig-based cross-compilation script
# Uses zig cc for seamless cross-compilation to multiple platforms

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
MRUBY_SOURCE_DIR="mruby-source"

# Parse target
TARGET="${1:-linux-x86_64}"

show_help() {
    echo "Usage: ./build-zig.sh [target]"
    echo ""
    echo "Targets:"
    echo "  linux-x86_64     - Linux 64-bit Intel/AMD"
    echo "  linux-aarch64    - Linux 64-bit ARM"
    echo "  macos-x86_64     - macOS Intel"
    echo "  macos-arm64      - macOS Apple Silicon"
    echo "  windows-x86_64   - Windows 64-bit"
    echo ""
    echo "Examples:"
    echo "  ./build-zig.sh linux-x86_64"
    echo "  ./build-zig.sh windows-x86_64"
}

if [[ "$1" == "help" || "$1" == "--help" || "$1" == "-h" ]]; then
    show_help
    exit 0
fi

# Check if zig is installed
if ! command -v zig &> /dev/null; then
    echo -e "${RED}Error: zig is not installed${NC}"
    echo ""
    echo "Install zig:"
    echo "  macOS:   brew install zig"
    echo "  Linux:   Download from https://ziglang.org/download/"
    echo "  Windows: Download from https://ziglang.org/download/"
    exit 1
fi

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
    *)
        echo -e "${RED}Error: Unknown target '$TARGET'${NC}"
        show_help
        exit 1
        ;;
esac

# Create build directory
mkdir -p "$BUILD_DIR"

echo -e "${BLUE}=== Cross-compiling for $TARGET using Zig ===${NC}"
echo ""

# Step 1: Generate bytecode
echo -e "${BLUE}Step 1: Compiling Ruby to bytecode...${NC}"
mrbc -B hello_bytecode -o "$BYTECODE_HEADER" "$RUBY_SRC"
echo -e "${GREEN}✓ Generated $BYTECODE_HEADER${NC}"
echo ""

# Step 2: Prepare mruby for target platform
echo -e "${BLUE}Step 2: Preparing mruby for target platform...${NC}"
echo -e "${YELLOW}Target: $ZIG_TARGET${NC}"

# For cross-compilation, we need mruby compiled for the target platform
# Check if we're cross-compiling (not building for macOS on macOS)
IS_CROSS_COMPILE=false
if [[ "$TARGET" != macos-* ]] || [[ "$(uname)" != "Darwin" ]]; then
    IS_CROSS_COMPILE=true
fi

if [[ "$IS_CROSS_COMPILE" == "true" ]]; then
    # We need mruby source to build for the target platform
    if [[ ! -d "$MRUBY_SOURCE_DIR" ]]; then
        echo -e "${YELLOW}mruby source not found. Cloning...${NC}"
        git clone https://github.com/mruby/mruby.git "$MRUBY_SOURCE_DIR"
    fi

    # Map target to mruby build config name
    case "$TARGET" in
        linux-x86_64|linux-aarch64|windows-x86_64)
            MRUBY_BUILD_CONFIG="zig-$TARGET"
            MRUBY_BUILD_DIR="$MRUBY_SOURCE_DIR/build/$MRUBY_BUILD_CONFIG"

            # Create build config if it doesn't exist
            if [[ ! -f "$MRUBY_SOURCE_DIR/build_config/$MRUBY_BUILD_CONFIG.rb" ]]; then
                echo -e "${YELLOW}Creating mruby build config for $TARGET...${NC}"

                # Determine zig target
                case "$TARGET" in
                    linux-x86_64) ZIG_BUILD_TARGET="x86_64-linux-gnu" ;;
                    linux-aarch64) ZIG_BUILD_TARGET="aarch64-linux-gnu" ;;
                    windows-x86_64) ZIG_BUILD_TARGET="x86_64-windows-gnu" ;;
                esac

                cat > "$MRUBY_SOURCE_DIR/build_config/$MRUBY_BUILD_CONFIG.rb" << EOF
# Cross-compile for $TARGET using Zig CC
MRuby::CrossBuild.new("$MRUBY_BUILD_CONFIG") do |conf|
  conf.toolchain
  conf.cc.command = "zig cc"
  conf.cc.flags << "-target $ZIG_BUILD_TARGET"
  conf.linker.command = "zig cc"
  conf.linker.flags << "-target $ZIG_BUILD_TARGET"
  conf.archiver.command = "zig ar"
  conf.gembox "default"
  conf.disable_presym
end
EOF
            fi

            # Build mruby for target if not already built
            if [[ ! -f "$MRUBY_BUILD_DIR/lib/libmruby.a" ]]; then
                echo -e "${YELLOW}Building mruby for $TARGET...${NC}"
                (cd "$MRUBY_SOURCE_DIR" && make MRUBY_CONFIG="$MRUBY_BUILD_CONFIG")
            else
                echo -e "${GREEN}✓ mruby already built for $TARGET${NC}"
            fi

            # Use mruby from source
            MRUBY_INCLUDE="-I$MRUBY_SOURCE_DIR/include -I$MRUBY_SOURCE_DIR/include/mruby/gems/mruby-time/include -I$MRUBY_SOURCE_DIR/include/mruby/gems/mruby-io/include"
            MRUBY_LIB="-L$MRUBY_BUILD_DIR/lib"
            ;;
    esac
else
    # Native macOS build - use system mruby
    echo -e "${YELLOW}Using system mruby from mruby-config${NC}"
    CFLAGS=$(mruby-config --cflags)
    LDFLAGS=$(mruby-config --ldflags)
    LIBS=$(mruby-config --libs)
fi

echo ""

# Step 3: Cross-compile C wrapper
echo -e "${BLUE}Step 3: Cross-compiling C wrapper...${NC}"

# Special handling for macOS targets
# macOS SDK headers are proprietary and not bundled with zig
if [[ "$TARGET" == macos-* ]]; then
    if [[ "$(uname)" == "Darwin" ]]; then
        # Building on macOS for macOS - use native clang with SDK
        echo -e "${YELLOW}Note: Using native clang for macOS target (zig doesn't bundle macOS SDK)${NC}"
        SDK_PATH=$(xcrun --show-sdk-path 2>/dev/null)
        if [[ -z "$SDK_PATH" ]]; then
            echo -e "${RED}Error: Cannot find macOS SDK. Install Xcode Command Line Tools:${NC}"
            echo "  xcode-select --install"
            exit 1
        fi
        clang -target "$ZIG_TARGET" -isysroot "$SDK_PATH" \
            $CFLAGS -I. \
            "$C_SRC" \
            $LDFLAGS $LIBS \
            -o "$BUILD_DIR/$OUTPUT_NAME"
    else
        echo -e "${RED}Error: Cannot cross-compile for macOS from non-Mac systems${NC}"
        echo "Reason: Apple's macOS SDK is proprietary and only available on macOS"
        echo ""
        echo "Solution: Build on macOS, or use GitHub Actions with a macOS runner"
        exit 1
    fi
else
    # For Linux/Windows - use zig cc with mruby from source!
    if [[ "$TARGET" == "windows-x86_64" ]]; then
        # Windows needs additional libraries
        zig cc -target "$ZIG_TARGET" \
            $MRUBY_INCLUDE -I. \
            "$C_SRC" \
            $MRUBY_LIB -lmruby -lws2_32 -lkernel32 \
            -o "$BUILD_DIR/$OUTPUT_NAME"
    else
        # Linux
        zig cc -target "$ZIG_TARGET" \
            $MRUBY_INCLUDE -I. \
            "$C_SRC" \
            $MRUBY_LIB -lmruby -lm \
            -o "$BUILD_DIR/$OUTPUT_NAME"
    fi
fi

echo -e "${GREEN}✓ Built $OUTPUT_NAME${NC}"
echo ""

# Step 4: Verify
echo -e "${BLUE}Step 4: Verifying binary...${NC}"
file "$BUILD_DIR/$OUTPUT_NAME"
ls -lh "$BUILD_DIR/$OUTPUT_NAME"
echo ""

echo -e "${GREEN}Success!${NC}"
echo -e "Binary location: ${BLUE}$BUILD_DIR/$OUTPUT_NAME${NC}"
echo ""

# Platform-specific testing instructions
case "$TARGET" in
    linux-*)
        echo "To test on Linux:"
        echo "  docker run --rm -v \$(pwd)/build:/app alpine /app/$OUTPUT_NAME"
        ;;
    macos-*)
        if [[ "$(uname)" == "Darwin" ]]; then
            echo "Testing on current macOS system:"
            ./"$BUILD_DIR/$OUTPUT_NAME" || echo -e "${YELLOW}Note: May fail if wrong architecture${NC}"
        else
            echo "To test on macOS:"
            echo "  scp $BUILD_DIR/$OUTPUT_NAME user@mac: && ssh user@mac ./$OUTPUT_NAME"
        fi
        ;;
    windows-*)
        echo "To test on Windows:"
        echo "  scp $BUILD_DIR/$OUTPUT_NAME user@windows:"
        echo "Or use Wine on Unix:"
        echo "  wine $BUILD_DIR/$OUTPUT_NAME"
        ;;
esac
