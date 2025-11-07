# Section 3: Build Configuration & Gems (JSON)

## The mrbgems System

Remember how mruby has no standard library? That's where **mrbgems** come in. Gems are mruby's way of adding functionality, but unlike RubyGems, they work completely differently:

### RubyGems vs mrbgems

| Feature | RubyGems (MRI) | mrbgems (mruby) |
|---------|---------------|-----------------|
| **Installation** | Runtime (`gem install`) | Compile-time (build config) |
| **Loading** | `require 'gem'` | Automatically available |
| **Distribution** | Separate files/directories | Compiled into binary |
| **Dependencies** | Resolved at runtime | Resolved at compile-time |

**Key insight**: mrbgems are **compiled into mruby itself**. When you need JSON, you don't `gem install json` and `require 'json'`. Instead, you build a custom mruby that includes JSON.

## Why This Approach?

**Advantages:**
- ✅ Single binary distribution
- ✅ No dependency hell at runtime
- ✅ Smaller footprint (only include what you need)
- ✅ Faster startup (no runtime loading)
- ✅ Works on embedded systems

**Trade-offs:**
- ⚠️ Must rebuild mruby to change gems
- ⚠️ Separate binary for each gem configuration
- ⚠️ Can't dynamically load new functionality

## Build Configuration

The `build_config.rb` file defines **what gets compiled into mruby**. It's like a compile-time Gemfile.

### Basic Structure

```ruby
MRuby::Build.new do |conf|
  # Choose toolchain (compiler)
  conf.toolchain :gcc  # or :clang, :visualcpp

  # Add gems
  conf.gem core: 'mruby-print'      # Core gem
  conf.gem github: 'mattn/mruby-json'  # GitHub gem
  conf.gem path: '/local/path'      # Local gem

  # Compiler flags
  conf.cc do |cc|
    cc.flags << '-O3'  # Optimization
  end
end
```

### Gem Sources

mrbgems can come from different places:

#### 1. Core Gems (Built into mruby)

```ruby
conf.gem core: 'mruby-sprintf'   # Printf-style formatting
conf.gem core: 'mruby-print'     # puts/print methods
conf.gem core: 'mruby-math'      # Math module
conf.gem core: 'mruby-time'      # Time class
```

