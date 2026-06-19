# frozen_string_literal: true

module Jekyll
  module Unirate
    # Resolves plugin configuration from `_config.yml` (the `unirate:` key)
    # layered over environment variables and sensible defaults.
    #
    #   unirate:
    #     base: USD                 # currency the snapshot is fetched against
    #     default_currency: USD     # display currency for one-arg helpers
    #     base_url: https://api.unirateapi.com
    #     timeout: 30
    #     # api_key: prefer the UNIRATE_API_KEY env var over committing a key
    #
    # The API key resolves from (in order): the UNIRATE_API_KEY env var, then
    # `unirate.api_key` in _config.yml. Keeping it in the environment avoids
    # checking a secret into the site repo.
    class Config
      DEFAULTS = {
        "base" => "USD",
        "default_currency" => "USD",
        "base_url" => Client::DEFAULT_BASE_URL,
        "timeout" => Client::DEFAULT_TIMEOUT
      }.freeze

      def initialize(site_config = {})
        raw = site_config && site_config["unirate"]
        @settings = DEFAULTS.merge(stringify(raw))
      end

      def api_key
        env = ENV.fetch("UNIRATE_API_KEY", nil)
        return env unless env.nil? || env.empty?

        @settings["api_key"]
      end

      def base = @settings["base"].to_s.upcase
      def default_currency = @settings["default_currency"].to_s.upcase
      def base_url = @settings["base_url"]
      def timeout = @settings["timeout"]

      private

      def stringify(hash)
        return {} unless hash.is_a?(Hash)

        hash.each_with_object({}) { |(k, v), out| out[k.to_s] = v }
      end
    end
  end
end
