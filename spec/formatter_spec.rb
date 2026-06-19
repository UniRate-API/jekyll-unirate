# frozen_string_literal: true

require "spec_helper"

RSpec.describe Jekyll::Unirate::Formatter do
  describe ".format" do
    it "prefixes a known symbol and groups thousands" do
      expect(described_class.format(1234.5, "EUR")).to eq("€1,234.50")
      expect(described_class.format(1234.5, "USD")).to eq("$1,234.50")
    end

    it "falls back to the ISO code suffix for unknown currencies" do
      expect(described_class.format(1234.5, "XAF")).to eq("1,234.50 XAF")
    end

    it "renders zero-decimal currencies without a fraction" do
      expect(described_class.format(15_600, "JPY")).to eq("¥15,600")
    end

    it "rounds to the currency's decimal places" do
      expect(described_class.format(BigDecimal("92.005"), "USD")).to eq("$92.01")
    end

    it "handles negative amounts" do
      expect(described_class.format(-1234.5, "USD")).to eq("-$1,234.50")
    end

    it "accepts a decimals override" do
      expect(described_class.format(1.23456, "USD", decimals: 4)).to eq("$1.2346")
    end

    it "is case-insensitive on the currency code" do
      expect(described_class.format(10, "eur")).to eq("€10.00")
    end
  end
end
