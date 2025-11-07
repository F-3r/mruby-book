# Fixed version with proper error handling

puts "=" * 60
puts "Error Handling Patterns in mruby"
puts "=" * 60

# Pattern 1: Basic rescue
def safe_divide(a, b)
  begin
    result = a / b
    puts "#{a} / #{b} = #{result}"
    result
  rescue => e
    puts "Error in division: #{e.message}"
    nil
  end
end

puts "\n1. Basic Rescue:"
safe_divide(10, 2)
safe_divide(10, 0)

# Pattern 2: Rescue with ensure (cleanup)
def read_file_safely(path)
  begin
    puts "\nAttempting to read: #{path}"

    unless File.exist?(path)
      raise "File not found: #{path}"
    end

    content = File.read(path)
    puts "Successfully read #{content.size} bytes"
    content
  rescue => e
    puts "Error: #{e.message}"
    nil
  ensure
    puts "Cleanup complete"
  end
end

puts "\n2. Rescue with Ensure:"
read_file_safely("nonexistent.txt")

# Pattern 3: Specific exception handling
def parse_json_safely(json_string)
  begin
    data = JSON.parse(json_string)
    puts "\nSuccessfully parsed JSON"
    data
  rescue => e
    puts "\nJSON Parse Error: #{e.message}"
    puts "Input was: #{json_string}"
    {}
  end
end

puts "\n3. JSON Parsing:"
parse_json_safely('{"valid": "json"}')
parse_json_safely('{"invalid": json}')

# Pattern 4: Validation before operations
def validate_config(config)
  errors = []

  errors << "Missing 'name'" unless config['name']
  errors << "Missing 'version'" unless config['version']
  errors << "Invalid version" if config['version'] && config['version'].to_i <= 0

  if errors.empty?
    puts "\n4. Validation: Config is valid"
    true
  else
    puts "\n4. Validation: Config is invalid"
    errors.each { |err| puts "  - #{err}" }
    false
  end
end

validate_config({'name' => 'myapp', 'version' => '1.0'})
validate_config({'name' => 'myapp'})

# Pattern 5: Default values
def get_config_value(config, key, default = nil)
  value = config[key]
  if value.nil?
    puts "\n5. Using default for '#{key}': #{default}"
    default
  else
    puts "\n5. Using config value for '#{key}': #{value}"
    value
  end
end

config = {'timeout' => 30}
get_config_value(config, 'timeout', 60)
get_config_value(config, 'retries', 3)

# Pattern 6: Guard clauses
def process_user(user)
  puts "\n6. Processing user with guard clauses..."

  return "Error: User is nil" unless user
  return "Error: Missing name" unless user['name']
  return "Error: Missing email" unless user['email']

  puts "  Valid user: #{user['name']} (#{user['email']})"
  "Success"
end

process_user(nil)
process_user({'name' => 'Alice'})
process_user({'name' => 'Bob', 'email' => 'bob@example.com'})

puts "\n" + "=" * 60
puts "All patterns demonstrated successfully!"
puts "=" * 60
