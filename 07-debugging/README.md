# Section 6: Debugging & Error Handling

## The Silent Failure Problem

One of the most frustrating aspects of mruby development is **silent failures**. Unlike standard Ruby, mruby doesn't always print errors to the console. This can lead to confusing situations:

```bash
# Ruby code has an error
mruby broken.rb
# ... silence ...
echo $?
# 0 (success!)
```

**The program exited successfully even though it had an error!**

This happens because mruby stores exceptions in `mrb->exc` but doesn't automatically display them. Your C wrapper must explicitly check and print errors.

## Critical: Always Check mrb->exc

The most important debugging lesson for mruby:

### ❌ WRONG (Silent Failure)

```c
mrb_load_irep(mrb, bytecode);
mrb_close(mrb);
return 0;  // Always returns success!
```

### ✅ CORRECT (Proper Error Handling)

```c
mrb_load_irep(mrb, bytecode);

if (mrb->exc) {
  fputs("Error executing Ruby code:\n", stderr);
  mrb_print_error(mrb);
  exit_code = EXIT_FAILURE;
}

mrb_close(mrb);
return exit_code;
```

## Demonstration: See the Problem

Run our demonstration to see silent failures in action:

```bash
# Build the demo
make

# Run it
make run
```

You'll see:
1. **Without error checking**: Program appears to succeed despite errors
2. **With error checking**: Errors are properly caught and displayed

This demonstrates why checking `mrb->exc` is absolutely critical!

## Common mruby Errors

### 1. Uninitialized Constant (NameError)

```ruby
UNDEFINED_CONSTANT
```

Error:
```
uninitialized constant UNDEFINED_CONSTANT (NameError)
```

**Fix**: Define the constant or check if it exists:
```ruby
if defined?(MY_CONSTANT)
  use MY_CONSTANT
else
  # Handle missing constant
end
```

### 2. Undefined Method (NoMethodError)

```ruby
"hello".nonexistent_method
```

Error:
```
undefined method 'nonexistent_method' (NoMethodError)
```

**Fix**: Check if method exists or use rescue:
```ruby
if "hello".respond_to?(:nonexistent_method)
  "hello".nonexistent_method
else
  # Handle missing method
end
```

### 3. Type Error

```ruby
5 + "string"
```

Error:
```
String can't be coerced into Integer (TypeError)
```

**Fix**: Validate types before operations:
```ruby
value = "10"
number = value.to_i
result = 5 + number
```

### 4. Nil Access Error

```ruby
data = nil
data['key']  # Error!
```

**Fix**: Check for nil:
```ruby
if data && data['key']
  use data['key']
end

# Or use safe navigation (if available)
value = data&.[]('key')
```

## Error Handling Patterns

Our `fixed.rb` demonstrates six essential patterns:

### Pattern 1: Basic Rescue

```ruby
begin
  risky_operation()
rescue => e
  puts "Error: #{e.message}"
end
```

Catches any exception and provides error message.

### Pattern 2: Rescue with Ensure

```ruby
begin
  file = open_file()
  process_file(file)
rescue => e
  puts "Error: #{e.message}"
ensure
  file.close if file  # Always runs
end
```

`ensure` runs whether or not an exception occurred - perfect for cleanup.

### Pattern 3: Specific Exception Handling

```ruby
begin
  JSON.parse(input)
rescue => e
  puts "Invalid JSON: #{e.message}"
  {}  # Return default
end
```

Different errors can have different handlers.

### Pattern 4: Validation Before Operations

```ruby
def process(data)
  return "Error: nil data" unless data
  return "Error: missing key" unless data['key']

  # Process data
end
```

**Guard clauses** prevent errors before they happen.

### Pattern 5: Default Values

```ruby
def get_config(key, default = nil)
  config[key] || default
end

timeout = get_config('timeout', 30)
```

Provide sensible defaults instead of failing.

### Pattern 6: Explicit Nil Checks

```ruby
if value.nil?
  handle_missing_value()
else
  use_value(value)
end
```

Be explicit about nil handling.

## Using the mruby Debugger (mrdb)

mruby includes `mrdb`, an interactive debugger similar to gdb:

### Basic Usage

```bash
# Debug a Ruby script
mrdb script.rb

# Debug compiled bytecode
mrdb -b bytecode.h
```

### Compiling with Debug Symbols

For better debugging, compile with `-g`:

```bash
mrbc -g -B my_code -o my_code_bytecode.h script.rb
```

The `-g` flag:
- Adds source file information
- Includes line numbers in errors
- Enables breakpoints by line number
- Increases bytecode size ~15-20%

**Trade-off**: Use `-g` for development, omit for production.

### mrdb Commands

