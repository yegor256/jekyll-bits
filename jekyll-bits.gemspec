# frozen_string_literal: true

# SPDX-FileCopyrightText: Copyright (c) 2016-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

require 'English'

Gem::Specification.new do |s|
  s.required_rubygems_version = Gem::Requirement.new('>= 0') if s.respond_to? :required_rubygems_version=
  s.required_ruby_version = '>= 2.6'
  s.name = 'jekyll-bits'
  s.version = '0.0.0'
  s.license = 'MIT'
  s.summary = 'Jekyll Bits'
  s.description = 'Useful and very simple Jekyll plugins'
  s.authors = ['Yegor Bugayenko']
  s.email = 'yegor256@gmail.com'
  s.homepage = 'https://github.com/yegor256/jekyll-bits'
  s.files = `git ls-files`.split($INPUT_RECORD_SEPARATOR)
  s.rdoc_options = ['--charset=UTF-8']
  s.extra_rdoc_files = %w[README.md LICENSE.txt]
  s.add_dependency 'bigdecimal'
  s.add_dependency 'fastimage'
  s.add_dependency 'liquid'
  s.metadata['rubygems_mfa_required'] = 'true'
end
