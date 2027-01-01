#
# = hobix/yaml_compat.rb
#
# Psych compatibility for Hobix's original Syck YAML.
#
# Copyright (c) 2003-2004 why the lucky stiff
# Copyright (c) 2027 Hobix revival contributors
#
# This program is free software, released under a BSD license.
# See COPYING for details.
#
require 'yaml'

module Hobix
# Rewrites and loads the YAML dialect Hobix used with Syck, so existing
# weblogs, patches, and config files keep working under Psych.
module YAMLCompat
    module_function

    # Convert Syck-only syntax into tags Psych can parse.
    def prepare( yaml )
        return yaml unless yaml.is_a?( String )
        str = yaml.dup
        str.sub!( /\A---\s*%YAML:1\.0\s*/, '--- ' )
        str.gsub!( /^%YAML:1\.0\s*$/, '' )
        # !hobix.com,2004/type  and  !hobix.com,2004/patches/^list
        str.gsub!( /!hobix\.com,2004\/\^?([^\s]+)/ ) do
            "!<tag:hobix.com,2004:#{$1.delete( '^' )}>"
        end
        # Patch shorthands such as !^yaml-merge and !^file-create
        str.gsub!( /!\^([A-Za-z0-9_-]+)/ ) do
            "!<tag:hobix.com,2004:patches/#{$1}>"
        end
        # Syck accepted plain scalars beginning with @ or `; Psych does not.
        str.gsub!( /^([^:\n]+:[ \t]+)([@`][^\n]*)$/ ) do
            %(#{ $1 }#{ $2.inspect })
        end
        # Syck treated \xHH in double-quoted strings as raw bytes. Psych
        # turns those into Latin-1 codepoints, which mojibakes UTF-8 text.
        str.gsub!( /\\x([0-9A-Fa-f]{2})/ ) { [ $1 ].pack( 'H*' ) }
        str.force_encoding( 'UTF-8' )
        str = str.encode( 'UTF-8', invalid: :replace, undef: :replace ) unless str.valid_encoding?
        str
    end

    def load( yaml, **kwargs )
        str = if yaml.nil?
                  ''
              elsif yaml.respond_to?( :to_str )
                  yaml.to_str
              elsif yaml.respond_to?( :read )
                  yaml.read
              else
                  yaml.to_s
              end
        YAML.unsafe_load( prepare( str ), **kwargs )
    end

    # Syck's YAML.object_maker: allocate +klass+ and assign ivars from +val+.
    def object_maker( klass, val )
        obj = klass.allocate
        hash = val.respond_to?( :to_hash ) ? val.to_hash : val
        hash.each do |k, v|
            name = k.to_s
            name = name[1..-1] if name.start_with?( '@' )
            obj.instance_variable_set( "@#{ name }", v )
        end
        obj
    end

    # Syck's YAML.transfer: rebuild +val+ as the named type.
    def transfer( type, val )
        tag = type.to_s
        if tag == 'omap' || tag == '!omap' || tag.end_with?( ':omap' )
            return to_omap( val )
        end

        domain_key = if tag.start_with?( 'tag:' )
                         tag
                     elsif tag.include?( '/' )
                         domain, type_tag = tag.split( '/', 2 )
                         "tag:#{ domain }:#{ type_tag }"
                     else
                         "tag:#{ tag }"
                     end

        if ( pair = YAML.domain_types[domain_key] )
            pair[1].call( pair[0], val )
        elsif ( pair = YAML.domain_types["tag:#{ tag }"] )
            pair[1].call( pair[0], val )
        else
            val
        end
    end

    def to_omap( val )
        omap = YAML::Omap.new
        case val
        when YAML::Omap, Hash
            val.each { |k, v| omap[k] = v }
        when Array
            val.each do |pair|
                if pair.is_a?( Hash )
                    pair.each { |k, v| omap[k] = v }
                elsif pair.is_a?( Array )
                    omap[pair[0]] = pair[1]
                end
            end
        end
        omap
    end
end
end

module YAML
    class << self
        unless method_defined?( :hobix_syck_load )
            alias hobix_syck_load load
            def load( yaml, filename = nil, fallback: nil, **kwargs )
                kwargs[:filename] ||= filename if filename
                kwargs[:fallback] = fallback unless fallback.nil?
                Hobix::YAMLCompat.load( yaml, **kwargs )
            end

            alias hobix_syck_load_file load_file
            def load_file( filename, **kwargs )
                File.open( filename, 'r:bom|utf-8' ) do |f|
                    load( f, filename: filename, **kwargs )
                end
            end
        end

        def object_maker( klass, val )
            Hobix::YAMLCompat.object_maker( klass, val )
        end

        def transfer( type, val )
            Hobix::YAMLCompat.transfer( type, val )
        end
    end
end
