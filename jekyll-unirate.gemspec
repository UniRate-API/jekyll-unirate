# frozen_string_literal: true

lib = File.expand_path("lib", __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require "jekyll/unirate/version"

Gem::Specification.new do |spec|
  spec.name          = "jekyll-unirate"
  spec.version       = Jekyll::Unirate::VERSION
  spec.authors       = ["Unirate Team"]
  spec.email         = ["admin@unirateapi.com"]

  spec.summary       = "UniRate currency conversion for Jekyll — Liquid tags & filters."
  spec.description   = "A Jekyll plugin backed by the UniRate API " \
                       "(https://unirateapi.com). Fetches one exchange-rate " \
                       "snapshot at build time and exposes Liquid filters and " \
                       "tags to convert, format, and look up currency rates, " \
                       "with cross-rates derived on demand. Fails gracefully so " \
                       "an API blip never breaks the build."
  spec.homepage      = "https://github.com/UniRate-API/jekyll-unirate"
  spec.license       = "MIT"

  spec.required_ruby_version = ">= 3.0"

  spec.metadata = {
    "homepage_uri" => spec.homepage,
    "source_code_uri" => spec.homepage,
    "bug_tracker_uri" => "#{spec.homepage}/issues",
    "changelog_uri" => "#{spec.homepage}/blob/main/CHANGELOG.md",
    "documentation_uri" => "https://unirateapi.com",
    "rubygems_mfa_required" => "true"
  }

  spec.files = Dir[
    "lib/**/*.rb",
    "README.md",
    "CHANGELOG.md",
    "LICENSE",
    "jekyll-unirate.gemspec"
  ]
  spec.require_paths = ["lib"]

  # Jekyll is the host framework, always present in a Jekyll site. Net/HTTP and
  # JSON come from the standard library, so there are no other runtime deps.
  spec.add_dependency "jekyll", ">= 3.7", "< 5.0"

  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.12"
  spec.add_development_dependency "rubocop", "~> 1.60"
  spec.add_development_dependency "webmock", "~> 3.19"
end
