# Section 3: Cross-Platform Compilation

## Why Cross-Compile?

One of mruby's biggest strengths is creating **truly portable native binaries**. Instead of asking users to install Ruby or ship multiple platform-specific versions, you can distribute a single binary per platform with no runtime dependencies.

This is perfect for:
- CLI tools that need wide distribution
- Embedded systems
- Server deployments where you want minimal dependencies
- Situations where you can't install a Ruby interpreter

## The Reality of Cross-Compilation

Before we dive in, let's be honest about what's actually possible:

### ✅ What Works Well
- **macOS → Linux**: Build Linux binaries from your Mac
- **macOS → Windows**: Build Windows executables from your Mac
- **Linux → Windows**: Build Windows executables from Linux
- **Linux → Linux** (different archs): Build ARM from x86_64, etc.

### ❌ What Doesn't Work
- **Anything → macOS**: Apple's SDK is proprietary and only available on macOS
  - You **cannot** build macOS binaries from Linux or Windows
  - You can only build macOS binaries **on macOS**

## The Approach: Zig + mruby Source

We'll use Zig, a modern C compiler that makes cross-compilation straightforward. But there's a catch:

**You need two things compiled for the target platform:**
1. Your C code (easy - zig handles this)
2. The mruby library (requires building mruby from source)

The build script in this section automates both steps.

## Prerequisites

### Required

```bash
# Install Zig
brew install zig  # macOS
# or download from https://ziglang.org/download/

# Verify installations
zig version
mruby --version  # From section 01
mrbc --version
```

### For Testing (Recommended)

**Docker** - needed to test Linux and Windows binaries:

```bash
# macOS
brew install --cask docker
# or download Docker Desktop from https://www.docker.com/

# Linux
sudo apt-get install docker.io  # Ubuntu/Debian
# or follow https://docs.docker.com/engine/install/

# Verify
docker --version
```

**Build the test image** (includes Wine for Windows testing):

```bash
# Build once - takes ~2 minutes
docker build -f Dockerfile.test -t mruby-test .

# This creates an image with:
# - Wine (for testing Windows .exe files)
# - file command (for verifying binary types)
# - Everything you need to test your builds
```

## How the Build Process Works

The build script (`build-zig.sh`) automates these steps:

1. **Compile Ruby to bytecode** (platform-independent)
   ```bash
   mrbc -B hello_bytecode -o hello_bytecode.h hello.rb
   ```

2. **Clone mruby source** (first time only)
   - The script clones mruby if not found
   - This provides the source to compile for any platform

3. **Build mruby for target platform**
   - Creates a zig-based cross-compilation config
   - Compiles all of mruby using `zig cc`
   - Produces `libmruby.a` for the target platform

4. **Compile your C wrapper**
   - Links your code with the target-specific mruby library
   - Produces the final native binary

## Building for Different Platforms

### Supported Targets

- `linux-x86_64` - Linux 64-bit Intel/AMD ✅ Cross-compile from anywhere
- `linux-aarch64` - Linux 64-bit ARM ✅ Cross-compile from anywhere
- `windows-x86_64` - Windows 64-bit ✅ Cross-compile from anywhere
- `macos-arm64` - macOS Apple Silicon ⚠️ Only on macOS
- `macos-x86_64` - macOS Intel ⚠️ Only on macOS

### Build for Linux x86_64

```bash
./build-zig.sh linux-x86_64
```

**First time:** The script will:
- Clone the mruby repository (~30 seconds)
- Build mruby for Linux (~1-2 minutes)
- Build your app (~1 second)

**Subsequent builds:** Only rebuilds your app (~1 second)

**Output:** `build/hello-linux-x86_64` (ELF 64-bit Linux binary)

### Build for Linux ARM64

```bash
./build-zig.sh linux-aarch64
```

**Output:** `build/hello-linux-aarch64` (ELF 64-bit ARM binary)

### Build for Windows

```bash
./build-zig.sh windows-x86_64
```

**Output:** `build/hello-windows-x86_64.exe` (PE32+ Windows executable)

### Build for macOS (macOS only!)

```bash
./build-zig.sh macos-arm64    # Apple Silicon
./build-zig.sh macos-x86_64   # Intel
```

