# frozen_string_literal: true

require "jekyll"
require "jekyll-unirate"
require "webmock/rspec"

RSpec.configure do |config|
  config.expect_with(:rspec) { |c| c.syntax = :expect }
  config.disable_monkey_patching!
  config.order = :random
  Kernel.srand config.seed

  # The current snapshot is process-global state set by the generator; reset it
  # between examples so tests don't leak rates into each other.
  config.after { Jekyll::Unirate::Snapshot.current = nil }
end

# A single-base USD snapshot used across the suite: 1 USD = 0.92 EUR = 0.79 GBP.
def sample_snapshot
  Jekyll::Unirate::Snapshot.new(
    base: "USD",
    rates: {
      "EUR" => BigDecimal("0.92"),
      "GBP" => BigDecimal("0.79"),
      "JPY" => BigDecimal("156.0")
    }
  )
end

# Render a Liquid template string against an optional assigns hash, with the
# plugin's tags and filters already registered at require time.
def render_liquid(source, assigns = {})
  Liquid::Template.parse(source).render(assigns)
end
