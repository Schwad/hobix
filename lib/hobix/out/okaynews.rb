#
# = hobix/out/okaynews.rb
#
# YAML !okay/news output for Hobix.
#
# Copyright (c) 2003-2004 why the lucky stiff
#
# Written & maintained by why the lucky stiff <why@ruby-lang.org>
#
# This program is free software, released under a BSD license.
# See COPYING for details.
#
#--
# $Id$
#++
require 'hobix/base'

module Hobix
class Weblog
    def to_okaynews( entries )
        feed = {
            'title' => @title,
            'tagline' => @tagline,
            'link' => @link,
            'period' => @period,
            'created' => @created,
            'issued' => @issued,
            'modified' => @modified,
            'authors' => @authors,
            'contributors' => @contributors,
            'entries' => entries.collect do |e|
                {
                    'title' => e.title,
                    'created' => e.created,
                    'updated' => e.updated,
                    'author' => @authors[e.author],
                    'content' => ( e.content.respond_to?( :to_str ) ? e.content.to_str : e.content.to_s )
                }
            end
        }
        YAML.dump( feed )
    end
end
module Out
class OkayNews < Hobix::BaseOutput
    def initialize( weblog )
        @path = weblog.skel_path
    end
    def extension
        "okaynews"
    end
    def load( file_name, vars )
        vars[:weblog].to_okaynews( vars[:entries] || [vars[:entry]] )
    end
end
end
end