```
run                 - Start execution
step / s            - Step to next line
continue / c        - Continue until breakpoint
break line          - Set breakpoint at line
break method        - Set breakpoint at method
info breakpoints    - List breakpoints
delete N            - Delete breakpoint N
print expr          - Evaluate and print expression
list                - Show source code
help                - Show help
quit                - Exit debugger
```

### Example Debugging Session

```bash
$ mrdb debug_example.rb

(mrdb) break 10
Breakpoint 1 at line 10

(mrdb) run
Breakpoint 1 at line 10

(mrdb) print n
5

(mrdb) step
Line 11

(mrdb) print fib_prev
3

(mrdb) continue
```

## Debugging Strategies

### 1. Add Print Statements

Simple but effective:

```ruby
def complex_function(data)
  puts "DEBUG: Input: #{data.inspect}"

  result = process(data)
  puts "DEBUG: Result: #{result.inspect}"

  result
end
```

Wrap in a debug flag:

```ruby
DEBUG = true

def debug(message)
  puts "[DEBUG] #{message}" if DEBUG
end

debug("Processing #{items.size} items")
```

### 2. Inspect Variables

```ruby
puts "data = #{data.inspect}"
puts "data class = #{data.class}"
puts "data nil? #{data.nil?}"
```

### 3. Check Method Availability

```ruby
if obj.respond_to?(:method_name)
  obj.method_name
else
  puts "Method not available"
end
```

### 4. Bisect the Code

Comment out sections to isolate problems:

```ruby
def buggy_function
  step1()  # Works
  # step2()  # Commented out
  # step3()  # Commented out
end
```

### 5. Use Rescue in Tests

```ruby
begin
  test_feature()
rescue => e
  puts "Failed: #{e.message}"
  puts e.backtrace if e.respond_to?(:backtrace)
end
```

## GC Arena Management

For C extension developers, mruby's garbage collector needs special attention:

### The Problem

```c
// BAD: Creates many temporary objects
for (int i = 0; i < 10000; i++) {
  mrb_value obj = create_object(mrb);
  // GC arena fills up!
}
```

### The Solution

```c
// GOOD: Save and restore GC arena
int ai = mrb_gc_arena_save(mrb);

for (int i = 0; i < 10000; i++) {
  mrb_value obj = create_object(mrb);
  // ... use obj ...

  mrb_gc_arena_restore(mrb, ai);  // Free temporaries
}
```

### Protecting Objects

```c
mrb_value important = create_object(mrb);
mrb_gc_protect(mrb, important);  // Don't collect this!
mrb_gc_arena_restore(mrb, ai);
// important is still alive
```

This is advanced but important for C extensions.

## Debugging Checklist

When things go wrong:

- [ ] Check `mrb->exc` in C wrapper
- [ ] Use `mrb_print_error()` to show details
- [ ] Compile with `-g` for line numbers
- [ ] Add print statements to trace execution
- [ ] Use `begin/rescue` to catch exceptions
- [ ] Validate inputs before processing
- [ ] Check for nil values explicitly
- [ ] Use mrdb to step through code
- [ ] Verify all gems are compiled in
- [ ] Check ARGV is properly initialized

## Production Error Handling

For production applications:

### 1. Log Errors

```ruby
def log_error(message)
  timestamp = Time.now.to_s
  File.write('error.log', "#{timestamp}: #{message}\n", mode: 'a')
end

begin
  risky_operation()
rescue => e
  log_error("#{e.class}: #{e.message}")
  raise  # Re-raise after logging
end
```

### 2. Graceful Degradation

```ruby
begin
  data = fetch_from_api()
rescue => e
  puts "API failed: #{e.message}"
  data = load_from_cache()  # Fallback
end
```

### 3. User-Friendly Messages

```ruby
begin
  complex_operation()
rescue => e
  # Don't show stack traces to users
  puts "Operation failed. Please try again."

  # Log details for developers
  log_error(e.inspect)
end
```

## Key Takeaways

✅ **Always check `mrb->exc` in C code** - most important lesson!
✅ Use `mrb_print_error()` to display exceptions
✅ Compile with `-g` flag for debugging
✅ mruby errors fail silently without proper handling
✅ Use `begin/rescue/ensure` for error handling
✅ Validate inputs with guard clauses
✅ Use `mrdb` debugger for complex issues
✅ GC arena management matters for C extensions
✅ Provide defaults instead of failing
✅ Log errors for production debugging

## Experiments

1. **Silent failure**: Remove error checking from C code, see what happens
2. **Debug with mrdb**: Set breakpoints and step through `debug_example.rb`
3. **Compare bytecode**: Build with/without `-g`, check size difference
4. **Add logging**: Extend `fixed.rb` to log errors to file
5. **Intentional errors**: Add errors to previous examples, practice debugging

---

**Previous**: [06-http-client](../06-http-client/) | **Next**: [08-openai-cli](../08-openai-cli/)
