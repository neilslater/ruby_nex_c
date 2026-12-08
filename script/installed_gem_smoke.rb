# frozen_string_literal: true

require 'rbconfig'
require 'foo'

installation = "#{File.realpath(ARGV.fetch(0))}/"
features = ['foo.rb', 'foo/version.rb', "foo/foo.#{RbConfig::CONFIG.fetch('DLEXT')}"]
features.each do |feature|
  path = $LOADED_FEATURES.find { |loaded| loaded.end_with?("/#{feature}") }
  abort "Loaded #{feature} outside the isolated installation: #{path.inspect}" unless
    path && File.realpath(path).start_with?(installation)

  puts "Loaded #{path}"
end

abort 'Foo.ruby_test failed' unless Foo.ruby_test == 42
abort 'Foo.ext_test failed' unless Foo.ext_test == 8093
abort 'Foo::Vector failed' unless (Foo::Vector.new(3, 4, 0).magnitude - 5.0).abs < 1e-12
