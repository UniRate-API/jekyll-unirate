# frozen_string_literal: true

require "spec_helper"

RSpec.describe "UniRate Liquid tags" do
  context "with a snapshot loaded" do
    before { Jekyll::Unirate::Snapshot.current = sample_snapshot }

    it "{% unirate_rate %} renders the numeric rate" do
      expect(render_liquid("{% unirate_rate USD EUR %}")).to eq("0.92")
    end

    it "{% unirate_convert %} renders the converted amount" do
      expect(render_liquid("{% unirate_convert 100 USD EUR %}")).to eq("92.0")
    end

    it "{% unirate_price %} renders the converted, formatted amount" do
      expect(render_liquid("{% unirate_price 100 USD EUR %}")).to eq("€92.00")
    end

    it "accepts quoted-string literals" do
      expect(render_liquid('{% unirate_price 100 "USD" "GBP" %}')).to eq("£79.00")
    end

    it "resolves Liquid variables from the render context" do
      out = render_liquid("{% unirate_price price base target %}",
                          "price" => 200, "base" => "USD", "target" => "EUR")
      expect(out).to eq("€184.00")
    end
  end

  context "with no snapshot" do
    it "{% unirate_rate %} renders empty" do
      expect(render_liquid("{% unirate_rate USD EUR %}")).to eq("")
    end

    it "{% unirate_convert %} renders the unconverted amount" do
      expect(render_liquid("{% unirate_convert 100 USD EUR %}")).to eq("100")
    end

    it "{% unirate_price %} formats the unconverted amount in the target" do
      expect(render_liquid("{% unirate_price 100 USD EUR %}")).to eq("€100.00")
    end
  end
end
