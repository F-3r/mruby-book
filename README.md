# mruby: From Zero to Hero

A comprehensive, hands-on tutorial for building cross-platform tools with mruby. Learn by building a complete OpenAI API client from scratch.

## What You'll Build

By the end of this tutorial, you'll have created a production-ready CLI tool that:
- Makes HTTP requests to the OpenAI API
- Parses JSON responses
- Reads configuration from files
- Compiles to a single native binary
- Requires no Ruby installation at runtime

**No prior mruby experience required!** This tutorial teaches you everything from first principles.

## What is mruby?

mruby is a lightweight implementation of Ruby designed for embedding in applications. Unlike standard Ruby (MRI/CRuby), mruby:
- Compiles to standalone binaries
- Has a minimal standard library (you add what you need)
- Doesn't support `require` at runtime (everything compiles in)
- Is perfect for CLI tools, embedded systems, and games

Think: "Ruby that compiles to a single binary with no dependencies."

## Tutorial Structure

This tutorial teaches through progressive examples, building up complexity:

### [Section 1: Hello World + mruby Fundamentals](01-hello-world/)
**What you'll learn:**
- Running mruby scripts
- Using the `mirb` REPL
- Understanding mruby's limitations vs standard Ruby
- Why there's no `require` or runtime gems

**Time:** 15 minutes

---

### [Section 2: Compiling to Native Binary](02-native-binary/)
**What you'll learn:**
- Using `mrbc` to compile Ruby to bytecode
- Writing C wrappers to embed mruby
- Linking with `libmruby`
- Creating standalone executables

**Key concept:** The critical importance of checking `mrb->exc` for error handling

**Time:** 30 minutes

---

### [Section 3: Cross-Platform Compilation](03-cross-compilation/)
**What you'll learn:**
- Cross-compiling for Linux, Windows, and macOS
- Using Docker for reliable Linux builds
- Using Zig cc for seamless cross-compilation
- Creating universal macOS binaries
- Distribution strategies for multiple platforms
- Binary size optimization

**Key concept:** mruby bytecode is platform-independent; only C compilation is platform-specific

**Time:** 45 minutes

---

### [Section 4: Build Configuration & Gems (JSON)](04-gems-json/)
**What you'll learn:**
- How the mrbgems system works
- Writing `build_config.rb` files
- Adding JSON parsing capability
- Building custom mruby with specific gems
- Finding and using community gems

**Key concept:** Gems are compiled into mruby at build time, not loaded at runtime

**Time:** 45 minutes

---

### [Section 5: Filesystem Operations & Config Files](05-filesystem/)
**What you'll learn:**
- Reading files with `File.read()`
- Parsing JSON configuration
- Proper error handling for missing files
- Creating a `ConfigLoader` class
- Validating configuration

**Key concept:** Configuration patterns for production apps

**Time:** 30 minutes

---

### [Section 6: HTTP Client (Mini Curl)](06-http-client/)
**What you'll learn:**
- HTTP gems landscape (mruby-simplehttprequest, mruby-httprequest, etc.)
- Making GET/POST requests
- Passing ARGV from C to mruby (critical gotcha!)
- Handling HTTP errors
- Working with JSON APIs

**Key concept:** ARGV must be manually initialized in C code

**Time:** 45 minutes

---

### [Section 7: Debugging & Error Handling](07-debugging/)
**What you'll learn:**
- The silent failure problem in mruby
- Using `mrb_print_error()` properly
- The `mrdb` debugger
- Compiling with debug symbols (`-g` flag)
- Error handling patterns (rescue, ensure, guard clauses)
- GC arena management basics

**Key concept:** Always check `mrb->exc` - errors fail silently otherwise!

**Time:** 45 minutes

---

### [Section 8: OpenAI CLI Tool - The Complete Application](08-openai-cli/)
**What you'll build:**
- Complete OpenAI API client
- Full CLI interface with argument parsing
- Configuration management
- HTTP POST with authentication
- JSON request/response handling
- Error handling at every layer
- Production-ready binary

**This brings together everything from Sections 1-7!**

**Time:** 1-2 hours

---

## Prerequisites

