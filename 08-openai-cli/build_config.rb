# Complete mruby Build Configuration for OpenAI CLI
#
# This is our final, production-ready configuration that includes
# everything we've learned: JSON, HTTP, File I/O, and more.

MRuby::Build.new do |conf|
  # Toolchain
  if ENV['OS'] == 'Windows_NT'
    conf.toolchain :visualcpp
  else
    conf.toolchain :gcc
  end

  conf.enable_cxx_abi

  # Core Tools
  conf.gem core: 'mruby-bin-mruby'
  conf.gem core: 'mruby-bin-mirb'
  conf.gem core: 'mruby-bin-mrbc'

  # Essential Functionality
  conf.gem github: 'mattn/mruby-json'                    # JSON parsing
  conf.gem github: 'matsumotory/mruby-simplehttprequest' # HTTP client

  # Standard Library Extensions
  conf.gem core: 'mruby-sprintf'     # printf-style formatting
  conf.gem core: 'mruby-print'       # puts/print
  conf.gem core: 'mruby-math'        # Math module
  conf.gem core: 'mruby-time'        # Time class
  conf.gem core: 'mruby-struct'      # Struct class
  conf.gem core: 'mruby-compiler'    # Ruby compiler

  # Collection Extensions
  conf.gem core: 'mruby-enum-ext'    # Extended Enumerable
  conf.gem core: 'mruby-string-ext'  # Extended String
  conf.gem core: 'mruby-numeric-ext' # Extended Numeric
  conf.gem core: 'mruby-array-ext'   # Extended Array
  conf.gem core: 'mruby-hash-ext'    # Extended Hash

  # Error Handling
  conf.gem core: 'mruby-error'       # Better error messages

  # Production Build Settings
  conf.cc do |cc|
    # Optimization for size and speed
    cc.flags << '-O3'

    # Remove debug symbols for production
    # Uncomment for development:
    # cc.flags << '-g'

    # Warnings
    cc.flags << '-Wall'
  end

  conf.linker do |linker|
    # Production linker flags
  end

  # Disable debug for production
  # Uncomment for development:
  # conf.enable_debug
end
