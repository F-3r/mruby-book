# This Ruby code will be compiled to bytecode and embedded in a C program

puts "=" * 50
puts "Hello from compiled mruby!"
puts "=" * 50

def factorial(n)
  return 1 if n <= 1
  n * factorial(n - 1)
end

puts "\nCalculating factorials:"
(1..10).each do |i|
  puts "  #{i}! = #{factorial(i)}"
end

puts "\nThis is running from a native binary!"
puts "No Ruby interpreter needed at runtime."
