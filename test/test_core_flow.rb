# frozen_string_literal: true

require_relative 'test_helper'
require 'hobix'

class TestCoreFlow < Minitest::Test
  include HobixTestHelpers

  def test_school_weblog_regenerates_html
    Dir.mktmpdir( 'hobix-school' ) do |dir|
      school = File.join( dir, 'school' )
      FileUtils.cp_r( File.join( ROOT, 'school' ), school )
      weblog = Hobix::Weblog.load( File.join( school, 'hobix.yaml' ) )
      weblog.regenerate
      index = File.read( File.join( school, 'htdocs', 'index.html' ) )
      assert_includes index, 'hobix&you!! feel yeah!!'
      assert_includes index, 'For Glueness Sakes'
      assert File.exist?( File.join( school, 'htdocs', 'ABokononistAsks.html' ) )
      assert File.exist?( File.join( school, 'htdocs', 'index.xml' ) )
      assert File.exist?( File.join( school, 'htdocs', 'index.atom' ) )
    end
  end

  def test_library_can_save_entries_and_build_a_new_blog
    Dir.mktmpdir( 'hobix-lib' ) do |dir|
      blog = File.join( dir, 'fresh' )
      FileUtils.makedirs( blog )
      FileUtils.cp_r( Dir.glob( File.join( Hobix::SHARE_PATH, 'default-blog', '*' ) ), blog )
      yaml = File.join( blog, 'hobix.yaml' )
      weblog = Hobix::Weblog.load( yaml )
      weblog.authors['tester'] = { 'name' => 'Tester McTest' }
      weblog.save( yaml )
      weblog = Hobix::Weblog.load( yaml )
      weblog.setup

      entry = Hobix::Entry.new
      entry.author = 'tester'
      entry.title = 'Library Post'
      entry.content = RedCloth.new( 'Built without the editor, still *Hobix*.' )
      weblog.storage.save_entry( 'libraryPost', entry )
      weblog.regenerate

      html = File.read( File.join( blog, 'htdocs', 'libraryPost.html' ) )
      assert_includes html, 'Library Post'
      assert_includes html, '<strong>Hobix</strong>'
      index = File.read( File.join( blog, 'htdocs', 'index.html' ) )
      assert_includes index, 'Library Post'
    end
  end
end
