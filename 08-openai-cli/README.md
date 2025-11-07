# Section 7: OpenAI CLI Tool - Putting It All Together

## The Grand Finale

This is it - the complete OpenAI CLI tool that demonstrates everything we've learned throughout this tutorial:

✅ **Section 1**: Ruby syntax and mruby fundamentals
✅ **Section 2**: Compiling to native binaries with C wrappers
✅ **Section 3**: Using mrbgems (JSON)
✅ **Section 4**: Reading configuration from files
✅ **Section 5**: Making HTTP requests and handling ARGV
✅ **Section 6**: Comprehensive error handling

## Architecture Overview

Our CLI tool consists of three main components:

```
┌─────────────────────────────────────────┐
│         main.c (C Wrapper)              │
│  - Initialize mruby VM                  │
│  - Set up ARGV                          │
│  - Load bytecode modules                │
│  - Handle errors                        │
└─────────────────┬───────────────────────┘
                  │
      ┌───────────┴───────────┐
      │                       │
┌─────▼──────────┐  ┌────────▼────────┐
│ openai_client  │  │   cli.rb        │
│    .rb         │  │                 │
│ - API client   │  │ - Parse args    │
│ - HTTP POST    │  │ - Load config   │
│ - Parse JSON   │  │ - Display UI    │
└────────────────┘  └─────────────────┘
```

## Component Breakdown

### 1. OpenAI Client (openai_client.rb)

The `OpenAIClient` class handles API communication:

```ruby
client = OpenAIClient.new(api_key, 'gpt-3.5-turbo')
result = client.chat("Explain mruby")
```

**Key features:**
- Builds proper Chat Completion API requests
- Handles HTTP POST with authentication
- Parses JSON responses
- Extracts message content from nested structure
- Comprehensive error handling

**The API request structure:**

```json
{
  "model": "gpt-3.5-turbo",
  "messages": [
    {"role": "system", "content": "You are helpful"},
    {"role": "user", "content": "The user's prompt"}
  ],
  "max_tokens": 500,
  "temperature": 0.7
}
```

**The response structure:**

```json
{
  "choices": [
    {
      "message": {
        "role": "assistant",
        "content": "The AI's response"
      }
    }
  ],
  "usage": {
    "prompt_tokens": 10,
    "completion_tokens": 20,
    "total_tokens": 30
  }
}
```

### 2. CLI Interface (cli.rb)

The command-line interface that ties everything together:

**Key functions:**
- `load_config()` - Reads config.json with API key
- `parse_args()` - Handles command-line arguments
- `get_prompt()` - Gets prompt from argument or file
- `display_response()` - Shows results or saves to file

**Argument parsing:**

```ruby
options = {
  'prompt' => 'Direct prompt',
  'file' => 'path/to/prompt.txt',
  'system' => 'System message',
  'output' => 'response.txt'
}
```

### 3. C Wrapper (main.c)

Production-ready C wrapper with best practices:

```c
// 1. Initialize mruby
mrb = mrb_open_core(mrb_default_context(), NULL);

// 2. Set up ARGV (critical!)
setup_argv(mrb, argc - 1, argv + 1);

// 3. Load modules in order
mrb_load_irep(mrb, openai_client_bytecode);
mrb_load_irep(mrb, cli_bytecode);

// 4. Check for errors (critical!)
if (mrb->exc) {
  mrb_print_error(mrb);
  exit_code = EXIT_FAILURE;
}

// 5. Clean up
mrb_close(mrb);
```

## Building the Tool

### Step 1: Build Custom mruby

```bash
# Clone and build with our configuration
make build-mruby
```

This builds mruby with:
- JSON parsing (mruby-json)
- HTTP client (mruby-simplehttprequest)
- All standard library extensions

Takes a few minutes - grab coffee!

### Step 2: Configure API Key

Edit `config.json`:

```json
{
  "openai": {
    "api_key": "sk-your-actual-api-key-here",
    "model": "gpt-3.5-turbo",
    "max_tokens": 500,
    "temperature": 0.7
  }
}
```

Get your API key from: https://platform.openai.com/api-keys

### Step 3: Build the CLI

```bash
# Compile to native binary
make

# You should see:
# Built successfully: openai-cli
```

## Using the CLI

### Basic Usage

```bash
# Simple prompt
./openai-cli "Explain mruby in one sentence"

# With system message
./openai-cli --system "You are a Ruby expert" "What is mruby?"

# From file
echo "Write a haiku about programming" > prompt.txt
./openai-cli --file prompt.txt

# Save response to file
./openai-cli "Tell me a joke" --output joke.txt
```

