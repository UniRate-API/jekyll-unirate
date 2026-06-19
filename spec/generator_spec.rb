# frozen_string_literal: true

require "spec_helper"

# Jekyll::Generator#generate only touches site.config and site.data, so a
# lightweight stand-in keeps the test free of a full Jekyll::Site build.
FakeSite = Struct.new(:config, :data)

RSpec.describe Jekyll::Unirate::Generator do
  let(:generator) { described_class.new }

  def fake_site(unirate: {})
    FakeSite.new({ "unirate" => unirate }, {})
  end

  def stub_rates(status:, body:)
    stub_request(:get, "https://api.unirateapi.com/api/rates")
      .with(query: hash_including("from" => "USD"))
      .to_return(status: status, body: body, headers: { "Content-Type" => "application/json" })
  end

  it "loads the snapshot and populates site.data on success" do
    stub_rates(status: 200, body: { base: "USD", rates: { "EUR" => 0.92, "GBP" => 0.79 } }.to_json)
    site = fake_site(unirate: { "api_key" => "test-key", "base" => "USD" })

    generator.generate(site)

    expect(Jekyll::Unirate::Snapshot.current).to be_a(Jekyll::Unirate::Snapshot)
    expect(site.data["unirate"]["updated"]).to be(true)
    expect(site.data["unirate"]["base"]).to eq("USD")
    expect(site.data["unirate"]["rates"]).to eq("EUR" => 0.92, "GBP" => 0.79)
  end

  it "sets the default display currency from config" do
    stub_rates(status: 200, body: { rates: { "EUR" => 0.92 } }.to_json)
    generator.generate(fake_site(unirate: { "api_key" => "k", "base" => "USD", "default_currency" => "gbp" }))
    expect(Jekyll::Unirate.default_currency).to eq("GBP")
  end

  it "never raises and degrades gracefully when the API errors" do
    stub_rates(status: 500, body: "boom")
    site = fake_site(unirate: { "api_key" => "test-key", "base" => "USD" })

    expect { generator.generate(site) }.not_to raise_error
    expect(Jekyll::Unirate::Snapshot.current).to be_nil
    expect(site.data["unirate"]).to eq("base" => "USD", "rates" => {}, "updated" => false)
  end

  it "skips the fetch and warns when no API key is configured" do
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with("UNIRATE_API_KEY", nil).and_return(nil)
    site = fake_site(unirate: { "base" => "EUR" })

    generator.generate(site)

    expect(Jekyll::Unirate::Snapshot.current).to be_nil
    expect(site.data["unirate"]).to eq("base" => "EUR", "rates" => {}, "updated" => false)
    expect(WebMock).not_to have_requested(:get, /unirateapi/)
  end
end
