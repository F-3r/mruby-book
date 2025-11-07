# Example for using mrdb debugger
#
# Run with: mrdb debug_example.rb
# Or compile with -g and debug the binary: mrdb -b debug_example

def fibonacci(n)
  return n if n <= 1

  # Set breakpoint here to inspect values
  fib_prev = fibonacci(n - 1)
  fib_prev2 = fibonacci(n - 2)

  fib_prev + fib_prev2
end

def calculate_series(max)
  results = []

  (0..max).each do |i|
    value = fibonacci(i)
    results << value
    puts "fibonacci(#{i}) = #{value}"
  end

  results
end

puts "Fibonacci Series Calculator"
puts "=" * 40

# Try debugging this
calculate_series(10)

puts "=" * 40
puts "Done!"
