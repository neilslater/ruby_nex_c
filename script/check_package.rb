# frozen_string_literal: true

require 'bundler'
require 'rbconfig'
require 'rubygems/package'
require 'tmpdir'

package = File.expand_path(ARGV.fetch(0))
# Keep this independent of gemspec globs so accidental additions also fail.
expected = %w[
  CHANGELOG.md LICENSE.txt README.md
  ext/foo/extconf.rb ext/foo/foo.c
  ext/foo/foo_vector_lib.c ext/foo/foo_vector_lib.h
  ext/foo/foo_vector_ruby.c ext/foo/foo_vector_ruby.h
  lib/foo.rb lib/foo/version.rb
]
contents = Gem::Package.new(package).contents
abort "Missing package files: #{expected - contents}" unless (expected - contents).empty?
abort "Unexpected package files: #{contents - expected}" unless (contents - expected).empty?

smoke_test = File.expand_path('installed_gem_smoke.rb', __dir__)
Bundler.with_unbundled_env do
  Dir.mktmpdir('foo-package-') do |directory|
    environment = {
      'GEM_HOME' => directory, 'GEM_PATH' => directory,
      'RUBYOPT' => nil, 'RUBYLIB' => nil, 'FOO_NATIVE_MODE' => 'release'
    }
    # Work outside the checkout, with no Bundler activation or source load path.
    system(environment, RbConfig.ruby, '-S', 'gem', 'install', '--local', '--no-document',
           '--ignore-dependencies', package, chdir: directory, exception: true)
    system(environment, RbConfig.ruby, smoke_test, directory, chdir: directory, exception: true)
  end
end
puts "Validated source gem: #{package}"
