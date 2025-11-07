#!/usr/bin/env bash

# Docker-based cross-compilation for Linux targets
# This script builds mruby binaries for Linux using Docker containers

set -e

# Change to script directory
cd "$(dirname "$0")"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Configuration
RUBY_SRC="hello.rb"
C_SRC="main.c"
BYTECODE_HEADER="hello_bytecode.h"
BUILD_DIR="build"

# Parse target
TARGET="${1:-linux-x86_64}"

show_help() {
    echo "Usage: ./build-docker.sh [target]"
    echo ""
    echo "Targets:"
    echo "  linux-x86_64    - Linux 64-bit Intel/AMD (default)"
    echo "  linux-aarch64   - Linux 64-bit ARM"
    echo ""
    echo "Examples:"
    echo "  ./build-docker.sh linux-x86_64"
    echo "  ./build-docker.sh linux-aarch64"
}

if [[ "$1" == "help" || "$1" == "--help" || "$1" == "-h" ]]; then
    show_help
    exit 0
fi

# Validate target
case "$TARGET" in
    linux-x86_64|linux-aarch64)
        ;;
    *)
        echo "Error: Unknown target '$TARGET'"
        show_help
        exit 1
        ;;
esac

# Create build directory
mkdir -p "$BUILD_DIR"

echo -e "${BLUE}=== Cross-compiling for $TARGET using Docker ===${NC}"
echo ""

# Step 1: Generate bytecode on host
echo -e "${BLUE}Step 1: Compiling Ruby to bytecode...${NC}"
mrbc -B hello_bytecode -o "$BYTECODE_HEADER" "$RUBY_SRC"
echo -e "${GREEN}✓ Generated $BYTECODE_HEADER${NC}"
echo ""

# Step 2: Build in Docker container
echo -e "${BLUE}Step 2: Building in Docker container...${NC}"

# Choose Docker image based on target
case "$TARGET" in
    linux-x86_64)
        DOCKER_PLATFORM="linux/amd64"
        OUTPUT_NAME="hello-linux-x86_64"
        ;;
    linux-aarch64)
        DOCKER_PLATFORM="linux/arm64"
        OUTPUT_NAME="hello-linux-aarch64"
        ;;
esac

# Create a Dockerfile for the build
cat > Dockerfile.build <<'EOF'
FROM alpine:latest

# Install build dependencies
RUN apk add --no-cache \
    build-base \
    ruby \
    ruby-dev \
    bison \
    git

# Install mruby from source
WORKDIR /tmp
RUN git clone --depth=1 --branch=3.4.0 https://github.com/mruby/mruby.git && \
    cd mruby && \
    make && \
    make install

WORKDIR /app
CMD ["/bin/sh"]
EOF

echo -e "${YELLOW}Building Docker image (this may take a few minutes on first run)...${NC}"
docker build --platform="$DOCKER_PLATFORM" -t mruby-builder -f Dockerfile.build . > /dev/null 2>&1

echo -e "${YELLOW}Compiling binary in container...${NC}"
docker run --rm --platform="$DOCKER_PLATFORM" \
    -v "$(pwd):/app" \
    -w /app \
    mruby-builder \
    sh -c "clang -I. -I/usr/local/include \$(mruby-config --cflags) main.c \$(mruby-config --ldflags) \$(mruby-config --libs) -static -o /app/build/$OUTPUT_NAME"

# Clean up Dockerfile
rm Dockerfile.build

echo -e "${GREEN}✓ Built $OUTPUT_NAME${NC}"
echo ""

# Step 3: Verify
echo -e "${BLUE}Step 3: Verifying binary...${NC}"
file "$BUILD_DIR/$OUTPUT_NAME"
ls -lh "$BUILD_DIR/$OUTPUT_NAME"
echo ""

# Step 4: Test
echo -e "${BLUE}Step 4: Testing binary in Docker...${NC}"
docker run --rm --platform="$DOCKER_PLATFORM" \
    -v "$(pwd)/$BUILD_DIR:/app" \
    alpine:latest \
    /app/$OUTPUT_NAME

echo ""
echo -e "${GREEN}Success!${NC}"
echo -e "Binary location: ${BLUE}$BUILD_DIR/$OUTPUT_NAME${NC}"
echo ""
echo "To test on a Linux machine:"
echo "  scp $BUILD_DIR/$OUTPUT_NAME user@linux-host:"
echo "  ssh user@linux-host ./$OUTPUT_NAME"
