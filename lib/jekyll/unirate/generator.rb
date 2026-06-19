# frozen_string_literal: true

require "jekyll"

require_relative "client"
require_relative "snapshot"
require_relative "config"

module Jekyll
  module Unirate
    # Build-time generator that fetches ONE single-base UniRate snapshot and
    # makes it available to the rest of the build. Runs early (high priority)
    # so the snapshot is ready before any page renders.
    #
    # It does two things:
    #   1. sets {Snapshot.current}, which the Liquid filters and tags read; and
    #   2. populates `site.data["unirate"]` so templates can iterate the raw
    #      rate map directly (`{% for pair in site.data.unirate.rates %}`).
    #
    # A failed fetch is logged as a warning and never raised — the build
    # continues and helpers degrade to unconverted amounts. This is the same
    # "never break the build" contract the Hugo/Eleventy/Astro integrations use.
    class Generator < Jekyll::Generator
      priority :high

      def generate(site)
        config = Config.new(site.config)
        Jekyll::Unirate.default_currency = config.default_currency

        key = config.api_key
        if key.nil? || key.to_s.empty?
          Jekyll.logger.warn("UniRate:",
                             "no API key (set UNIRATE_API_KEY or unirate.api_key in _config.yml); " \
                             "skipping rate fetch")
          return store_empty(site, config.base)
        end

        load_rates(site, config)
      end

      private

      def load_rates(site, config)
        client = Client.new(api_key: config.api_key, base_url: config.base_url, timeout: config.timeout)
        snapshot = client.fetch_snapshot(config.base)
        Snapshot.current = snapshot
        site.data["unirate"] = {
          "base" => snapshot.base,
          "rates" => snapshot.rates.transform_values(&:to_f),
          "updated" => true
        }
        Jekyll.logger.info("UniRate:", "loaded #{snapshot.rates.size} rates (base #{snapshot.base})")
      rescue Error => e
        Jekyll.logger.warn("UniRate:",
                           "rate fetch failed (#{e.message}); pages will render with unconverted amounts")
        store_empty(site, config.base)
      end

      def store_empty(site, base)
        site.data["unirate"] = { "base" => base, "rates" => {}, "updated" => false }
      end
    end
  end
end
