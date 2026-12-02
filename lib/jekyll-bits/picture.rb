# frozen_string_literal: true

# SPDX-FileCopyrightText: Copyright (c) 2016-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

require 'digest/md5'
require 'liquid'
require 'uri'
require 'fastimage'

# Jekyll module
module Jekyll
  # All our custom filters
  module JbFilters
    def jb_picture_head(page)
      uri = jb_abs(jb_uri(page))
      return '' if uri.empty?

      html = "<meta name='og:image' content='#{CGI.escapeElement(uri)}'/>"
      html += "<meta name='twitter:image' content='#{CGI.escapeElement(uri)}'/>"
      path = uri
      path = File.join(Dir.pwd, path) unless
        %w[http https].include?(URI.parse(uri).scheme)
      width, height = FastImage.size(path)
      if width
        html += "<meta name='og:image:width' content='#{width}'/>
<meta name='twitter:image:width' content='#{width}'/>"
      end
      if height
        html += "<meta name='og:image:height' content='#{height}'/>
<meta name='twitter:image:height' content='#{height}'/>"
      end
      html += if width && width >= 640 && height && height >= 480
                "<meta name='twitter:card' content='summary_large_image'/>"
              else
                "<meta name='twitter:card' content='summary'/>"
              end
      html += "<meta name='twitter:image:alt' \
content='#{CGI.escapeHTML(jb_alt(page))}'/>"
      html
    end

    def jb_picture_body(page)
      uri = jb_uri(page)
      return '' if uri.empty?

      yaml = page['jb_picture']
      html = "<img itemprop='image' alt='#{CGI.escapeHTML(jb_alt(page))}'"
      html += " src='#{CGI.escapeElement(uri)}'"
      md5 = Digest::MD5.new.hexdigest(uri)[0, 8]
      html += " longdesc='##{md5}'" \
        if yaml.is_a?(Hash) && yaml['caption']
      html += " width='#{yaml['width']}'" \
        if yaml.is_a?(Hash) && yaml['width']
      html += " height='#{yaml['height']}'" \
        if yaml.is_a?(Hash) && yaml['height']
      html += '/>'
      html = "<a href='#{CGI.escapeHTML(yaml['href'])}'>#{html}</a>" \
        if yaml.is_a?(Hash) && yaml['href']
      html = "<figure class='#{CGI.escapeHTML(jb_picture_class)}'>#{html}"
      if yaml.is_a?(Hash) && yaml['caption']
        html += "<figcaption id='#{md5}'>" \
                "#{CGI.escapeHTML(yaml['caption'])}</figcaption>"
      end
      "#{html}</figure>"
    end

    private

    @@home = nil

    def jb_uri(page)
      uri = ''
      uri = page['image'] if page['image']
      yaml = page['jb_picture']
      if yaml
        if yaml.is_a?(Hash)
          uri = yaml['src'] if yaml['src']
        else
          uri = yaml
        end
      end
      uri.to_s
    end

    def jb_abs(uri)
      unless uri.empty?
        uri = URI.parse(uri)
        uri = jb_home + uri.to_s unless %w[http https].include?(uri.scheme)
      end
      uri.to_s
    end

    def jb_home
      if @@home.nil?
        @@home = Jekyll.configuration({})['url']
        @@home = if @@home.nil?
                   ''
                 else
                   @@home.sub(%r{/$}, '')
                 end
      end
      @@home
    end

    def jb_picture_class
      @context.registers[:site].config.dig('jekyll-bits', 'picture-class') || 'jb_picture'
    end

    def jb_alt(page)
      alt = ''
      yaml = page['jb_picture']
      if yaml.is_a?(Hash)
        if yaml['alt']
          alt = yaml['alt']
        elsif yaml['caption']
          alt = yaml['caption']
        end
      end
      alt = 'Main picture' if alt.empty?
      alt
    end
  end

  # Box for testing and calling static methods.
  class JbBox
    include JbFilters

    def initialize(context)
      @context = context
    end
  end

  # Jekyll block
  class JbPictureBlock < Liquid::Tag
    def render(context)
      JbBox.new(context).jb_picture_body(context.registers[:page])
    end
  end
end

Liquid::Template.register_filter(Jekyll::JbFilters)
Liquid::Template.register_tag('jb_picture_body', Jekyll::JbPictureBlock)
