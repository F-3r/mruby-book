# JSON Parsing and Generation in mruby
#
# This demonstrates using the JSON gem compiled into mruby

puts "=" * 60
puts "mruby JSON Example"
puts "=" * 60

# Parse JSON string to Ruby object
json_string = '{"name": "mruby", "version": 3.3, "tags": ["embedded", "lightweight"]}'
puts "\nParsing JSON:"
puts "  Input: #{json_string}"

data = JSON.parse(json_string)
puts "  Parsed: #{data.inspect}"
puts "  Name: #{data['name']}"
puts "  Version: #{data['version']}"
puts "  Tags: #{data['tags'].join(', ')}"

# Generate JSON from Ruby object
puts "\nGenerating JSON:"

user = {
  'username' => 'rubyist',
  'email' => 'ruby@example.com',
  'active' => true,
  'projects' => ['mruby', 'cruby'],
  'stats' => {
    'repos' => 42,
    'stars' => 1337
  }
}

puts "  Ruby object: #{user.inspect}"
json_output = JSON.generate(user)
puts "  JSON output: #{json_output}"

# Pretty print JSON
puts "\nPretty JSON:"
puts JSON.pretty_generate(user)

# Working with arrays
puts "\n" + "=" * 60
puts "Working with JSON Arrays"
puts "=" * 60

languages = [
  {'name' => 'Ruby', 'year' => 1995},
  {'name' => 'mruby', 'year' => 2012},
  {'name' => 'JavaScript', 'year' => 1995}
]

json_array = JSON.generate(languages)
puts "\nLanguages as JSON:"
puts json_array

parsed = JSON.parse(json_array)
puts "\nParsed back to Ruby:"
parsed.each do |lang|
  puts "  - #{lang['name']} (#{lang['year']})"
end

# Handling nested structures
puts "\n" + "=" * 60
puts "Nested JSON Structures"
puts "=" * 60

api_response = {
  'status' => 'success',
  'data' => {
    'users' => [
      {'id' => 1, 'name' => 'Alice'},
      {'id' => 2, 'name' => 'Bob'}
    ],
    'total' => 2
  },
  'meta' => {
    'timestamp' => '2024-01-01T00:00:00Z',
    'version' => 'v1'
  }
}

puts "\nAPI Response:"
puts JSON.pretty_generate(api_response)

# Parse and navigate
json_str = JSON.generate(api_response)
response = JSON.parse(json_str)

puts "\nExtracting data:"
puts "  Status: #{response['status']}"
puts "  Total users: #{response['data']['total']}"
puts "  Users:"
response['data']['users'].each do |user|
  puts "    - #{user['name']} (ID: #{user['id']})"
end
puts "  API Version: #{response['meta']['version']}"

puts "\n" + "=" * 60
puts "JSON gem successfully compiled into mruby!"
puts "=" * 60