### Required
- C compiler (gcc or clang)
- Ruby 2.5+ (for building mruby itself)
- Git
- Basic terminal/command-line knowledge
- Basic Ruby syntax knowledge (even CRuby experience helps)

### Optional but Helpful
- Experience with C programming
- Understanding of HTTP APIs
- Familiarity with JSON

### Installation

**macOS:**
```bash
# Install via Homebrew
brew install mruby

# Or via asdf (recommended for development)
asdf plugin add mruby
asdf install mruby latest
asdf global mruby latest
```

**Linux:**
```bash
# Build from source
git clone https://github.com/mruby/mruby.git
cd mruby
rake
export PATH="$PWD/bin:$PATH"
```

**Verify installation:**
```bash
mruby --version
mrbc --version
mirb --version
```

## Learning Path

### Recommended Order
Follow the sections in order (1 → 8). Each builds on previous concepts.

**Estimated total time:** 5-7 hours

### Quick Start (Already Know mruby?)
Jump to:
- [Section 3: Cross-Compilation](03-cross-compilation/) - Build for multiple platforms
- [Section 6: HTTP Client](06-http-client/) - Learn HTTP + ARGV handling
- [Section 7: Debugging](07-debugging/) - Essential debugging techniques
- [Section 8: OpenAI CLI](08-openai-cli/) - Complete production example

### Deep Dives
Want to understand specific topics?
- **Compilation:** Section 2
- **Cross-Platform:** Section 3
- **Gems:** Section 4
- **Error Handling:** Section 7

## Key Concepts You'll Master

1. **mruby vs MRI Ruby** - Understanding the differences
2. **Bytecode Compilation** - From Ruby source to C arrays
3. **C Integration** - Embedding mruby in C applications
4. **mrbgems System** - Compile-time dependency management
5. **Error Handling** - Why silent failures happen and how to prevent them
6. **ARGV Handling** - Passing arguments from C to Ruby
7. **HTTP APIs** - Making requests and parsing responses
8. **Production Deployment** - Building distributable binaries

## What Makes This Tutorial Different

- ✅ **Hands-on:** Build real, working tools at each step
- ✅ **Progressive:** Each section builds on the last
- ✅ **Practical:** Focus on real-world use cases
- ✅ **Complete:** From basics to production deployment
- ✅ **Explained:** Theory interleaved with practice
- ✅ **Error-aware:** Covers common pitfalls and debugging

## Project Structure

```
mruby-try/
├── README.md                    (you are here)
├── RESOURCES.md                 (documentation links)
├── 01-hello-world/              (basics)
├── 02-native-binary/            (compilation)
├── 03-cross-compilation/        (multi-platform builds)
├── 04-gems-json/                (mrbgems + JSON)
├── 05-filesystem/               (file I/O + config)
├── 06-http-client/              (HTTP requests)
├── 07-debugging/                (error handling)
└── 08-openai-cli/               (complete application)
```

Each section contains:
- `README.md` - Comprehensive guide with theory + practice
- Working code examples
- Build scripts (bash-based, easy to understand)
- Comments explaining each step

## Getting Help

### Within This Tutorial
- Each section's README has a "Troubleshooting" section
- Section 6 covers debugging in depth
- Check [RESOURCES.md](RESOURCES.md) for official documentation

### External Resources
- [mruby GitHub](https://github.com/mruby/mruby)
- [mruby Documentation](https://github.com/mruby/mruby/tree/master/doc)
- [Awesome mruby](https://github.com/xxuejie/awesome-mruby)

## Contributing

Found an error? Have a suggestion? Contributions welcome:
- Fix typos or errors
- Add more examples
- Improve explanations
- Test on different platforms

## What's Next?

After completing this tutorial, you can:
- Build your own CLI tools with mruby
- Embed Ruby in C/C++ applications
- Create custom DSLs
- Develop for embedded systems
- Contribute to mruby projects

## Ready to Start?

Begin with [Section 1: Hello World](01-hello-world/)!

Or check out [RESOURCES.md](RESOURCES.md) for additional documentation.

---

**Tutorial Status:** Complete (Sections 1-8)
**Last Updated:** 2025
**mruby Version:** 3.x compatible
