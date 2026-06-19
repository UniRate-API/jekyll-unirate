# frozen_string_literal: true

require "spec_helper"

RSpec.describe Jekyll::Unirate::Filters do
  context "with a snapshot loaded" do
    before { Jekyll::Unirate::Snapshot.current = sample_snapshot }

    it "unirate_rate returns the numeric rate" do
      expect(render_liquid('{{ "USD" | unirate_rate: "EUR" }}')).to eq("0.92")
    end

    it "unirate_rate renders empty for an unknown pair" do
      expect(render_liquid('{{ "USD" | unirate_rate: "ZZZ" }}')).to eq("")
    end

    it "unirate_convert converts the amount" do
      expect(render_liquid('{{ 100 | unirate_convert: "USD", "EUR" }}')).to eq("92.0")
    end

    it "unirate_money formats a bare amount" do
      expect(render_liquid('{{ 92.5 | unirate_money: "EUR" }}')).to eq("€92.50")
    end

    it "unirate_price converts then formats in the target currency" do
      expect(render_liquid('{{ 100 | unirate_price: "USD", "EUR" }}')).to eq("€92.00")
    end

    it "resolves variables passed as arguments" do
      out = render_liquid("{{ amount | unirate_price: from, to }}",
                          "amount" => 50, "from" => "USD", "to" => "GBP")
      expect(out).to eq("£39.50")
    end
  end

  context "with no snapshot (API unavailable at build)" do
    it "unirate_rate renders empty" do
      expect(render_liquid('{{ "USD" | unirate_rate: "EUR" }}')).to eq("")
    end

    it "unirate_convert falls back to the input amount" do
      expect(render_liquid('{{ 100 | unirate_convert: "USD", "EUR" }}')).to eq("100.0")
    end

    it "unirate_price falls back to formatting the input amount in the target" do
      expect(render_liquid('{{ 100 | unirate_price: "USD", "EUR" }}')).to eq("€100.00")
    end
  end

  context "with a snapshot but a missing pair" do
    before { Jekyll::Unirate::Snapshot.current = sample_snapshot }

    it "unirate_convert falls back to the input amount" do
      expect(render_liquid('{{ 100 | unirate_convert: "USD", "ZZZ" }}')).to eq("100.0")
    end
  end
end
