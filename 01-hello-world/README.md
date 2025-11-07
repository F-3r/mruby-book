# Section 1: Hello World + mruby Fundamentals

## What is mruby?

**mruby** is a lightweight implementation of Ruby designed to be embedded in other applications. Unlike standard Ruby (MRI/CRuby), mruby has some key differences:

### Key Differences from Standard Ruby

1. **No Runtime Loading**: There's no `require` or `load`. You can't split code across multiple files and load them at runtime.

2. **Minimal Standard Library**: Most of Ruby's standard library doesn't exist. Need JSON? HTTP? File operations? You compile them in via **mrbgems**.

3. **Compilation Model**: mruby code is typically compiled to bytecode and embedded into applications, not interpreted from source files.

4. **Why No Bundler?**: Since everything must be compiled into the mruby binary at build time, there's no concept of runtime dependencies. Gems (mrbgems) are specified in a build configuration and compiled in.

### The mruby Philosophy

mruby is designed for **embedding**. You compile Ruby code into your C/C++ application as bytecode, making it portable, fast, and with a tiny footprint. Think: scripting engine for games, configuration files that can run code, embedded systems.

## Running Your First mruby Script

### Prerequisites

Install mruby on your system. Options:

```bash
# Using asdf (recommended for development)
asdf plugin add mruby
asdf install mruby latest
asdf global mruby latest

# Or from source
git clone https://github.com/mruby/mruby.git
cd mruby
rake
# Add mruby/bin to your PATH
```

### Running the Example

```bash
mruby hello.rb
```

**Expected Output:**
```
Hello from mruby!
Welcome, Developer!
Languages: Ruby, mruby, C
Hello, World! Ready to learn mruby?
```

### Using the REPL (mirb)

mruby comes with an interactive REPL called `mirb` (not `irb`):

```bash
mirb
```

Try some commands:
```ruby
> puts "Hello!"
Hello!
 => nil
> [1, 2, 3].map { |n| n * 2 }
 => [2, 4, 6]
> 5.times { |i| puts "Count: #{i}" }
Count: 0
Count: 1
Count: 2
Count: 3
Count: 4
 => 5
```

### What Works in mruby

Most Ruby **syntax** works:
- Classes and modules
- Blocks, procs, lambdas
- String interpolation
- Arrays, hashes
- Iterators and enumerables
- Exception handling
- Modern syntax like endless methods (depending on mruby version)

### What Doesn't Work

**Standard library features:**
- `require` / `require_relative` / `load`
- `JSON` (unless you compile in mruby-json)
- `Net::HTTP` (unless you compile in an HTTP gem)
- Regular expressions (unless you compile in mruby-regexp-pcre)
- File operations (limited without additional gems)
- Most of Ruby's stdlib modules

**Pattern Matching:**
- Ruby 3.x pattern matching isn't available (as of mruby 3.x)

## Understanding the Limitations

Look at our `hello.rb` example. Notice we keep everything in one file? That's intentional. Without `require`, you can't split code across files when running with the `mruby` command.

```ruby
# This won't work with standalone mruby:
# require './my_module'  # ❌ No such method
```

**But don't worry!** In the next sections, we'll learn how to:
1. Compile Ruby code to bytecode
2. Embed it in a C program
3. Add functionality via mrbgems
4. Build a real CLI tool

## Key Takeaways

✅ mruby runs Ruby syntax but has a minimal standard library
✅ No runtime `require` - everything compiles in
✅ Use `mruby` to run scripts, `mirb` for REPL
✅ mruby is designed for embedding, not standalone apps
✅ Next step: Learn to compile mruby into native binaries

## Experimentation Ideas

Try modifying `hello.rb`:
1. Add a class with methods
2. Use blocks and iterators
3. Try exception handling with `begin/rescue`
4. See what standard library features are missing (try `require 'json'`)

---

**Next Section**: [02-native-binary](../02-native-binary/) - Compiling mruby to standalone executables
