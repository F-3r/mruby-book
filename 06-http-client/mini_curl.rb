# Mini Curl - Simple HTTP Client in mruby
#
# This demonstrates making HTTP requests and handling responses
# Similar to curl but much simpler

# Simple HTTP Client wrapper
class MiniCurl
  def initialize
    @default_timeout = 30
  end

  def get(url, headers = {})
    puts "GET #{url}"

    # Create HTTP request
    http = SimpleHttp.new(url, {})

    # Add custom headers if provided
    headers.each do |key, value|
      http.set_header(key, value)
    end

    # Make the request
    response = http.request('GET')

    # Return response object
    {
      'status' => response.code,
      'headers' => parse_headers(response.header),
      'body' => response.body
    }
  rescue => e
    {
      'error' => e.message,
      'status' => 0
    }
  end

  def post(url, data, headers = {})
    puts "POST #{url}"

    # Create HTTP request
    http = SimpleHttp.new(url, {})

    # Add headers
    headers.each do |key, value|
      http.set_header(key, value)
    end

    # Make POST request
    response = http.request('POST', data)

    {
      'status' => response.code,
      'headers' => parse_headers(response.header),
      'body' => response.body
    }
  rescue => e
    {
      'error' => e.message,
      'status' => 0
    }
  end

  private

  def parse_headers(header_string)
    # Simple header parsing
    headers = {}
    return headers unless header_string

    header_string.split("\r\n").each do |line|
      if line.include?(':')
        key, value = line.split(':', 2)
        headers[key.strip] = value.strip
      end
    end

    headers
  end
end

# Command-line interface
if ARGV.length == 0
  puts "Usage: mini_curl <url> [output_file]"
  puts ""
  puts "Examples:"
  puts "  mini_curl https://api.github.com"
  puts "  mini_curl https://httpbin.org/json output.json"
  exit 1
end

url = ARGV[0]
output_file = ARGV[1]

puts "=" * 60
puts "Mini Curl - mruby HTTP Client"
puts "=" * 60
puts ""

# Create client
client = MiniCurl.new

# Make request
response = client.get(url, {
  'User-Agent' => 'mruby-mini-curl/1.0',
  'Accept' => 'application/json'
})

# Check for errors
if response['error']
  puts "ERROR: #{response['error']}"
  exit 1
end

# Display response info
puts "Status: #{response['status']}"
puts ""

# Display some headers
interesting_headers = ['content-type', 'content-length', 'server', 'date']
puts "Headers:"
interesting_headers.each do |header|
  if response['headers'][header]
    puts "  #{header}: #{response['headers'][header]}"
  end
end
puts ""

# Handle response body
body = response['body']

if output_file
  # Save to file
  File.write(output_file, body)
  puts "Response saved to: #{output_file}"
  puts "Size: #{body.size} bytes"
else
  # Display to stdout
  puts "Response Body:"
  puts "-" * 60

  # Try to pretty-print JSON
  begin
    data = JSON.parse(body)
    puts JSON.pretty_generate(data)
  rescue
    # Not JSON, just print as-is
    puts body
  end
end

puts ""
puts "=" * 60
puts "Request completed successfully!"
puts "=" * 60
