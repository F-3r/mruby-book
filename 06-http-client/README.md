# Section 5: HTTP Client (Mini Curl)

## Making HTTP Requests in mruby

Now we're getting to the exciting part - making HTTP requests! This is essential for building API clients, including our final OpenAI CLI tool.

But first, we need to solve a problem: **mruby has no built-in HTTP support**.

## The HTTP Gem Landscape

Unlike Ruby's standard library which includes `Net::HTTP`, mruby requires third-party gems for HTTP. The ecosystem has several options:

### Available HTTP Gems

| Gem | Description | Dependencies | Best For |
|-----|-------------|--------------|----------|
| **mruby-simplehttprequest** | Minimal HTTP client | None (pure C) | Simple GET/POST, small binaries |
| **mruby-httprequest** | Full-featured client | libcurl | Complex requests, HTTPS |
| **mruby-http** | Complete HTTP library | None | Full HTTP control |
| **mruby-curl** | Curl bindings | libcurl | curl-like interface |

### Which to Choose?

For this tutorial, we use **mruby-simplehttprequest** because:
- ✅ No external dependencies (no need to install libcurl)
- ✅ Small binary size
- ✅ Supports basic GET/POST
- ✅ Good enough for API clients

For production, consider:
- **mruby-httprequest** if you need full HTTPS, cookies, redirects
- **mruby-http** for maximum control
- **mruby-simplehttprequest** for minimal footprint

## Understanding ARGV in mruby

Before we dive into HTTP, notice something important in our C wrapper:

```c
static void setup_argv(mrb_state *mrb, int argc, char *argv[])
{
  mrb_value rb_argv = mrb_ary_new_capa(mrb, argc);

  for (i = 0; i < argc; i++) {
    mrb_ary_push(mrb, rb_argv, mrb_str_new_cstr(mrb, argv[i]));
  }

  mrb_define_global_const(mrb, "ARGV", rb_argv);
}
```

**Why is this necessary?**

Unlike standard Ruby interpreters, mruby **doesn't automatically pass command-line arguments**. The C code must:
1. Create a Ruby Array
2. Populate it with string arguments
3. Define the `ARGV` global constant

Without this, `ARGV` would be undefined, causing a NameError!

This is one of those "gotchas" that trips up new mruby developers. Always remember: **ARGV is not automatic in embedded mruby**.

## The MiniCurl Class

Our HTTP client wraps the SimpleHttp gem with a cleaner interface:

### Making a GET Request

```ruby
client = MiniCurl.new
response = client.get('https://api.github.com', {
  'User-Agent' => 'mruby-mini-curl/1.0',
  'Accept' => 'application/json'
})
```

The `response` hash contains:
- `status` - HTTP status code (200, 404, etc.)
- `headers` - Response headers as a hash
- `body` - Response body as a string
- `error` - Error message if request failed

### Error Handling

HTTP requests can fail in many ways:
- Network timeout
- DNS resolution failure
- Invalid URL
- Server error

Our wrapper catches exceptions and returns an error response:

```ruby
if response['error']
  puts "ERROR: #{response['error']}"
  exit 1
end
```

Always check for errors before using the response!

## Building the HTTP-Enabled mruby

### Step 1: Build Custom mruby

```bash
# Clone mruby and build with HTTP gem
make build-mruby
```

This will:
1. Clone mruby (if not already present)
2. Copy our `build_config.rb`
3. Download mruby-simplehttprequest from GitHub
4. Build mruby with HTTP support

This can take several minutes. Grab coffee!

### Step 2: Build mini_curl

```bash
# Compile the binary
make

# Or just run it
make run
```

## Using Mini Curl

### Basic Usage

```bash
# Display JSON response
./mini_curl https://httpbin.org/json

# Save to file
./mini_curl https://api.github.com output.json
```

### Example: Testing an API

```bash
# Get JSON from httpbin
./mini_curl https://httpbin.org/json
```

Output:
```
============================================================
Mini Curl - mruby HTTP Client
============================================================

GET https://httpbin.org/json
Status: 200

Headers:
  content-type: application/json
  content-length: 429
  server: gunicorn/19.9.0
  date: Mon, 01 Jan 2024 12:00:00 GMT

Response Body:
------------------------------------------------------------
{
  "slideshow": {
    "author": "Yours Truly",
    "date": "date of publication",
    ...
  }
}

============================================================
Request completed successfully!
============================================================
```

### Example: Saving Response

```bash
./mini_curl https://api.github.com/repos/mruby/mruby output.json
```

The response is saved to `output.json` for further processing.

## Behind the Scenes: SimpleHttp Gem

Our MiniCurl class wraps `SimpleHttp`:

