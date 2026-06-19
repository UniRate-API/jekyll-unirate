# frozen_string_literal: true

require "spec_helper"

RSpec.describe Jekyll::Unirate::Config do
  it "applies defaults when no unirate config is present" do
    config = described_class.new({})
    expect(config.base).to eq("USD")
    expect(config.default_currency).to eq("USD")
    expect(config.base_url).to eq("https://api.unirateapi.com")
    expect(config.timeout).to eq(30)
  end

  it "reads and upcases values from _config.yml" do
    config = described_class.new("unirate" => { "base" => "eur", "default_currency" => "gbp" })
    expect(config.base).to eq("EUR")
    expect(config.default_currency).to eq("GBP")
  end

  it "accepts symbol keys in the unirate hash" do
    config = described_class.new("unirate" => { base: "jpy" })
    expect(config.base).to eq("JPY")
  end

  describe "#api_key" do
    it "prefers the UNIRATE_API_KEY env var" do
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with("UNIRATE_API_KEY", nil).and_return("from-env")
      config = described_class.new("unirate" => { "api_key" => "from-config" })
      expect(config.api_key).to eq("from-env")
    end

    it "falls back to the config key when the env var is unset" do
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with("UNIRATE_API_KEY", nil).and_return(nil)
      config = described_class.new("unirate" => { "api_key" => "from-config" })
      expect(config.api_key).to eq("from-config")
    end

    it "ignores an empty env var" do
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with("UNIRATE_API_KEY", nil).and_return("")
      config = described_class.new("unirate" => { "api_key" => "from-config" })
      expect(config.api_key).to eq("from-config")
    end
  end
end
