# This file contains intentional errors for debugging demonstration

puts "Starting broken example..."

# Error 1: Undefined constant
# This will fail but might fail silently without proper error handling!
def test_undefined_constant
  puts "Testing undefined constant..."
  UNDEFINED_CONSTANT
end

# Error 2: Method doesn't exist
def test_no_method
  puts "Testing undefined method..."
  "hello".nonexistent_method
end

# Error 3: Type error
def test_type_error
  puts "Testing type error..."
  5 + "string"
end

# Error 4: Nil error
def test_nil_error
  puts "Testing nil access..."
  data = nil
  data['key']
end

# Uncomment one of these to test different errors:
# test_undefined_constant
# test_no_method
# test_type_error
# test_nil_error

puts "If you see this, uncomment one of the test functions above"
