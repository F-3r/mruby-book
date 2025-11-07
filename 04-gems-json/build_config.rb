# mruby Build Configuration
#
# This file tells mruby which features (gems) to compile into your custom build.
# Think of it as a "compile-time Gemfile" - gems are baked into the mruby binary,
# not loaded at runtime.

MRuby::Build.new do |conf|
  # Toolchain - Use GCC (or clang on macOS)
  # Other options: :clang, :gcc, :visualcpp, :android
  if ENV['OS'] == 'Windows_NT'
    conf.toolchain :visualcpp
  else
    conf.toolchain :gcc
  end

  # Enable C++11 for gems that need it
  conf.enable_cxx_abi

  # Core Tools
  # These create the mruby, mrbc, and mirb executables
  conf.gem core: 'mruby-bin-mruby'
  conf.gem core: 'mruby-bin-mirb'
  conf.gem core: 'mruby-bin-mrbc'

  # JSON Support - This is what we're adding!
  # mruby-simplejson is a lightweight JSON parser/generator
  # Alternative: conf.gem github: 'mattn/mruby-json' (more features, larger)
  conf.gem github: 'mattn/mruby-json'

  # Basic Gems (recommended for most projects)
  conf.gem core: 'mruby-sprintf'     # String formatting (printf-style)
  conf.gem core: 'mruby-print'       # print/puts methods
  conf.gem core: 'mruby-math'        # Math module
  conf.gem core: 'mruby-enum-ext'    # Extended Enumerable methods
  conf.gem core: 'mruby-string-ext'  # Extended String methods
  conf.gem core: 'mruby-numeric-ext' # Extended Numeric methods
  conf.gem core: 'mruby-array-ext'   # Extended Array methods
  conf.gem core: 'mruby-hash-ext'    # Extended Hash methods
  conf.gem core: 'mruby-time'        # Time class
  conf.gem core: 'mruby-struct'      # Struct class
  conf.gem core: 'mruby-compiler'    # Ruby compiler (needed for some features)

  # Test framework (optional, useful for development)
  conf.gem core: 'mruby-test'

  # Compiler and Linker settings
  conf.cc do |cc|
    # Optimization flags
    cc.flags << '-O3'

    # Debug symbols (comment out for production)
    cc.flags << '-g'

    # Warnings
    cc.flags << '-Wall'

    # Uncomment to see all warnings
    # cc.flags << '-Wextra'
  end

  conf.linker do |linker|
    # Link flags can go here if needed
  end

  # Enable assertions for development
  # conf.enable_debug
end

# Cross-compilation example (optional)
# Uncomment to build for different platforms
#
# MRuby::CrossBuild.new('x86_64-apple-darwin') do |conf|
#   conf.toolchain :clang
#   conf.gem github: 'mattn/mruby-json'
#   # ... other gems ...
# end
