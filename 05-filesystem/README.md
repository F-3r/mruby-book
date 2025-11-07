# Section 4: Filesystem Operations & Config Files

## Reading Files in mruby

Now that we can parse JSON, let's add filesystem operations to read configuration files. This is essential for real applications - nobody wants hardcoded configuration!

## File I/O in mruby

mruby's file operations depend on your build configuration:

### Standard Build (with stdio)

Most builds include basic File operations:
- `File.read(path)` - Read entire file as string
- `File.exist?(path)` - Check if file exists
- `File.open(path, mode) { |f| ... }` - Open file with block
- `File.write(path, content)` - Write string to file

### No-stdio Builds

Some embedded systems use `MRB_NO_STDIO` configuration, which disables file operations entirely. This is rare but important to know for embedded targets.

### Available Gems

Additional filesystem functionality:
- `mruby-dir` (core) - Directory operations
- `mruby-io` (core) - Advanced I/O operations
- `mruby-file-stat` (GitHub) - File statistics

Our example uses basic `File` operations available in standard builds.

## The Configuration Pattern

Reading config files is a common pattern:

```
1. Check if file exists
2. Read file contents
3. Parse JSON
4. Extract values
5. Use in application logic
```

Our `ConfigLoader` class encapsulates this pattern.

## Code Walkthrough

### 1. ConfigLoader Class

```ruby
class ConfigLoader
  def load
    # Verify file exists
    unless File.exist?(@path)
      raise "Configuration file not found: #{@path}"
    end

    # Read entire file as string
    content = File.read(@path)

    # Parse JSON to Ruby hash
    @config = JSON.parse(content)
  end
end
```

**Why check existence first?**
- Better error messages
- Distinguish "file not found" from "invalid JSON"
- Fail fast principle

### 2. Navigating Nested Config

```ruby
def get(key_path)
  keys = key_path.split('.')
  value = @config

  keys.each do |key|
    value = value[key]
    return nil if value.nil?
  end

  value
end
```

This allows dot notation: `loader.get('api.endpoint')` instead of `loader.config['api']['endpoint']`.

**Benefits:**
- Simpler API
- Safe navigation (returns nil instead of raising)
- Can add default values easily

### 3. Error Handling

```ruby
begin
  loader = ConfigLoader.new('config.json')
  loader.load
  # ... use config ...
rescue => e
  puts "ERROR: #{e.message}"
  exit 1
end
```

Always wrap config loading in error handling:
- File might not exist
- JSON might be invalid
- Required keys might be missing

## The C Wrapper Enhancement

Notice the C code checks file existence:

```c
if (access("config.json", R_OK) != 0) {
  fprintf(stderr, "Error: config.json not found or not readable\n");
  return EXIT_FAILURE;
}
```

**Why duplicate the check?**
- C can provide system-level error context
- Fails before initializing mruby VM (faster)
- Better separation of concerns (C handles system, Ruby handles logic)

This is optional but recommended for production code.

## Building and Running

### Prerequisites

This example requires the custom mruby from Section 3 (with JSON gem):

```bash
# If you haven't built it yet:
cd ../03-gems-json
make build-mruby
cd ../04-filesystem
```

### Build the Example

```bash
# Compile to binary
make

# Run the binary
make run
```

### Run as Script

```bash
# Run with mruby interpreter
make run-script
```

## Expected Output

```
============================================================
mruby Filesystem & Configuration Example
============================================================

Reading configuration from: config.json
File size: 389 bytes
Configuration loaded successfully!

============================================================
Configuration Summary
============================================================
{
  "app": {
    "name": "mruby-tool",
    "version": "1.0.0",
    "debug": true
  },
  ...
}

============================================================
Using Configuration Values
============================================================

Application Information:
  Name: mruby-tool
  Version: 1.0.0
  Debug Mode: enabled

API Configuration:
  Endpoint: https://api.example.com
  Timeout: 30s
  Max Retries: 3

...
```

## Error Scenarios

### Missing Config File