```ruby
http = SimpleHttp.new(url, {})
http.set_header('User-Agent', 'mruby')
response = http.request('GET')
```

The gem provides:
- `SimpleHttp.new(url, options)` - Create HTTP client
- `set_header(key, value)` - Add request header
- `request(method, body = nil)` - Make request
- Response object with `code`, `header`, `body`

It's minimal but sufficient for API clients.

## Working with JSON APIs

Most modern APIs return JSON. Our code handles this automatically:

```ruby
# Try to parse as JSON
begin
  data = JSON.parse(body)
  puts JSON.pretty_generate(data)
rescue
  # Not JSON, print as-is
  puts body
end
```

This means JSON responses are pretty-printed, while HTML or plain text is shown raw.

## POST Requests

The `MiniCurl` class supports POST (though not used in the CLI):

```ruby
client = MiniCurl.new
response = client.post('https://httpbin.org/post',
  JSON.generate({'key' => 'value'}),
  {'Content-Type' => 'application/json'}
)
```

This is essential for APIs like OpenAI that require POST requests.

## HTTPS and SSL/TLS

The mruby-simplehttprequest gem:
- ✅ Supports HTTPS on most platforms
- ⚠️ May not verify certificates (depends on build)
- ⚠️ Limited TLS configuration

For production:
- Use mruby-httprequest with libcurl for proper HTTPS
- Or accept the limitations for simple use cases

## Testing the Tool

### Test Normal Request

```bash
make run
```

### Test File Output

```bash
make test-file
```

### Test Error Handling

```bash
make test-error
```

### Test Usage Message

```bash
make test-usage
```

## Common HTTP Patterns

### 1. Retry Logic

```ruby
def get_with_retry(url, max_retries = 3)
  retries = 0

  loop do
    response = get(url)
    return response unless response['error']

    retries += 1
    break if retries >= max_retries

    puts "Retry #{retries}/#{max_retries}..."
    sleep 1
  end

  response
end
```

### 2. Timeout Configuration

```ruby
http = SimpleHttp.new(url, {
  'timeout' => 30  # seconds
})
```

### 3. Custom Headers

```ruby
headers = {
  'Authorization' => "Bearer #{api_key}",
  'Content-Type' => 'application/json',
  'User-Agent' => 'MyApp/1.0'
}

response = client.get(url, headers)
```

### 4. Query Parameters

```ruby
require 'uri'  # If available

def build_url(base, params)
  query = params.map { |k, v| "#{k}=#{v}" }.join('&')
  "#{base}?#{query}"
end

url = build_url('https://api.example.com/search', {
  'q' => 'mruby',
  'limit' => 10
})
```

## Troubleshooting

### "SimpleHttp not found"

You're using standard mruby without the HTTP gem:

```bash
# Build custom mruby
make build-mruby

# Then rebuild mini_curl
make clean
make
```

### Network Timeouts

Increase timeout or check network:

```bash
# Test with curl first
curl -v https://the-failing-url.com

# Check if URL is accessible
ping api.example.com
```

### HTTPS Certificate Errors

Some platforms have issues with HTTPS:

```bash
# Try HTTP instead (if available)
./mini_curl http://httpbin.org/json

# Or build with libcurl-based gem
```

### Binary Size Concerns

HTTP gems increase binary size. Check:

```bash
ls -lh mini_curl

# Compare to previous examples
ls -lh ../02-native-binary/hello
```

For smaller binaries:
- Use `-Os` optimization
- Strip debug symbols: `strip mini_curl`
- Consider mruby-simplehttprequest vs heavier alternatives

## Real-World Usage

Mini curl is useful for:
- ✅ Testing APIs during development
- ✅ Building API clients (like our OpenAI tool)
- ✅ Fetching data in scripts
- ✅ Health checks and monitoring

It's **not** a replacement for production curl:
- ⚠️ Limited HTTP/2 support
- ⚠️ Basic error handling
- ⚠️ Minimal TLS configuration
- ⚠️ No cookie management

## Key Takeaways

✅ mruby needs HTTP gems (no built-in HTTP)
✅ mruby-simplehttprequest is minimal and dependency-free
✅ **ARGV must be manually set up in C code**
✅ Always handle HTTP errors (network, DNS, timeouts)
✅ JSON responses can be parsed and pretty-printed
✅ POST requests work for API calls
✅ HTTPS support varies by gem and platform

## Experiments

1. **Add POST support to CLI**: Accept JSON data as argument
2. **Add more headers**: Support `-H` flag like curl
3. **Response time**: Measure and display request duration
4. **Follow redirects**: Add automatic redirect following
5. **Progress indicator**: Show download progress for large files

---

**Previous**: [05-filesystem](../05-filesystem/) | **Next**: [07-debugging](../07-debugging/)