### Command-Line Options

```
Usage:
  openai-cli <prompt>
  openai-cli --file <file>

Options:
  -f, --file <path>     Read prompt from file
  -s, --system <msg>    Set system message
  -o, --output <path>   Write response to file
  -h, --help            Show help
```

### Example Session

```bash
$ ./openai-cli "What is mruby and why would I use it?"

============================================================
OpenAI CLI Tool
============================================================

Prompt: What is mruby and why would I use it?

Sending request to OpenAI...

============================================================
Response:
============================================================
mruby is a lightweight implementation of the Ruby programming
language designed for embedding in applications. Unlike standard
Ruby (CRuby/MRI), mruby has a smaller footprint and can be
compiled into applications as a scripting engine.

You would use mruby when:
1. You need Ruby syntax in embedded systems
2. You want a scriptable configuration system
3. You're building games or applications that need scripting
4. You want a single binary with no runtime dependencies

The main trade-off is that mruby has a minimal standard library,
so you compile in only the features you need via mrbgems.

------------------------------------------------------------
Model: gpt-3.5-turbo-0125
Tokens: 145 (prompt: 15, completion: 130)
------------------------------------------------------------
```

## Understanding the Code Flow

Let's trace a complete request:

### 1. Initialization (main.c)

```c
mrb = mrb_open_core(...)           // Start mruby VM
setup_argv(mrb, argc, argv)        // Pass arguments
mrb_load_irep(mrb, client_code)    // Load OpenAIClient class
mrb_load_irep(mrb, cli_code)       // Run CLI
```

### 2. Configuration Loading (cli.rb)

```ruby
config = load_config()             // Read config.json
api_key = config['openai']['api_key']
```

### 3. Argument Parsing (cli.rb)

```ruby
options = parse_args()             // Parse ARGV
prompt = get_prompt(options)       // Get prompt text
```

### 4. API Request (openai_client.rb)

```ruby
client = OpenAIClient.new(api_key)
result = client.chat(prompt)       // Make HTTP POST
```

### 5. HTTP Communication

```ruby
http = SimpleHttp.new(url, {})
http.set_header('Authorization', "Bearer #{api_key}")
http.set_header('Content-Type', 'application/json')
response = http.request('POST', json_payload)
```

### 6. Response Parsing

```ruby
data = JSON.parse(response['body'])
content = data['choices'][0]['message']['content']
```

### 7. Display Results

```ruby
display_response(result)           // Show to user
```

## Error Handling

The CLI handles multiple error scenarios:

### 1. Missing Config

```
Error: Configuration file not found: config.json
Please create config.json with your OpenAI API key
```

### 2. Invalid API Key

```
============================================================
ERROR: API error: Incorrect API key provided
============================================================
```

### 3. Network Errors

```
============================================================
ERROR: Network error: Connection timed out
============================================================
```

### 4. Missing Arguments

```
Error: Must provide prompt or --file

Usage:
  openai-cli <prompt>
  ...
```

### 5. File Not Found

```
Error: File not found: prompt.txt
```

## Advanced Usage

### System Messages

System messages set the AI's behavior:

```bash
# Make it concise
./openai-cli --system "Answer in one sentence" "What is Ruby?"

# Make it technical
./openai-cli --system "You are a systems programmer" "Explain malloc"

# Make it creative
./openai-cli --system "You are a poet" "Describe coding"
```

### Batch Processing

Process multiple prompts:

```bash
# Create prompts file
cat > prompts.txt << EOF
Explain closures
Explain lambdas
Explain blocks
EOF

# Process each line
while read -r prompt; do
  ./openai-cli "$prompt" --output "answer_$i.txt"
  i=$((i+1))
done < prompts.txt
```

### Configuration Tuning

Adjust `config.json` for different behaviors:

```json
{
  "openai": {
    "model": "gpt-4",           // Use GPT-4 (more expensive)
    "max_tokens": 1000,         // Longer responses
    "temperature": 0.3,         // More focused (0.0-2.0)
    "api_url": "..."            // Custom endpoint
  }
}
```

**Temperature guide:**
- `0.0-0.3`: Focused, deterministic
- `0.7`: Balanced (default)
- `1.0-2.0`: Creative, random

## Production Deployment

### Build Optimized Binary

