# Filesystem Operations and Config Loading in mruby
#
# This demonstrates:
# - Reading files from the filesystem
# - Parsing JSON configuration
# - Error handling for missing files
# - Using configuration in your application

puts "=" * 60
puts "mruby Filesystem & Configuration Example"
puts "=" * 60

# Configuration loader class
class ConfigLoader
  attr_reader :config

  def initialize(path)
    @path = path
    @config = nil
  end

  def load
    # Check if file exists
    unless File.exist?(@path)
      raise "Configuration file not found: #{@path}"
    end

    # Read file contents
    puts "\nReading configuration from: #{@path}"
    content = File.read(@path)
    puts "File size: #{content.size} bytes"

    # Parse JSON
    @config = JSON.parse(content)
    puts "Configuration loaded successfully!"

    self
  end

  def get(key_path)
    # Navigate nested hash using dot notation
    # e.g., "app.name" or "api.endpoint"
    keys = key_path.split('.')
    value = @config

    keys.each do |key|
      value = value[key]
      return nil if value.nil?
    end

    value
  end

  def display
    puts "\n" + "=" * 60
    puts "Configuration Summary"
    puts "=" * 60
    puts JSON.pretty_generate(@config)
  end
end

# Main program
begin
  # Load configuration
  loader = ConfigLoader.new('config.json')
  loader.load
  loader.display

  # Access configuration values
  puts "\n" + "=" * 60
  puts "Using Configuration Values"
  puts "=" * 60

  app_name = loader.get('app.name')
  app_version = loader.get('app.version')
  debug_mode = loader.get('app.debug')

  puts "\nApplication Information:"
  puts "  Name: #{app_name}"
  puts "  Version: #{app_version}"
  puts "  Debug Mode: #{debug_mode ? 'enabled' : 'disabled'}"

  api_endpoint = loader.get('api.endpoint')
  api_timeout = loader.get('api.timeout')
  api_retries = loader.get('api.retries')

  puts "\nAPI Configuration:"
  puts "  Endpoint: #{api_endpoint}"
  puts "  Timeout: #{api_timeout}s"
  puts "  Max Retries: #{api_retries}"

  log_level = loader.get('logging.level')
  log_output = loader.get('logging.output')

  puts "\nLogging:"
  puts "  Level: #{log_level}"
  puts "  Output: #{log_output}"

  cache_enabled = loader.get('features.cache_enabled')
  max_connections = loader.get('features.max_connections')
  formats = loader.get('features.supported_formats')

  puts "\nFeatures:"
  puts "  Cache: #{cache_enabled ? 'enabled' : 'disabled'}"
  puts "  Max Connections: #{max_connections}"
  puts "  Supported Formats: #{formats.join(', ')}"

  # Simulate using config in application logic
  puts "\n" + "=" * 60
  puts "Application Logic"
  puts "=" * 60

  puts "\nInitializing #{app_name} v#{app_version}..."

  if debug_mode
    puts "[DEBUG] Debug mode is active"
    puts "[DEBUG] Connecting to: #{api_endpoint}"
  end

  puts "Configuring API client..."
  puts "  - Endpoint: #{api_endpoint}"
  puts "  - Timeout: #{api_timeout}s"
  puts "  - Retries: #{api_retries}"

  if cache_enabled
    puts "Cache enabled with #{max_connections} max connections"
  end

  puts "\nReady to process #{formats.join(', ')} formats"
  puts "\n#{app_name} initialized successfully!"

rescue => e
  # Error handling
  puts "\n" + "!" * 60
  puts "ERROR: #{e.message}"
  puts "!" * 60
  exit 1
end

puts "\n" + "=" * 60
puts "Configuration loaded and used successfully!"
puts "=" * 60
