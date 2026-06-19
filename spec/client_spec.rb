# frozen_string_literal: true

require "spec_helper"

RSpec.describe Jekyll::Unirate::Client do
  let(:client) { described_class.new(api_key: "test-key", base_url: "https://api.unirateapi.com") }

  def stub_rates(status:, body:)
    stub_request(:get, "https://api.unirateapi.com/api/rates")
      .with(query: hash_including("from" => "USD", "api_key" => "test-key"))
      .to_return(status: status, body: body, headers: { "Content-Type" => "application/json" })
  end

  describe "#initialize" do
    it "rejects a missing API key" do
      expect { described_class.new(api_key: nil) }.to raise_error(Jekyll::Unirate::Error, /required/)
      expect { described_class.new(api_key: "") }.to raise_error(Jekyll::Unirate::Error, /required/)
    end
  end

  describe "#fetch_snapshot" do
    it "returns a Snapshot of base->code rates" do
      stub_rates(status: 200, body: { base: "USD", rates: { "EUR" => 0.92, "GBP" => 0.79 } }.to_json)

      snapshot = client.fetch_snapshot("usd")

      expect(snapshot).to be_a(Jekyll::Unirate::Snapshot)
      expect(snapshot.base).to eq("USD")
      expect(snapshot.rates["EUR"]).to eq(BigDecimal("0.92"))
      expect(snapshot.rates["GBP"]).to eq(BigDecimal("0.79"))
    end

    it "sends the Accept and User-Agent headers" do
      req = stub_rates(status: 200, body: { rates: { "EUR" => 0.92 } }.to_json)
      client.fetch_snapshot("USD")
      expect(req.with(headers: { "Accept" => "application/json",
                                 "User-Agent" => "jekyll-unirate/#{Jekyll::Unirate::VERSION}" })).to have_been_made
    end

    it "raises when the payload has no rates object" do
      stub_rates(status: 200, body: { base: "USD" }.to_json)
      expect { client.fetch_snapshot("USD") }.to raise_error(Jekyll::Unirate::Error, /missing "rates"/)
    end

    it "raises a parse error on malformed JSON" do
      stub_rates(status: 200, body: "not json")
      expect { client.fetch_snapshot("USD") }.to raise_error(Jekyll::Unirate::Error, /parse/)
    end

    {
      401 => /API key/,
      403 => /Pro subscription/,
      404 => /not found/,
      429 => /rate limit/,
      500 => /HTTP 500/
    }.each do |status, message|
      it "maps HTTP #{status} to a descriptive error" do
        stub_rates(status: status, body: "{}")
        expect { client.fetch_snapshot("USD") }.to raise_error(Jekyll::Unirate::Error, message)
      end
    end

    it "wraps network failures" do
      stub_request(:get, "https://api.unirateapi.com/api/rates")
        .with(query: hash_including("from" => "USD"))
        .to_raise(Errno::ECONNREFUSED)
      expect { client.fetch_snapshot("USD") }.to raise_error(Jekyll::Unirate::Error, /Network error/)
    end
  end
end
