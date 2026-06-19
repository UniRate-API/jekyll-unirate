# frozen_string_literal: true

require "liquid"

require_relative "snapshot"
require_relative "formatter"

module Jekyll
  module Unirate
    # Shared parsing/resolution for the UniRate Liquid tags. Each tag takes
    # space-separated arguments that may be string/number literals OR Liquid
    # variables resolved against the render context:
    #
    #   {% unirate_rate USD EUR %}
    #   {% unirate_convert 100 USD EUR %}
    #   {% unirate_price item.price USD EUR %}
    #   {% unirate_price 100 USD page.currency %}
    class BaseTag < Liquid::Tag
      def initialize(tag_name, markup, tokens)
        super
        @args = markup.strip.split(/\s+/)
      end

      private

      # Resolve a single argument: a quoted/bare literal, or a context lookup.
      def resolve(arg, context)
        return nil if arg.nil?

        if arg =~ /\A["'](.*)["']\z/
          ::Regexp.last_match(1)
        else
          looked_up = context[arg]
          looked_up.nil? ? arg : looked_up
        end
      end

      def snapshot
        Snapshot.current
      end
    end

    # `{% unirate_rate FROM TO %}` -> numeric rate, or empty string if unknown.
    class RateTag < BaseTag
      def render(context)
        from = resolve(@args[0], context)
        to = resolve(@args[1], context)
        return "" if snapshot.nil?

        rate = snapshot.rate(from, to)
        rate ? rate.to_f.to_s : ""
      end
    end

    # `{% unirate_convert AMOUNT FROM TO %}` -> converted number (falls back to
    # the input amount when no rate is available).
    class ConvertTag < BaseTag
      def render(context)
        amount = resolve(@args[0], context)
        from = resolve(@args[1], context)
        to = resolve(@args[2], context)
        return amount.to_s if snapshot.nil?

        converted = snapshot.convert(amount, from, to)
        (converted ? converted.to_f : amount).to_s
      end
    end

    # `{% unirate_price AMOUNT FROM TO %}` -> converted amount formatted in TO.
    class PriceTag < BaseTag
      def render(context)
        amount = resolve(@args[0], context)
        from = resolve(@args[1], context)
        to = resolve(@args[2], context)
        value = snapshot ? (snapshot.convert(amount, from, to) || amount) : amount
        Formatter.format(value, to)
      end
    end
  end
end

Liquid::Template.register_tag("unirate_rate", Jekyll::Unirate::RateTag)
Liquid::Template.register_tag("unirate_convert", Jekyll::Unirate::ConvertTag)
Liquid::Template.register_tag("unirate_price", Jekyll::Unirate::PriceTag)