Browse core gems: [mruby/mrbgems](https://github.com/mruby/mruby/tree/master/mrbgems)

#### 2. GitHub Gems

```ruby
conf.gem github: 'mattn/mruby-json'
conf.gem github: 'iij/mruby-regexp-pcre'
conf.gem github: 'matsumotory/mruby-sqlite3'
```

Search for gems: [GitHub - topic:mrbgem](https://github.com/topics/mrbgem)

#### 3. Local Gems

```ruby
conf.gem path: './mygems/mruby-custom'
```

Useful for developing your own gems.

#### 4. MGem (Package Registry)

```ruby
conf.gem mgem: 'mruby-redis'
```

The mgem registry is less commonly used but available.

### Gem Boxes

"Gem boxes" are collections of common gems:

```ruby
conf.gembox 'default'  # Includes common gems
```

The default gembox includes: print, sprintf, string-ext, numeric-ext, array-ext, hash-ext, range-ext, proc-ext, symbol-ext, random, object-ext, objectspace, fiber, enumerator, enum-ext, enum-lazy, toplevel-ext, kernel-ext, class-ext, mruby-compiler, etc.

## Building Custom mruby

### Option 1: Using the Makefile

The easiest approach:

```bash
# Build custom mruby in ./mruby directory
make build-mruby

# This will:
# 1. Clone mruby repository
# 2. Copy our build_config.rb
# 3. Build mruby with our gems
# 4. Place binaries in ./mruby/build/host/
```

### Option 2: Manual Build

If you want more control:

```bash
# Clone mruby
git clone https://github.com/mruby/mruby.git
cd mruby

# Copy your build config
cp ../build_config.rb .

# Build with your config
MRUBY_CONFIG=./build_config.rb rake

# Or set it as default
cp build_config.rb build_config/myconfig.rb
MRUBY_CONFIG=myconfig rake
```

The build process:
1. Downloads any GitHub gems
2. Compiles all gems to C
3. Links everything into libmruby
4. Creates mruby, mrbc, mirb executables

## JSON Example Walkthrough

Our `json_example.rb` demonstrates:

### 1. Parsing JSON

```ruby
data = JSON.parse('{"name": "mruby", "version": 3.3}')
# => {"name"=>"mruby", "version"=>3.3}
```

The JSON string becomes a Ruby Hash.

### 2. Generating JSON

```ruby
user = {'username' => 'rubyist', 'active' => true}
JSON.generate(user)
# => '{"username":"rubyist","active":true}'
```

Ruby objects become JSON strings.

### 3. Pretty Printing

```ruby
JSON.pretty_generate(user)
# => {
#   "username": "rubyist",
#   "active": true
# }
```

Useful for debugging and human-readable output.

## Running the Example

### With Script Interpreter

First, ensure you have mruby with JSON gem:

```bash
# Build custom mruby
make build-mruby

# Run the script
make run-script
# or directly:
./mruby/build/host/bin/mruby json_example.rb
```

### As Compiled Binary

```bash
# Build the binary
make

# Run it
make run
# or directly:
./json_example
```

Both should produce the same output, demonstrating:
- JSON parsing
- JSON generation
- Pretty printing
- Nested structures
- Array handling

## Gem Discovery

Finding the right gems can be challenging. The mrbgem ecosystem is smaller than RubyGems:

### Finding Gems

1. **Core gems**: Check [mruby/mrbgems](https://github.com/mruby/mruby/tree/master/mrbgems)
2. **GitHub search**: Search for "mrbgem" or "mruby-*"
3. **Awesome lists**: Check [awesome-mruby](https://github.com/xxuejie/awesome-mruby)
4. **MGem registry**: Browse [mgem-list](https://github.com/mruby/mgem-list)

### Common Gems

| Functionality | Gem | Source |
|--------------|-----|---------|
| JSON | mruby-json | `github: 'mattn/mruby-json'` |
| HTTP Client | mruby-httprequest | `github: 'monochromegane/mruby-httprequest'` |
| Regular Expressions | mruby-regexp-pcre | `github: 'iij/mruby-regexp-pcre'` |
| SQLite | mruby-sqlite3 | `github: 'mattn/mruby-sqlite3'` |
| Redis | mruby-redis | `github: 'matsumotory/mruby-redis'` |
| File Utils | mruby-dir | `core: 'mruby-dir'` |

### Gem Age Warning

Many mrbgems are 7-10 years old with minimal maintenance. This is common in the mruby ecosystem:
- The API is stable, so old gems often work
- Test them before committing
- May need to fork and update for modern mruby

## Compiler Flags

Understanding the flags in `build_config.rb`:

```ruby
conf.cc do |cc|
  cc.flags << '-O3'       # Optimize for speed
  cc.flags << '-Os'       # Optimize for size (alternative)
  cc.flags << '-g'        # Include debug symbols
  cc.flags << '-Wall'     # All warnings
  cc.flags << '-Wextra'   # Extra warnings
end
```

For production binaries:
- Use `-O3` or `-Os`
- Remove `-g` (debug symbols)
- Consider `-DNDEBUG` (disable assertions)

## Binary Size Considerations

Each gem increases binary size. Check with:

```bash
# Before adding gems
ls -lh mruby/build/host/lib/libmruby.a

# After adding gems
ls -lh mruby/build/host/lib/libmruby.a

# Final binary size
ls -lh ./json_example
```

Tips for small binaries:
- Only include needed gems
- Use `-Os` optimization
- Strip debug symbols: `strip ./json_example`

## Troubleshooting

### "JSON not found"

You're using standard mruby without the JSON gem. Either:
1. Build custom mruby with `make build-mruby`
2. Point to existing custom mruby: `make MRUBY_BUILD=/path/to/custom/mruby/build/host`

### Build fails

```bash
# Check configuration
make config

# Verify build_config.rb syntax
ruby -c build_config.rb

# Clean and rebuild
cd mruby
rake clean
MRUBY_CONFIG=../build_config.rb rake
```

### Gem not available

Check the gem source:
- Core gem: Is it in `mruby/mrbgems/`?
- GitHub gem: Does the repository exist?
- Try cloning it manually to debug

## Key Takeaways

✅ mrbgems are compiled into mruby at build time
✅ `build_config.rb` defines which gems to include
✅ Gems come from core, GitHub, local paths, or mgem
✅ Each build creates a custom mruby with specific gems
✅ No runtime dependencies - single binary distribution
✅ Trade-off: flexibility vs. simplicity

## Experiments

1. **Add more gems**: Try adding `mruby-time` and work with dates
2. **Remove gems**: Remove gems from build_config, rebuild, see size difference
3. **GitHub gem**: Add `mruby-onig-regexp` for regular expressions
4. **Custom optimization**: Try `-Os` vs `-O3`, compare binary sizes

---

**Previous**: [03-cross-compilation](../03-cross-compilation/) | **Next**: [05-filesystem](../05-filesystem/)