```bash
make test-missing-config
```

Output:
```
Error: config.json not found or not readable
Please ensure config.json exists in the current directory
```

### Invalid JSON

Try editing `config.json` to have invalid JSON syntax:

```json
{
  "app": {
    "name": "test"  # Missing closing brace
```

Run again:
```
Error executing Ruby code:
(eval):XX: syntax error, unexpected end-of-input
```

## Configuration Best Practices

### 1. Validate Required Keys

```ruby
def validate!
  required = ['app.name', 'api.endpoint']
  required.each do |key|
    if get(key).nil?
      raise "Missing required config: #{key}"
    end
  end
end
```

### 2. Provide Defaults

```ruby
def get(key_path, default = nil)
  value = navigate(key_path)
  value.nil? ? default : value
end

# Usage:
timeout = config.get('api.timeout', 30)  # Default 30
```

### 3. Type Checking

```ruby
def get_int(key_path, default = 0)
  value = get(key_path, default)
  value.to_i
end

def get_bool(key_path, default = false)
  value = get(key_path, default)
  value == true || value == 'true'
end
```

### 4. Environment Override

```ruby
def get_with_env(key_path, env_var = nil)
  # Check environment variable first
  if env_var && ENV[env_var]
    return ENV[env_var]
  end

  # Fall back to config file
  get(key_path)
end

# Usage:
api_key = config.get_with_env('api.key', 'API_KEY')
```

## File Paths and Working Directory

Important considerations:

### Relative vs Absolute Paths

```ruby
# Relative to current directory
File.read('config.json')

# Absolute path
File.read('/etc/myapp/config.json')

# Relative to executable location (more complex)
exe_dir = File.dirname($PROGRAM_NAME)
File.read(File.join(exe_dir, 'config.json'))
```

### Working Directory

The binary reads from the **current working directory**:

```bash
# Works
cd 04-filesystem
./read_config

# Fails (config.json not found)
cd ..
./04-filesystem/read_config
```

For production, either:
- Use absolute paths
- Detect executable location
- Document working directory requirement

## Advanced: Multiple Config Sources

Real applications often need:

```ruby
class ConfigLoader
  def self.load_multi(*paths)
    config = {}

    paths.each do |path|
      if File.exist?(path)
        data = JSON.parse(File.read(path))
        config = deep_merge(config, data)
      end
    end

    new(config)
  end

  def deep_merge(hash1, hash2)
    # Recursively merge nested hashes
    # ... implementation ...
  end
end

# Usage:
config = ConfigLoader.load_multi(
  '/etc/myapp/config.json',     # System default
  '~/.myapp/config.json',        # User override
  './config.json'                # Local override
)
```

## Security Considerations

### File Permissions

Check permissions before reading:

```ruby
unless File.readable?('config.json')
  raise "Cannot read config.json (permission denied)"
end
```

### Sensitive Data

Never commit sensitive config:

```bash
# .gitignore
config.json
*.secret.json
.env
```

Provide example config instead:

```bash
cp config.example.json config.json
# Edit config.json with your values
```

### Parsing Untrusted Files

JSON.parse is generally safe, but:
- Limit file size
- Validate structure
- Sanitize values

## Key Takeaways

✅ Use `File.read()` and `File.exist?()` for basic file operations
✅ Always check file existence before reading
✅ Wrap file I/O in error handling (begin/rescue)
✅ Use a ConfigLoader class to encapsulate config logic
✅ Provide defaults and validation for robustness
✅ Consider both C and Ruby error handling
✅ Be aware of working directory dependencies

## Experiments

1. **Add validation**: Modify ConfigLoader to validate required keys
2. **Environment variables**: Add support for `ENV` overrides
3. **Multiple formats**: Try supporting YAML or TOML (with appropriate gems)
4. **Config reloading**: Add method to reload config without restarting
5. **Write config**: Add method to modify and save config back to file

---

**Previous**: [04-gems-json](../04-gems-json/) | **Next**: [06-http-client](../06-http-client/)
