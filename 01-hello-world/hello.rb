# Simple Hello World in mruby
# This demonstrates basic Ruby syntax that works in mruby

puts "Hello from mruby!"

# mruby supports most Ruby syntax
name = "Developer"
puts "Welcome, #{name}!"

# Arrays and basic methods work
languages = ["Ruby", "mruby", "C"]
puts "Languages: #{languages.join(", ")}"

# Methods work as expected
def greet(name)
  "Hello, #{name}! Ready to learn mruby?"
end

puts greet("World")

# Note: Unlike standard Ruby (MRI), mruby doesn't have:
# - require/load (no runtime loading)
# - Most of the standard library
# - RubyGems at runtime
# Everything must be compiled in!
