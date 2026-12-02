# frozen_string_literal: true

# SPDX-FileCopyrightText: Copyright (c) 2016-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

module Jekyll
  def self.configuration(_)
    {
      'url' => 'http://www.yegor256.com/'
    }
  end
end

module Jekyll
  # Fake Jekyll site that only exposes a configuration.
  class FakeSite
    attr_reader :config

    def initialize(config)
      @config = config
    end
  end
end
