# frozen_string_literal: true

require 'minitest/autorun'
require 'fileutils'
require 'tmpdir'
require 'yaml'

ROOT = File.expand_path( '..', __dir__ )
$LOAD_PATH.unshift File.join( ROOT, 'lib' ) unless $LOAD_PATH.include?( File.join( ROOT, 'lib' ) )

module HobixTestHelpers
  def self.with_home
    Dir.mktmpdir( 'hobix-home' ) do |home|
      old_home = ENV['HOME']
      ENV['HOME'] = home
      begin
        yield home
      ensure
        ENV['HOME'] = old_home
      end
    end
  end

  def write_rc( home, extra = {} )
    rc = {
      'username' => 'tester',
      'use editor' => true,
      'post upgen' => true,
      'personal' => {
        'name' => 'Tester McTest',
        'url' => 'http://example.test',
        'email' => 'tester@example.test'
      }
    }.merge( extra )
    File.write( File.join( home, '.hobixrc' ), rc.to_yaml )
    rc
  end

  def run_hobix( home, args, stdin: '', editor: nil )
    env = {
      'HOME' => home,
      'EDITOR' => editor || ENV['EDITOR'] || 'true'
    }
    cmd = [ Gem.ruby, '-I', File.join( ROOT, 'lib' ), File.join( ROOT, 'bin', 'hobix' ), *args ]
    IO.popen( env, cmd, 'r+' ) do |io|
      io.write( stdin )
      io.close_write
      io.read
    end
  end
end
