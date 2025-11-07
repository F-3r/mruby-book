#!/usr/bin/env bash

# Build script for mruby native binary
# This script compiles Ruby source to bytecode and builds a native executable

set -e  # Exit on error

# Change to script directory
cd "$(dirname "$0")"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
TARGET="hello"
RUBY_SRC="hello.rb"
BYTECODE_HEADER="hello_bytecode.h"
C_SRC="main.c"

# Functions
show_help() {
    echo "Usage: ./build.sh [command]"
    echo ""
    echo "Commands:"
    echo "  build    - Compile the project (default)"
    echo "  run      - Build and run the executable"
    echo "  clean    - Remove build artifacts"
    echo "  config   - Show configuration"
    echo "  help     - Show this help message"
}

show_config() {
    echo -e "${BLUE}Configuration:${NC}"
    echo "  mruby: $(which mruby)"
    echo "  mrbc: $(which mrbc)"
    echo "  mruby-config: $(which mruby-config)"
    echo ""
    echo "  CFLAGS: $(mruby-config --cflags)"
    echo "  LDFLAGS: $(mruby-config --ldflags)"
    echo "  LIBS: $(mruby-config --libs)"
}

clean() {
    echo -e "${BLUE}Cleaning build artifacts...${NC}"
    rm -f "$TARGET" "$BYTECODE_HEADER"
    rm -rf "$TARGET.dSYM"
    echo -e "${GREEN}✓ Cleaned${NC}"
}

build() {
    echo -e "${BLUE}Step 1: Compiling Ruby to bytecode...${NC}"
    mrbc -B hello_bytecode -o "$BYTECODE_HEADER" "$RUBY_SRC"
    echo -e "${GREEN}✓ Generated $BYTECODE_HEADER${NC}"

    echo -e "${BLUE}Step 2: Compiling C wrapper...${NC}"
    clang $(mruby-config --cflags) -I. "$C_SRC" \
       $(mruby-config --ldflags) $(mruby-config --libs) \
       -o "$TARGET"
    echo -e "${GREEN}✓ Built $TARGET${NC}"
    echo ""
    echo -e "${GREEN}Success! Run with: ./$TARGET${NC}"
}

run() {
    build
    echo -e "${BLUE}Running $TARGET:${NC}"
    echo "---"
    ./"$TARGET"
}

# Main
case "${1:-build}" in
    build)
        build
        ;;
    run)
        run
        ;;
    clean)
        clean
        ;;
    config)
        show_config
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        echo "Unknown command: $1"
        show_help
        exit 1
        ;;
esac