**Important:** These only work when running **on macOS**. The script will use the native `clang` compiler with Apple's SDK instead of zig.

**Why?** Apple's macOS SDK headers are proprietary and not redistributable. Zig cannot bundle them like it does for Linux/Windows headers.

## Testing Your Binaries

### Quick Test: Use the Docker Test Image

After building the test image (see Prerequisites), you can test any binary:

```bash
# Test Linux binary (native in container)
docker run --rm --platform linux/amd64 -v "$(pwd)/build:/app" mruby-test /app/hello-linux-x86_64

# Test Windows binary (via Wine in container)
docker run --rm --platform linux/amd64 -v "$(pwd)/build:/app" mruby-test wine /app/hello-windows-x86_64.exe

# Verify binary types
docker run --rm --platform linux/amd64 -v "$(pwd)/build:/app" mruby-test file /app/*
```

**Expected output:**
```
==================================================
Hello from compiled mruby!
==================================================

Calculating factorials:
  1! = 1
  2! = 2
  3! = 6
  4! = 24
  ...
  10! = 3628800

This is running from a native binary!
No Ruby interpreter needed at runtime.
```

### Platform-Specific Testing

#### Linux Binaries

**Using Docker (recommended):**
```bash
docker run --rm --platform linux/amd64 -v "$(pwd)/build:/app" mruby-test /app/hello-linux-x86_64
```

**On actual Linux:**
```bash
./build/hello-linux-x86_64
```

#### Windows Binaries

**Using Docker + Wine (recommended):**
```bash
docker run --rm --platform linux/amd64 -v "$(pwd)/build:/app" mruby-test wine /app/hello-windows-x86_64.exe
```

**On actual Windows:**
```cmd
build\hello-windows-x86_64.exe
```

**⚠️ Why not Wine on macOS directly?**
- Wine for macOS requires Rosetta 2 (hard to uninstall)
- Rosetta 2 → Wine → Windows = double emulation (slow)
- Docker approach is cleaner: isolated, easy to remove

**Note:** Wine will show GUI-related error messages like `no driver could be loaded` when running in a headless Docker container. These are harmless - your console app will still run correctly. The errors are just Wine trying (and failing) to initialize graphics that console apps don't need.

#### macOS Binaries

**On macOS only:**
```bash
./build/hello-macos-arm64  # Apple Silicon
./build/hello-macos-x86_64 # Intel
```

**Cannot test macOS binaries on Linux/Windows** - no emulator available.

## Understanding What's Happening

### Why Do We Need mruby Source?

When you cross-compile, you're linking against **compiled libraries**. The `libmruby.a` file contains machine code for a specific platform.

**Problem:** If you install mruby via homebrew/rbenv on macOS, you get a macOS-compiled `libmruby.a`. You cannot use this to build a Linux binary.

**Solution:** Build `libmruby.a` for each target platform using zig cc.

### What the build-zig.sh Script Does

1. **First time for a new target:**
   - Clones mruby source (once)
   - Creates a zig-based build config for the target
   - Runs `make` to compile mruby using zig cc
   - Compiles your app and links against the target-specific libmruby.a

2. **Subsequent builds:**
   - Skips mruby compilation (already done)
   - Only rebuilds your app (~1 second)

### Directory Structure After Building

```
03-cross-compilation/
├── mruby-source/              # Cloned mruby repository
│   ├── build/
│   │   ├── zig-linux-x86_64/  # Linux build
│   │   │   └── lib/libmruby.a # Linux mruby library
│   │   ├── zig-windows-x86_64/
│   │   │   └── lib/libmruby.a # Windows mruby library
│   ├── build_config/
│   │   ├── zig-linux-x86_64.rb   # Generated config
│   │   └── zig-windows-x86_64.rb
│   └── include/               # mruby headers
├── build/
│   ├── hello-linux-x86_64     # Your Linux binary
│   └── hello-windows-x86_64.exe
├── hello.rb                   # Your Ruby code
├── main.c                     # C wrapper
└── build-zig.sh              # Build script
```

## Verifying Binaries

Check what platform a binary was built for:

