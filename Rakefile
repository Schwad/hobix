# frozen_string_literal: true

require 'bundler/gem_tasks'
require 'rake/testtask'

Rake::TestTask.new(:test) do |t|
  t.libs << 'test'
  t.libs << 'lib'
  t.pattern = 'test/**/test_*.rb'
  t.warning = false
end

desc 'Regenerate the sample school weblog into a temporary directory'
task :school do
  ruby '-Ilib', '-rhobix', '-e', 'Hobix::Weblog.load("school/hobix.yaml").regenerate'
end

task default: :test
