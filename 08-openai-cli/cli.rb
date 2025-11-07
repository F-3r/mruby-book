# OpenAI CLI Tool
#
# Command-line interface for OpenAI API
# Brings together everything we've learned

# Load configuration
def load_config(path = 'config.json')
  unless File.exist?(path)
    puts "Error: Configuration file not found: #{path}"
    puts "Please create config.json with your OpenAI API key"
    puts ""
    puts "Example config.json:"
    puts '{'
    puts '  "openai": {'
    puts '    "api_key": "sk-...",'
    puts '    "model": "gpt-3.5-turbo"'
    puts '  }'
    puts '}'
    exit 1
  end

  content = File.read(path)
  JSON.parse(content)
rescue => e
  puts "Error loading config: #{e.message}"
  exit 1
end

# Parse command-line arguments
def parse_args
  if ARGV.empty?
    show_usage
    exit 1
  end

  options = {
    'prompt' => nil,
    'file' => nil,
    'system' => nil,
    'output' => nil
  }

  i = 0
  while i < ARGV.length
    arg = ARGV[i]

    case arg
    when '-f', '--file'
      i += 1
      options['file'] = ARGV[i]
    when '-s', '--system'
      i += 1
      options['system'] = ARGV[i]
    when '-o', '--output'
      i += 1
      options['output'] = ARGV[i]
    when '-h', '--help'
      show_usage
      exit 0
    else
      # Assume it's the prompt
      options['prompt'] = arg
    end

    i += 1
  end

  # Validate
  unless options['prompt'] || options['file']
    puts "Error: Must provide prompt or --file"
    puts ""
    show_usage
    exit 1
  end

  options
end

# Show usage information
def show_usage
  puts "OpenAI CLI - mruby Edition"
  puts ""
  puts "Usage:"
  puts "  openai-cli <prompt>"
  puts "  openai-cli --file <file>"
  puts ""
  puts "Options:"
  puts "  -f, --file <path>     Read prompt from file"
  puts "  -s, --system <msg>    Set system message"
  puts "  -o, --output <path>   Write response to file"
  puts "  -h, --help            Show this help"
  puts ""
  puts "Examples:"
  puts "  openai-cli 'Explain mruby in one sentence'"
  puts "  openai-cli --file prompt.txt --output response.txt"
  puts "  openai-cli --system 'You are a Ruby expert' 'What is mruby?'"
end

# Get the prompt text
def get_prompt(options)
  if options['file']
    unless File.exist?(options['file'])
      puts "Error: File not found: #{options['file']}"
      exit 1
    end

    File.read(options['file'])
  else
    options['prompt']
  end
end

# Display response
def display_response(result, output_file = nil)
  if result['success']
    content = result['content']

    if output_file
      # Write to file
      File.write(output_file, content)
      puts "Response saved to: #{output_file}"
    else
      # Display to stdout
      puts ""
      puts "=" * 60
      puts "Response:"
      puts "=" * 60
      puts content
      puts ""
    end

    # Show usage stats
    if result['usage']
      usage = result['usage']
      puts "-" * 60
      puts "Model: #{result['model']}"
      puts "Tokens: #{usage['total_tokens']} (prompt: #{usage['prompt_tokens']}, completion: #{usage['completion_tokens']})"
      puts "-" * 60
    end
  else
    puts ""
    puts "!" * 60
    puts "ERROR: #{result['error']}"
    puts "!" * 60

    if result['body']
      puts ""
      puts "Response body:"
      puts result['body']
    end

    exit 1
  end
end

# Main program
begin
  puts "=" * 60
  puts "OpenAI CLI Tool"
  puts "=" * 60
  puts ""

  # Load configuration
  config = load_config()

  # Parse arguments
  options = parse_args()

  # Get API key from config
  api_key = config['openai']['api_key']
  if api_key == 'YOUR_API_KEY_HERE' || api_key.nil? || api_key.empty?
    puts "Error: Please set your OpenAI API key in config.json"
    exit 1
  end

  # Get prompt
  prompt = get_prompt(options)

  puts "Prompt: #{prompt[0...50]}#{prompt.length > 50 ? '...' : ''}"
  puts ""
  puts "Sending request to OpenAI..."

  # Create client
  client = OpenAIClient.new(
    api_key,
    config['openai']['model'] || 'gpt-3.5-turbo',
    config['openai']['api_url']
  )

  # Set optional parameters
  if config['openai']['max_tokens']
    client.set_max_tokens(config['openai']['max_tokens'])
  end

  if config['openai']['temperature']
    client.set_temperature(config['openai']['temperature'])
  end

  # Make request
  result = client.chat(prompt, options['system'])

  # Display response
  display_response(result, options['output'])

rescue => e
  puts ""
  puts "!" * 60
  puts "Fatal Error: #{e.message}"
  puts "!" * 60

  if e.respond_to?(:backtrace)
    puts ""
    puts "Backtrace:"
    puts e.backtrace.join("\n") if e.backtrace
  end

  exit 1
end
