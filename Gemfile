# frozen_string_literal: true

source "https://rubygems.org"

gemspec

# 2026-12: until sweego 0.1.0 is on RubyGems.
gem "sweego", github: "levups/sweego-ruby"

group :development, :test do
  gem "minitest"
  gem "rake"
  gem "rubocop", require: false
  gem "rubocop-performance", require: false
  gem "standard", require: false
  gem "webmock"
end

group :development do
  gem "rouge", "5.1.0" # pinned: docs:highlight:check compares its output with the committed pages
  gem "nokogiri", "1.19.7" # pinned: docs:llms:check compares its output with the committed files
end
