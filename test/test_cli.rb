# frozen_string_literal: true

require_relative 'test_helper'

class TestCli < Minitest::Test
  include HobixTestHelpers

  def test_cli_create_post_and_regen
    HobixTestHelpers.with_home do |home|
      write_rc( home )
      blog = File.join( home, 'myblog' )
      editor = File.join( home, 'editor.rb' )
      File.write( editor, <<~'RUBY' )
        #!/usr/bin/env ruby
        path = ARGV[0]
        text = File.read( path )
        if text =~ /^content:\s*$/
          title = text[/^title:\s*(.*)$/, 1].to_s.strip
          body = title.include?( 'Second' ) ? 'Second CLI post with *Textile*.' : 'First CLI post from Hobix.'
          text = text.sub( /^content:\s*$/, "content: |\n  #{ body }\n" )
        end
        File.write( path, text )
        sleep 1
      RUBY
      File.chmod( 0755, editor )

      create_out = run_hobix( home, [ 'create', 'myblog', blog ], stdin: "Y\n\n", editor: editor )
      assert_includes create_out, 'Joining blog'
      assert File.exist?( File.join( blog, 'hobix.yaml' ) )
      assert File.exist?( File.join( blog, 'skel', 'index.html.quick-summary' ) )

      run_hobix( home, [ 'post', 'myblog', 'helloWorld' ], editor: editor )
      run_hobix( home, [ 'post', 'myblog', 'secondPost' ], editor: editor )
      regen_out = run_hobix( home, [ 'regen', 'myblog' ], editor: editor )
      assert_includes regen_out, 'Building'

      index = File.read( File.join( blog, 'htdocs', 'index.html' ) )
      assert_includes index, 'Hello World'
      assert_includes index, 'Second Post'
      assert_includes index, 'post from Hobix.'
      assert_includes index, 'Hello World'
      assert_includes File.read( File.join( blog, 'htdocs', 'helloWorld.html' ) ), 'Hello World'
      assert_includes File.read( File.join( blog, 'htdocs', 'index.xml' ) ), 'Hello World'
      assert_includes File.read( File.join( blog, 'htdocs', 'index.atom' ) ), 'Second Post'

      list_out = run_hobix( home, [ 'list', 'myblog' ] )
      assert_includes list_out, 'helloWorld'
      assert_includes list_out, 'secondPost'
    end
  end

  def test_cli_help_lists_core_commands
    HobixTestHelpers.with_home do |home|
      write_rc( home )
      help = run_hobix( home, [] )
      %w[create post regen upgen list blogs].each do |cmd|
        assert_includes help, cmd
      end
    end
  end
end
