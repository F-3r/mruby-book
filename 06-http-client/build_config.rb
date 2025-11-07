# mruby Build Configuration with HTTP Support
#
# This extends our previous config to add HTTP client capability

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

  # JSON Support (needed for API responses)
  conf.gem github: 'mattn/mruby-json'

  # HTTP Client
  # There are several options for HTTP in mruby:
  #
  # 1. mruby-simplehttprequest - Minimal, no dependencies
  #    conf.gem github: 'matsumotory/mruby-simplehttprequest'
  #
  # 2. mruby-httprequest - More features, requires curl
  #    conf.gem github: 'monochromegane/mruby-httprequest'
  #
  # 3. mruby-http - Full-featured, larger
  #    conf.gem github: 'mattn/mruby-http'
  #
  # We'll use mruby-simplehttprequest for minimal dependencies
  conf.gem github: 'matsumotory/mruby-simplehttprequest'

  # Basic Gems
  conf.gem core: 'mruby-sprintf'
  conf.gem core: 'mruby-print'
  conf.gem core: 'mruby-math'
  conf.gem core: 'mruby-enum-ext'
  conf.gem core: 'mruby-string-ext'
  conf.gem core: 'mruby-numeric-ext'
  conf.gem core: 'mruby-array-ext'
  conf.gem core: 'mruby-hash-ext'
  conf.gem core: 'mruby-time'
  conf.gem core: 'mruby-struct'
  conf.gem core: 'mruby-compiler'

  # Compiler settings
  conf.cc do |cc|
    cc.flags << '-O3'
    cc.flags << '-g'
    cc.flags << '-Wall'
  end
end
