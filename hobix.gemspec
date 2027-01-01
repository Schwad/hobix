# frozen_string_literal: true

Gem::Specification.new do |s|
  s.name        = 'hobix'
  s.version     = '0.7.0'
  s.platform    = Gem::Platform::RUBY
  s.authors     = ['why the lucky stiff', 'MenTaLguY', 'Hobix revival contributors']
  s.email       = ['why@ruby-lang.org']
  s.homepage    = 'https://github.com/Schwad/hobix'
  s.summary     = 'the white pantsuit of weblahhing'
  s.description = 'Hobix is _why the lucky stiff\'s command-line weblog and static-page tool. ' \
                  'This revival keeps the original character while running on modern Ruby.'
  s.license     = 'MIT'
  s.required_ruby_version = '>= 3.2'

  s.files = Dir.glob('{bin,lib,share,contrib,doc}/**/*') +
            %w[COPYING README README.md Rakefile hobix.gemspec]
  s.bindir      = 'bin'
  s.executables = ['hobix']
  s.require_paths = ['lib']

  s.add_dependency 'RedCloth', '>= 4.3'
  s.add_dependency 'webrick', '>= 1.8'
  s.add_dependency 'xmlrpc', '>= 0.3'
  s.add_dependency 'rexml', '>= 3.2'
  s.add_dependency 'cgi', '>= 0.3'
  s.add_dependency 'dbm', '>= 1.1'
  s.add_dependency 'drb', '>= 2.0'
  s.add_dependency 'base64', '>= 0.1'
  s.add_dependency 'net-ftp', '>= 0.2'
  s.add_dependency 'erb', '>= 4.0'

  s.add_development_dependency 'rake', '>= 13.0'
  s.add_development_dependency 'minitest', '>= 5.0'
end