```bash
file build/*

# Expected output:
# build/hello-linux-x86_64:          ELF 64-bit LSB executable, x86-64
# build/hello-macos-arm64:           Mach-O 64-bit executable arm64
# build/hello-windows-x86_64.exe:    PE32+ executable (console) x86-64
```

## Distribution Strategy

### For Production: Use GitHub Actions

Since you can't build macOS binaries from Linux, the practical approach is CI/CD:

```yaml
# .github/workflows/release.yml
on:
  push:
    tags: ['v*']

jobs:
  build-linux:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Install zig
        run: |
          # Replace ... with version number, e.g., 0.11.0
          wget https://ziglang.org/download/.../zig-linux-x86_64.tar.xz
          tar xf zig-linux-x86_64.tar.xz
      - name: Build
        run: ./build-zig.sh linux-x86_64
      - uses: actions/upload-artifact@v3
        with:
          name: linux-binary
          path: build/hello-linux-x86_64

  build-macos:
    runs-on: macos-latest  # Must use macOS runner for macOS builds!
    steps:
      - uses: actions/checkout@v3
      - name: Install zig
        run: brew install zig
      - name: Build
        run: ./build-zig.sh macos-arm64
      - uses: actions/upload-artifact@v3
        with:
          name: macos-binary
          path: build/hello-macos-arm64

  build-windows:
    runs-on: ubuntu-latest  # Can build Windows from Linux!
    steps:
      - uses: actions/checkout@v3
      - name: Install zig
        run: |
          # Replace ... with version number, e.g., 0.11.0
          wget https://ziglang.org/download/.../zig-linux-x86_64.tar.xz
          tar xf zig-linux-x86_64.tar.xz
      - name: Build
        run: ./build-zig.sh windows-x86_64
      - uses: actions/upload-artifact@v3
        with:
          name: windows-binary
          path: build/hello-windows-x86_64.exe
```

**Key point:** Each platform builds what it can. You **need** a macOS runner for macOS binaries.

## Troubleshooting

### "Cannot execute binary file"

You're trying to run a binary for a different architecture:
```bash
file ./build/hello-linux-x86_64  # Check what it was built for
uname -m                          # Check current architecture
```

Solution: Use Docker to test, or transfer to the correct platform.

### "zig: command not found"

```bash
brew install zig  # macOS
# or download from https://ziglang.org/download/
```

### "Cannot find macOS SDK" (when building for macOS)

```bash
xcode-select --install
```

You need Xcode Command Line Tools installed.

### Build fails with "undefined symbol"

This usually means mruby wasn't built properly for the target. Try:
```bash
# Clean and rebuild
rm -rf mruby-source/build/zig-linux-x86_64
./build-zig.sh linux-x86_64
```

### First build is slow

The first build for each platform takes 1-2 minutes because it compiles all of mruby. Subsequent builds are fast (~1 second) because mruby is already compiled.

## Key Takeaways

**The honest reality of mruby cross-compilation:**

✅ **It's more complex than "just use zig"** - you need the whole mruby library compiled for each target platform, not just your own code

✅ **macOS is special** - Apple's proprietary SDK means you can't cross-compile TO macOS, only FROM macOS. No way around this restriction.

✅ **Cross-compilation works great for Linux and Windows** - using Zig, you can build these from any platform

✅ **The build script automates everything** - it clones mruby, builds it for the target, and builds your app. Automation is what makes this practical.

✅ **First build is slow, subsequent builds are fast** - compiling mruby takes 1-2 minutes per platform, but it's cached for future builds

✅ **Use GitHub Actions for production** - each platform builds its own binaries. This is the practical solution for multi-platform distribution.

✅ **Test with Docker** when you don't have access to the target platform - it's cleaner and easier than platform-specific emulation

✅ **It's still amazing** - despite the complexity, from your Mac you can build Linux and Windows binaries that work perfectly with zero runtime dependencies

## Next Steps

Now you can distribute your mruby applications to any platform! In the next section, we'll add **real functionality** with mrbgems.

---

**Previous**: [02-native-binary](../02-native-binary/) | **Next**: [04-gems-json](../04-gems-json/)
