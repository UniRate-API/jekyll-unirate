# frozen_string_literal: true

require "liquid"

require_relative "snapshot"
require_relative "formatter"

module Jekyll
  module Unirate
    # Liquid filters for use in any Jekyll template. All are prefixed
    # `unirate_` to avoid clashing with site- or theme-defined filters.
    #
    #   {{ 100   | unirate_convert: "USD", "EUR" }}   => 92.0
    #   {{ "USD" | unirate_rate: "EUR" }}             => 0.92
    #   {{ 92.5  | unirate_money: "EUR" }}            => "€92.50"
    #   {{ 100   | unirate_price: "USD", "EUR" }}     => "€92.00"
    #
    # Every filter degrades gracefully when no snapshot is available or a pair
    # is missing: `unirate_convert`/`unirate_price` fall back to the input
    # amount (so a price still renders), `unirate_rate` returns nil. This keeps
    # a transient API problem from breaking the rendered page.
    module Filters
      # Numeric exchange rate from +from+ to +to+ (Float), or nil if unknown.
      def unirate_rate(from, to)
        snapshot = Snapshot.current
        return nil if snapshot.nil?

        rate = snapshot.rate(from, to)
        rate&.to_f
      end

      # Convert +amount+ from +from+ to +to+ (Float). Falls back to the input
      # amount unchanged when the rate is unavailable.
      def unirate_convert(amount, from, to)
        snapshot = Snapshot.current
        return to_number(amount) if snapshot.nil?

        converted = snapshot.convert(amount, from, to)
        converted ? converted.to_f : to_number(amount)
      end

      # Format a bare numeric +amount+ in +currency+ (e.g. "€92.50").
      def unirate_money(amount, currency)
        Formatter.format(amount, currency)
      end

      # Convert +amount+ from +from+ to +to+ and format it in +to+. Falls back
      # to formatting the input amount in +to+ when no rate is available.
      def unirate_price(amount, from, to)
        Formatter.format(unirate_convert(amount, from, to), to)
      end

      private

      def to_number(amount)
        Float(amount)
      rescue ArgumentError, TypeError
        amount
      end
    end
  end
end

Liquid::Template.register_filter(Jekyll::Unirate::Filters)
