# frozen_string_literal: true

require "bigdecimal"
require "json"
require "net/http"
require "uri"

require_relative "version"

module Jekyll
  module Unirate
    # Raised for any UniRate-specific failure: a network problem, an auth
    # error, a Pro-gated endpoint, or an unexpected response shape. The
    # generator rescues this and logs a warning so a transient API blip never
    # breaks the site build.
    class Error < StandardError; end

    # Minimal stdlib-only HTTP client for the UniRate API
    # (https://unirateapi.com). Pulls a single-base rate snapshot from
    # `GET /api/rates`; cross-rates are derived from it by {Snapshot}.
    #
    # Zero runtime dependencies beyond Ruby's standard library — `net/http`
    # and `json`. No third-party HTTP gem, so nothing extra to audit.
    class Client
      DEFAULT_BASE_URL = "https://api.unirateapi.com"
      DEFAULT_TIMEOUT = 30

      def initialize(api_key:, base_url: DEFAULT_BASE_URL, timeout: DEFAULT_TIMEOUT)
        raise Error, "UniRate API key is required" if api_key.nil? || api_key.to_s.empty?

        @api_key = api_key
        @base_url = base_url
        @timeout = timeout
      end

      # Fetch a single-base snapshot. Returns a {Snapshot} whose `rates` map is
      # { "EUR" => BigDecimal, ... } expressed against +base+.
      def fetch_snapshot(base)
        base = base.to_s.upcase
        body = http_get("/api/rates", "from" => base)
        rates = body["rates"]
        raise Error, 'Unexpected UniRate response: missing "rates"' unless rates.is_a?(Hash)

        parsed = rates.each_with_object({}) do |(code, value), out|
          out[code.to_s.upcase] = BigDecimal(value.to_s)
        end
        Snapshot.new(base: base, rates: parsed)
      end

      private

      def http_get(path, params)
        uri = URI.parse(@base_url)
        uri.path = path
        uri.query = URI.encode_www_form(params.merge("api_key" => @api_key))

        req = Net::HTTP::Get.new(uri)
        req["Accept"] = "application/json"
        req["User-Agent"] = "jekyll-unirate/#{VERSION}"

        parse(perform(uri, req))
      end

      def perform(uri, req)
        Net::HTTP.start(uri.hostname, uri.port,
                        use_ssl: uri.scheme == "https",
                        open_timeout: @timeout,
                        read_timeout: @timeout) { |http| http.request(req) }
      rescue StandardError => e
        raise Error, "Network error talking to UniRate: #{e.message}"
      end

      def parse(response)
        status = response.code.to_i
        case status
        when 200..299
          JSON.parse(response.body.to_s)
        when 401 then raise Error, "Missing or invalid UniRate API key (HTTP 401)"
        when 403 then raise Error, "This UniRate endpoint requires a Pro subscription (HTTP 403)"
        when 404 then raise Error, "Currency not found or no data available (HTTP 404)"
        when 429 then raise Error, "UniRate rate limit exceeded (HTTP 429)"
        else
          raise Error, "UniRate API error (HTTP #{status}): #{response.body}"
        end
      rescue JSON::ParserError => e
        raise Error, "Failed to parse UniRate response: #{e.message}"
      end
    end
  end
end