```bash
# Strip debug symbols, optimize size
make production

# Check size
ls -lh openai-cli
```

### Install System-Wide

```bash
# Copy to /usr/local/bin
make install

# Now usable from anywhere
openai-cli "Hello"
```

### Cross-Compilation

Build for different platforms:

```ruby
# In build_config.rb
MRuby::CrossBuild.new('x86_64-apple-darwin') do |conf|
  conf.toolchain :clang
  # ... same gems ...
end
```

Then:

```bash
cd mruby
rake
# Binary in build/x86_64-apple-darwin/bin/
```

### Distribution

Your binary is self-contained:

```bash
# Copy just the binary
cp openai-cli /destination/

# User needs only:
# 1. The binary
# 2. config.json

# No Ruby installation required!
# No gem dependencies!
```

## Security Considerations

### API Key Protection

**Don't commit config.json:**

```bash
# .gitignore
config.json
*.key
.env
```

Provide template instead:

```bash
cp config.json config.example.json
# Commit config.example.json, not config.json
```

### Environment Variables

Alternative to config file:

```ruby
api_key = ENV['OPENAI_API_KEY'] || config['openai']['api_key']
```

Usage:

```bash
export OPENAI_API_KEY="sk-..."
./openai-cli "Hello"
```

### Input Validation

The CLI validates:
- API key presence
- File existence
- Prompt length
- JSON format

Add more validation as needed:

```ruby
if prompt.length > 10000
  puts "Error: Prompt too long (max 10000 chars)"
  exit 1
end
```

## Troubleshooting

### "SimpleHttp not found"

You're using standard mruby. Build custom mruby:

```bash
make build-mruby
```

### "ARGV not defined"

Missing ARGV setup in C code. Check `main.c` has `setup_argv()`.

### "API key invalid"

1. Check `config.json` has correct key
2. Verify key at https://platform.openai.com/api-keys
3. Check for extra spaces or quotes

### "Network timeout"

1. Check internet connection
2. Try increasing timeout in SimpleHttp
3. Verify API endpoint URL

### Binary size too large

```bash
# Current size
ls -lh openai-cli

# Strip symbols
strip openai-cli

# Check difference
ls -lh openai-cli

# Use -Os instead of -O3 in build_config.rb
```

## Extending the CLI

### Add More Models

```ruby
models = {
  'fast' => 'gpt-3.5-turbo',
  'smart' => 'gpt-4',
  'cheap' => 'gpt-3.5-turbo-16k'
}

# Usage: --model fast
```

### Add Streaming

Modify to stream responses token-by-token (requires different gem).

### Add Conversation History

Store messages and send context:

```ruby
history = load_history()
history << {'role' => 'user', 'content' => prompt}
client.chat_with_history(history)
```

### Add Cost Tracking

Track token usage:

```ruby
total_tokens = result['usage']['total_tokens']
cost = calculate_cost(total_tokens, model)
puts "Cost: $#{cost}"
```

## Key Takeaways

✅ Combines all tutorial concepts into one tool
✅ Production-ready error handling
✅ Clean architecture (client, CLI, wrapper)
✅ Self-contained binary with no dependencies
✅ Secure API key handling
✅ Comprehensive argument parsing
✅ File I/O for prompts and responses
✅ HTTP POST with JSON payloads
✅ Token usage tracking

## What You've Learned

By completing this tutorial, you've built a real-world CLI tool and learned:

1. **mruby fundamentals** - How it differs from MRI Ruby
2. **Build system** - Custom mruby builds with mrbgems
3. **C integration** - Embedding mruby in C applications
4. **Bytecode compilation** - From Ruby source to C arrays
5. **Error handling** - Critical importance of checking exceptions
6. **HTTP clients** - Making API requests
7. **JSON parsing** - Working with API responses
8. **File I/O** - Configuration and data files
9. **CLI design** - Argument parsing and user experience
10. **Production deployment** - Building distributable binaries

## Next Steps

- [ ] Add more OpenAI API endpoints (images, embeddings)
- [ ] Support other AI APIs (Anthropic, Cohere)
- [ ] Add conversation history
- [ ] Implement streaming responses
- [ ] Create a REPL mode
- [ ] Add shell completion
- [ ] Write tests
- [ ] Document the API
- [ ] Publish your tool!

Congratulations! You've completed the mruby zero-to-hero tutorial! 🎉

---

**Previous**: [07-debugging](../07-debugging/) | **Return to**: [Main README](../README.md)
