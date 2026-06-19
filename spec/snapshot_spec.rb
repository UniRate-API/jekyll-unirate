# frozen_string_literal: true

require "spec_helper"

RSpec.describe Jekyll::Unirate::Snapshot do
  subject(:snapshot) { sample_snapshot }

  describe "#rate" do
    it "returns 1 for the same currency" do
      expect(snapshot.rate("EUR", "EUR")).to eq(BigDecimal(1))
    end

    it "returns the direct base->code rate" do
      expect(snapshot.rate("USD", "EUR")).to eq(BigDecimal("0.92"))
    end

    it "derives a cross-rate from the single-base snapshot" do
      # EUR->GBP = (USD->GBP) / (USD->EUR) = 0.79 / 0.92
      expect(snapshot.rate("EUR", "GBP")).to eq(BigDecimal("0.79") / BigDecimal("0.92"))
    end

    it "is case-insensitive" do
      expect(snapshot.rate("usd", "eur")).to eq(BigDecimal("0.92"))
    end

    it "returns nil for an unknown currency" do
      expect(snapshot.rate("USD", "ZZZ")).to be_nil
      expect(snapshot.rate("ZZZ", "USD")).to be_nil
    end
  end

  describe "#convert" do
    it "converts using the derived rate" do
      expect(snapshot.convert(100, "USD", "EUR")).to eq(BigDecimal("92.0"))
    end

    it "handles cross-currency conversion" do
      expect(snapshot.convert(100, "EUR", "USD")).to eq(BigDecimal("100") / BigDecimal("0.92"))
    end

    it "returns nil when the pair is unavailable" do
      expect(snapshot.convert(100, "USD", "ZZZ")).to be_nil
    end
  end

  describe "#currencies" do
    it "lists the base plus all snapshot codes, sorted and unique" do
      expect(snapshot.currencies).to eq(%w[EUR GBP JPY USD])
    end
  end

  it "is frozen" do
    expect(snapshot).to be_frozen
    expect(snapshot.rates).to be_frozen
  end
end
