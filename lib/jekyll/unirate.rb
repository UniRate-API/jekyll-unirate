# frozen_string_literal: true

require_relative "unirate/version"

module Jekyll
  # UniRate currency integration for Jekyll. See {Generator}, {Filters} and the
  # tag classes for the build-time and template-side entry points.
  module Unirate
    class << self
      # Display currency used by one-argument helpers; set by {Generator} from
      # `unirate.default_currency` in _config.yml. Defaults to "USD".
      attr_writer :default_currency

      def default_currency
        @default_currency || "USD"
      end
    end
  end
end

require_relative "unirate/client"
require_relative "unirate/snapshot"
require_relative "unirate/formatter"
require_relative "unirate/config"
require_relative "unirate/filters"
require_relative "unirate/tags"
require_relative "unirate/generator"
