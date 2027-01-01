# frozen_string_literal: true

require_relative 'test_helper'
require 'hobix'

class TestYamlCompat < Minitest::Test
  def test_loads_legacy_weblog_yaml
    weblog = Hobix::Weblog.load( File.join( ROOT, 'school', 'hobix.yaml' ) )
    assert_equal 'hobix&you!! feel yeah!!', weblog.title
    assert_includes weblog.authors.keys, '_why'
    assert_kind_of Hobix::Storage::FileSys, weblog.storage
  end

  def test_loads_legacy_entry_with_utf8_escapes
    entry = Hobix::Entry.load( File.join( ROOT, 'school', 'entries', 'ABokononistAsks.yaml' ) )
    assert_equal 'A Bokononist Asks', entry.title
    assert_includes entry.content.to_s, 'you’ll'
    assert_includes entry.content.to_html, 'bokononist'
  end

  def test_rewrites_syck_tags_and_yaml_directive
    raw = "--- %YAML:1.0 !hobix.com,2004/linklist\ntitle: Links\n"
    prepared = Hobix::YAMLCompat.prepare( raw )
    assert_includes prepared, '!<tag:hobix.com,2004:linklist>'
    refute_includes prepared, '%YAML:1.0'
  end
end
