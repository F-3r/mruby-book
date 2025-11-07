# mruby Resources & Documentation

A curated list of resources for learning and working with mruby, organized by topic.

## Official Documentation

These are the authoritative sources from the mruby project:

### Core Guides

| Guide | Description |
|-------|-------------|
| [Compilation Guide](https://raw.githubusercontent.com/mruby/mruby/refs/heads/master/doc/guides/compile.md) | How to compile mruby, build configuration, cross-compilation |
| [Configuration Guide](https://raw.githubusercontent.com/mruby/mruby/refs/heads/master/doc/guides/mrbconf.md) | mruby compile-time configuration options (MRB_* macros) |
| [Linking Guide](https://raw.githubusercontent.com/mruby/mruby/refs/heads/master/doc/guides/link.md) | How to link libmruby into applications, mruby-config usage |
| [Directory Structure](https://raw.githubusercontent.com/mruby/mruby/refs/heads/master/doc/guides/hier.md) | Organization of the mruby source tree |

### Development Guides

| Guide | Description |
|-------|-------------|
| [Debugger Guide](https://raw.githubusercontent.com/mruby/mruby/refs/heads/master/doc/guides/debugger.md) | Using mrdb, the mruby debugger |
| [Memory Guide](https://raw.githubusercontent.com/mruby/mruby/refs/heads/master/doc/guides/memory.md) | Custom memory allocators, mrb_basic_alloc_func |
| [GC Arena Guide](https://raw.githubusercontent.com/mruby/mruby/refs/heads/master/doc/guides/gc-arena-howto.md) | Managing garbage collection arena in C extensions |
| [Symbol Guide](https://raw.githubusercontent.com/mruby/mruby/refs/heads/master/doc/guides/symbol.md) | Working with symbols in mruby |

**Recommended reading order:**
1. Compilation Guide (understand the build system)
2. Linking Guide (learn to use mruby-config)
3. Configuration Guide (optional, for advanced builds)
4. Debugger Guide (essential for development)
5. GC Arena Guide (if writing C extensions)

## Community Tutorials & Blog Posts

### Introduction to mruby

**[mruby lite intro](https://katafrakt.me/2024/09/25/mruby-lite-intro/)** by katafrakt
- Installing mruby with asdf
- Using mirb REPL
- Basic limitations (no require, no pattern matching)
- First bytecode compilation with mrbc

**Key takeaway:** "we cannot even split the code into multiple files, because mruby does not have require"

---

**[mruby: Beyond "hello world"](https://katafrakt.me/2024/10/05/mruby-beyond-hello-world/)** by katafrakt
- Building practical applications with mruby
- Understanding mrbgems compilation
- Creating a SQLite-backed CLI tool
- **Critical discovery:** ARGV must be manually set up in C code

**Key takeaway:** mrbgems are compiled into mruby binary, not loaded at runtime

---

**[mruby: Errors in Ruby Code and How to Find Them](https://katafrakt.me/2024/10/06/mruby-errors-in-ruby-code/)** by katafrakt
- The silent failure problem
- Using mrb_print_error() to display exceptions
- Compiling with -g flag for debug symbols
- Trade-offs: debug info increases bytecode size ~18%

**Key takeaway:** Always check mrb->exc and use mrb_print_error() in C wrappers

## GitHub Repositories

### Official

| Repository | Description |
|------------|-------------|
| [mruby/mruby](https://github.com/mruby/mruby) | Main mruby repository |
| [mruby/mruby/tree/master/mrbgems](https://github.com/mruby/mruby/tree/master/mrbgems) | Core mrbgems collection |
| [mruby/mgem-list](https://github.com/mruby/mgem-list) | Registry of community mrbgems |

### Community

| Repository | Description |
|------------|-------------|
| [xxuejie/awesome-mruby](https://github.com/xxuejie/awesome-mruby) | Curated list of mruby resources |

## Essential mrbgems

### JSON Parsing

| Gem | Source | Notes |
|-----|--------|-------|
| mruby-json | `github: 'mattn/mruby-json'` | Full-featured, most popular |
| mruby-simplejson | `github: 'h2so5/mruby-simplejson'` | Lightweight alternative |

**Recommendation:** Use mruby-json for most projects

### HTTP Clients

| Gem | Source | Dependencies | Notes |
|-----|--------|--------------|-------|
| mruby-simplehttprequest | `github: 'matsumotory/mruby-simplehttprequest'` | None | Minimal, pure C |
| mruby-httprequest | `github: 'monochromegane/mruby-httprequest'` | libcurl | Full-featured |
| mruby-http | `github: 'mattn/mruby-http'` | None | Complete HTTP library |
| mruby-curl | `github: 'kei-s/mruby-curl'` | libcurl | curl bindings |

**Recommendation:**
- Use mruby-simplehttprequest for simple APIs (no dependencies)
- Use mruby-httprequest for production (proper HTTPS support)

### Regular Expressions

| Gem | Source | Dependencies | Notes |
|-----|--------|--------------|-------|
| mruby-regexp-pcre | `github: 'iij/mruby-regexp-pcre'` | PCRE | Full regex support |
| mruby-onig-regexp | `github: 'mattn/mruby-onig-regexp'` | Oniguruma | Alternative engine |

### Database

| Gem | Source | Dependencies | Notes |
|-----|--------|--------------|-------|
| mruby-sqlite3 | `github: 'mattn/mruby-sqlite3'` | SQLite3 | SQLite bindings |
| mruby-redis | `github: 'matsumotory/mruby-redis'` | hiredis | Redis client |

### File Operations

| Gem | Source | Notes |
|-----|--------|-------|
| mruby-dir | `core: 'mruby-dir'` | Directory operations |
| mruby-io | `core: 'mruby-io'` | Advanced I/O |
| mruby-file-stat | `github: 'ksss/mruby-file-stat'` | File statistics |

### Testing

| Gem | Source | Notes |
|-----|--------|-------|
| mruby-test | `core: 'mruby-test'` | Built-in test framework |
| mruby-mtest | `core: 'mruby-mtest'` | Minimal testing |

## Build Configuration Resources

### Example build_config.rb

Located throughout this tutorial:
- [Section 3: Basic config with JSON](03-gems-json/build_config.rb)
- [Section 5: Config with HTTP gem](05-http-client/build_config.rb)
- [Section 7: Production config](07-openai-cli/build_config.rb)

### Core Gems Reference

Common gems to include in most projects:

```ruby
conf.gem core: 'mruby-sprintf'     # printf-style formatting
conf.gem core: 'mruby-print'       # puts/print methods
conf.gem core: 'mruby-math'        # Math module
conf.gem core: 'mruby-time'        # Time class
conf.gem core: 'mruby-enum-ext'    # Extended Enumerable
conf.gem core: 'mruby-string-ext'  # Extended String methods
conf.gem core: 'mruby-array-ext'   # Extended Array methods
conf.gem core: 'mruby-hash-ext'    # Extended Hash methods
```

## Quick Reference

### Essential Commands

```bash
# Run Ruby script
mruby script.rb

# Interactive REPL
mirb

# Compile to bytecode
mrbc -o output.c input.rb

# Compile with debug symbols
mrbc -g -o output.c input.rb

# Debug with mrdb
mrdb script.rb
mrdb -b bytecode.h

# Get compiler flags
mruby-config --cflags
mruby-config --ldflags
mruby-config --libs

# Build mruby with custom config
MRUBY_CONFIG=./build_config.rb rake
```

### Critical C API Functions

```c
// Initialize VM
mrb_state *mrb = mrb_open_core(mrb_default_context(), NULL);

// Load bytecode
mrb_load_irep(mrb, bytecode);

// CRITICAL: Check for exceptions
if (mrb->exc) {
  mrb_print_error(mrb);
  exit_code = EXIT_FAILURE;
}

// Clean up
mrb_close(mrb);

// Set up ARGV
mrb_value argv = mrb_ary_new_capa(mrb, argc);
mrb_ary_push(mrb, argv, mrb_str_new_cstr(mrb, arg));
mrb_define_global_const(mrb, "ARGV", argv);

// GC arena management
int ai = mrb_gc_arena_save(mrb);
// ... create temporary objects ...
mrb_gc_arena_restore(mrb, ai);
mrb_gc_protect(mrb, important_obj);
```

## Common Pitfalls & Solutions

### 1. Silent Failures

**Problem:** Code fails but exits with code 0

**Solution:** Always check `mrb->exc` and use `mrb_print_error()`

**Example:**
```c
if (mrb->exc) {
  mrb_print_error(mrb);
  exit_code = EXIT_FAILURE;
}
```

### 2. Undefined ARGV

**Problem:** `ARGV` is undefined in Ruby code

**Solution:** Manually initialize ARGV in C wrapper

**Example:**
```c
mrb_value argv = mrb_ary_new_capa(mrb, argc);
for (int i = 0; i < argc; i++) {
  mrb_ary_push(mrb, argv, mrb_str_new_cstr(mrb, argv[i]));
}
mrb_define_global_const(mrb, "ARGV", argv);
```

### 3. Missing Gems

**Problem:** `JSON not found` or similar

**Solution:** Build custom mruby with required gems in build_config.rb

### 4. No Debug Info

**Problem:** Errors show `(unknown):0` instead of file:line

**Solution:** Compile bytecode with `-g` flag

**Example:**
```bash
mrbc -g -o output.c input.rb
```

## Tools & Utilities

### mruby-config

Get build configuration:
```bash
mruby-config --cflags    # Compiler flags
mruby-config --ldflags   # Linker flags
mruby-config --libs      # Required libraries
```

### mrbc Options

```bash
mrbc -B name          # Set bytecode array name
mrbc -o file          # Output file
mrbc -g               # Include debug symbols
mrbc -v               # Verbose output
```

### mrdb Commands

```
run                   # Start execution
step / s              # Step to next line
continue / c          # Continue until breakpoint
break line            # Set breakpoint at line
print expr            # Evaluate expression
list                  # Show source
quit                  # Exit
```

## Performance & Optimization

### Compiler Flags

```ruby
conf.cc do |cc|
  cc.flags << '-O3'     # Optimize for speed
  cc.flags << '-Os'     # Optimize for size
  cc.flags << '-g'      # Debug symbols (remove for production)
  cc.flags << '-Wall'   # All warnings
end
```

### Binary Size Reduction

1. Remove debug symbols: omit `-g` flag
2. Use size optimization: `-Os`
3. Strip binary: `strip executable`
4. Only include needed gems
5. Disable assertions in production

## Platform-Specific Notes

### macOS

- Use Homebrew for easy installation
- May need to install bison: `brew install bison`
- clang is recommended toolchain

### Linux

- gcc is standard toolchain
- Build from source for latest version
- May need development packages

### Windows

- Use Visual Studio toolchain
- Set `conf.toolchain :visualcpp` in build_config.rb
- Consider WSL for easier development

### Embedded Systems

- Use cross-compilation
- Carefully select gems (size matters)
- Consider `MRB_NO_STDIO` for minimal builds
- Test memory constraints

## Learning Resources Order

For this tutorial, follow this order:

1. **Start:** [Section 1: Hello World](01-hello-world/)
2. **Read:** [Official Compilation Guide](https://raw.githubusercontent.com/mruby/mruby/refs/heads/master/doc/guides/compile.md)
3. **Continue:** Sections 2-7 of this tutorial
4. **Read:** [katafrakt's blog series](https://katafrakt.me) for additional perspectives
5. **Reference:** Official guides as needed

## Community & Support

- **GitHub Issues:** [mruby/mruby/issues](https://github.com/mruby/mruby/issues)
- **Discussions:** Check the mruby GitHub Discussions
- **IRC:** #mruby on freenode (if still active)

## Related Projects

- **mruby/c** - Even smaller mruby for microcontrollers
- **CRuby** - Standard Ruby implementation
- **JRuby** - Ruby on the JVM
- **TruffleRuby** - Ruby on GraalVM

---

**Last Updated:** 2025
**Maintained by:** This tutorial

**Did we miss something?** Contributions to this resource list are welcome!
