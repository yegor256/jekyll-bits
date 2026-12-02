# frozen_string_literal: true

# SPDX-FileCopyrightText: Copyright (c) 2016-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

require 'securerandom'
require 'test/unit'
require_relative 'test__helper'
require_relative '../lib/jekyll-bits/picture'

# Picture test.
# Author:: Yegor Bugayenko (yegor256@gmail.com)
# Copyright:: Copyright (c) 2016-2026 Yegor Bugayenko
# License:: MIT
module Jekyll
  class TestPicture < Test::Unit::TestCase
    def test_generates_html_simple_head
      html = box({}).jb_picture_head('jb_picture' => '/img.png')
      assert_match(/meta/, html)
      assert_contains("<meta name='twitter:card' content='summary'/>", html)
      assert_contains(
        "<meta name='twitter:image:alt' content='Main picture'/>",
        html
      )
      assert_match(/img\.png/, html)
    end

    def test_generates_html_simple_head_with_no_image
      html = box({}).jb_picture_head({})
      assert(html.empty?, html)
    end

    def test_generates_html_complex_head
      html = box({}).jb_picture_head(
        'jb_picture' => {
          'src' => '/img2.png',
          'caption' => 'I love this image'
        }
      )
      assert_match(/meta/, html)
      assert_match(/img2\.png/, html)
      assert_contains(
        "<meta name='twitter:image:alt' content='I love this image'/>",
        html
      )
    end

    def test_calculates_image_size
      html = box({}).jb_picture_head(
        'jb_picture' => {
          'src' => 'http://www.yegor256.com/images/2017/02/the-deer-hunter.jpg',
          'alt' => 'The Deer Hunter'
        }
      )
      assert_match(/meta/, html)
      assert_contains("<meta name='og:image:width' content='1280'/>", html)
      assert_contains("<meta name='og:image:height' content='543'/>", html)
      assert_contains("<meta name='twitter:image:width' content='1280'/>", html)
      assert_contains("<meta name='twitter:image:height' content='543'/>", html)
      assert_contains(
        "<meta name='twitter:image:alt' content='The Deer Hunter'/>", html
      )
    end

    def test_resolves_relative_path_against_site_url
      name = "images/#{SecureRandom.hex(4)}.png"
      assert_include(
        box({}).jb_picture_head('jb_picture' => name),
        "<meta name='og:image' content='http://www.yegor256.com/#{name}'/>",
        'Relative path is not resolved against the site URL'
      )
    end

    def test_resolves_root_path_against_site_url
      name = "/images/#{SecureRandom.hex(4)}.jpg"
      assert_include(
        box({}).jb_picture_head('jb_picture' => name),
        "<meta name='og:image' content='http://www.yegor256.com#{name}'/>",
        'Root path is not resolved against the site URL'
      )
    end

    def test_keeps_host_of_scheme_relative_url
      name = "#{SecureRandom.hex(4)}.gif"
      assert_include(
        box({}).jb_picture_head('jb_picture' => "//cdn.example.org/#{name}"),
        "<meta name='og:image' content='http://cdn.example.org/#{name}'/>",
        'Scheme-relative URL does not keep its own host'
      )
    end

    def test_escapes_quote_in_og_image_content
      name = "#{SecureRandom.hex(4)}'s.png"
      assert_include(
        box({}).jb_picture_head('jb_picture' => "/#{name}"),
        "<meta name='og:image' content='http://www.yegor256.com/#{name.sub("'", '&#39;')}'/>",
        'Quote in og:image content is not escaped'
      )
    end

    def test_escapes_quote_in_twitter_image_content
      name = "#{SecureRandom.hex(4)}'x.jpg"
      assert_include(
        box({}).jb_picture_head('jb_picture' => "/#{name}"),
        "<meta name='twitter:image' content='http://www.yegor256.com/#{name.sub("'", '&#39;')}'/>",
        'Quote in twitter:image content is not escaped'
      )
    end

    def test_escapes_quote_in_image_src
      name = "/#{SecureRandom.hex(4)}' onerror='alert(1).gif"
      assert_include(
        box({}).jb_picture_body('jb_picture' => name),
        " src='#{name.gsub("'", '&#39;')}'",
        'Quote in image src is not escaped'
      )
    end

    def test_generates_html_simple_body
      html = box({}).jb_picture_body('jb_picture' => '/img1.png')
      assert_match(/img/, html)
      assert_match(/figure/, html)
    end

    def test_generates_html_complex_body
      html = box({}).jb_picture_body(
        'jb_picture' => {
          'src' => '/img1.png',
          'href' => 'http://www.yegor256.com',
          'caption' => 'it is <simple>',
          'alt' => "nothing 'to' say",
          'width' => 500
        }
      )
      assert_match(/figcaption/, html)
      assert_match(/figure/, html)
      assert_match(/<figcaption id='d9d1da45'>it is &lt;simple&gt;/, html)
      assert_match(/alt='nothing &#39;to&#39; say'/, html)
      assert_match(/width='500'/, html)
    end

    def test_renders_figure_with_configured_class
      name = "pic-#{SecureRandom.hex(4)}"
      assert_include(
        box('jekyll-bits' => { 'picture-class' => name })
          .jb_picture_body('jb_picture' => '/a/b.jpg'),
        "<figure class='#{name}'>",
        'Figure does not carry the configured class'
      )
    end

    def test_renders_figure_with_default_class_when_config_is_silent
      assert_include(
        box({}).jb_picture_body('jb_picture' => '/c.png'),
        "<figure class='jb_picture'>",
        'Figure does not fall back to the default class'
      )
    end

    def test_escapes_configured_class
      assert_include(
        box('jekyll-bits' => { 'picture-class' => "a'b" })
          .jb_picture_body('jb_picture' => '/d.gif'),
        "<figure class='a&#39;b'>",
        'Figure class is not escaped'
      )
    end

    def test_renders_configured_class_through_liquid_filter
      name = "f-#{SecureRandom.hex(3)}"
      assert_include(
        Liquid::Template.parse('{{ page | jb_picture_body }}').render(
          { 'page' => { 'jb_picture' => '/e.png' } },
          registers: { site: FakeSite.new('jekyll-bits' => { 'picture-class' => name }) }
        ),
        "<figure class='#{name}'>",
        'Liquid filter does not render the configured class'
      )
    end

    def test_renders_configured_class_through_liquid_tag
      name = "t-#{SecureRandom.hex(3)}"
      assert_include(
        Liquid::Template.parse('{% jb_picture_body %}').render(
          {},
          registers: {
            site: FakeSite.new('jekyll-bits' => { 'picture-class' => name }),
            page: { 'jb_picture' => '/g.png' }
          }
        ),
        "<figure class='#{name}'>",
        'Liquid tag does not render the configured class'
      )
    end

    private

    def box(config)
      JbBox.new(Liquid::Context.new({}, {}, { site: FakeSite.new(config) }))
    end

    def assert_contains(substring, string)
      assert(string.include?(substring), string)
    end
  end
end
