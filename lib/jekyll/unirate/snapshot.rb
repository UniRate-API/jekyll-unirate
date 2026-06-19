# frozen_string_literal: true

require "bigdecimal"

module Jekyll
  module Unirate
    # An immutable single-base rate snapshot. One HTTP call to UniRate fetches
    # base->code rates; every cross-rate is derived from this snapshot on
    # demand (`rate(F,T) = base->T / base->F`), so the whole build shares one
    # frozen view of the market and no per-pair caching can go stale.
    class Snapshot
      attr_reader :base, :rates

      # Process-wide current snapshot, set by {Generator} at build time and
      # read by the Liquid filters and tags. nil until the generator runs (or
      # if the fetch failed) — callers must degrade gracefully when it is.
      class << self
        attr_accessor :current
      end

      # @param base [String] base currency the rates are expressed against
      # @param rates [Hash{String=>BigDecimal}] base->code rate map
      def initialize(base:, rates:)
        @base = base.to_s.upcase
        @rates = rates.freeze
        freeze
      end

      # All currency codes available in this snapshot (including the base),
      # sorted — handy for `{% for c in ... %}` style template loops.
      def currencies
        ([@base] + @rates.keys).uniq.sort
      end

      # Cross-rate from +from+ to +to+ as a BigDecimal, or nil if either
      # currency is absent from the snapshot.
      def rate(from, to)
        from = from.to_s.upcase
        to = to.to_s.upcase
        return BigDecimal(1) if from == to

        from_rate = base_rate(from)
        to_rate = base_rate(to)
        return nil if from_rate.nil? || to_rate.nil?

        to_rate / from_rate
      end

      # Convert +amount+ from +from+ to +to+ as a BigDecimal, or nil if no
      # rate is available for the pair.
      def convert(amount, from, to)
        r = rate(from, to)
        return nil if r.nil?

        BigDecimal(amount.to_s) * r
      end

      private

      # base->iso rate (1 for the base itself); nil if not present.
      def base_rate(iso)
        return BigDecimal(1) if iso == @base

        @rates[iso]
      end
    end
  end
end
