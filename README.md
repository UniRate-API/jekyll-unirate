# jekyll-unirate

[![CI](https://github.com/UniRate-API/jekyll-unirate/actions/workflows/ci.yml/badge.svg)](https://github.com/UniRate-API/jekyll-unirate/actions/workflows/ci.yml)
[![Gem Version](https://img.shields.io/gem/v/jekyll-unirate)](https://rubygems.org/gems/jekyll-unirate)

Currency conversion and live exchange rates for [Jekyll](https://jekyllrb.com),
powered by the [UniRate API](https://unirateapi.com).

`jekyll-unirate` fetches **one** exchange-rate snapshot at build time and
exposes Liquid filters and tags to convert amounts, format prices, and look up
rates anywhere in your site. Every cross-rate is derived on demand from a single
base snapshot, so one HTTP request covers all currency pairs — and if the API is
briefly unreachable, **your build still succeeds** with amounts rendered
unconverted rather than failing.

## Installation

Add the gem to your site's `Gemfile`, in the `:jekyll_plugins` group:

```ruby
group :jekyll_plugins do
  gem "jekyll-unirate"
end
```

Then `bundle install`. (Or add `jekyll-unirate` to the `plugins:` list in
`_config.yml` if you manage plugins there.)

## Configuration

Configure the plugin under a `unirate:` key in `_config.yml`:

```yaml
unirate:
  base: USD                 # currency the rate snapshot is fetched against
  default_currency: USD     # display currency for formatting helpers
  base_url: https://api.unirateapi.com
  timeout: 30
  # api_key: ...            # prefer the UNIRATE_API_KEY env var (see below)
```

### API key

Get a free key at [unirateapi.com](https://unirateapi.com). Provide it via the
`UNIRATE_API_KEY` environment variable so it never gets committed to your site
repository:

```bash
UNIRATE_API_KEY=your-key bundle exec jekyll build
```

The env var takes precedence; `unirate.api_key` in `_config.yml` is a fallback.
If no key is configured, the build still runs — helpers just render amounts
unconverted and a warning is logged.

## Usage

### Filters

```liquid
{{ "USD" | unirate_rate: "EUR" }}          {%- comment %} 0.92 {% endcomment -%}
{{ 100   | unirate_convert: "USD", "EUR" }} {%- comment %} 92.0 {% endcomment -%}
{{ 92.5  | unirate_money: "EUR" }}          {%- comment %} €92.50 {% endcomment -%}
{{ 100   | unirate_price: "USD", "EUR" }}   {%- comment %} €92.00 {% endcomment -%}
```

| Filter | Returns |
|---|---|
| `unirate_rate: from, to` | Numeric exchange rate (empty if unknown) |
| `unirate_convert: from, to` | Converted number (falls back to the input amount) |
| `unirate_money: currency` | A bare amount formatted with the currency symbol |
| `unirate_price: from, to` | Converted **and** formatted in the target currency |

Front-matter variables work as arguments too:

```liquid
{{ page.price | unirate_price: page.base_currency, site.currency }}
```

### Tags

```liquid
{% unirate_rate USD EUR %}            {%- comment %} 0.92 {% endcomment -%}
{% unirate_convert 100 USD EUR %}     {%- comment %} 92.0 {% endcomment -%}
{% unirate_price 100 USD EUR %}       {%- comment %} €92.00 {% endcomment -%}
```

Tag arguments may be literals (quoted or bare) or Liquid variables resolved
against the current context:

```liquid
{% unirate_price item.price USD page.currency %}
```

### Raw rate data

The full snapshot is also published to `site.data["unirate"]` so you can iterate
it directly:

```liquid
Rates as of build (base {{ site.data.unirate.base }}):
{% for pair in site.data.unirate.rates %}
  1 {{ site.data.unirate.base }} = {{ pair[1] }} {{ pair[0] }}
{% endfor %}
```

`site.data.unirate.updated` is `true` when rates loaded successfully and `false`
when the fetch was skipped or failed.

## Formatting

`unirate_money` / `unirate_price` use a lightweight built-in formatter (symbol
table + `#,##0.00` grouping, with zero-decimal currencies like JPY handled).
It is intentionally dependency-free and not a substitute for full locale-aware
i18n — for anything richer, use `unirate_convert` to get the number and format
it yourself.

## Graceful degradation

This plugin is built to **never break your build**:

- No API key → fetch skipped, amounts render unconverted, warning logged.
- API error / network failure → warning logged, build continues, helpers fall
  back to the input amount.

Mapped API responses: `401` (bad/missing key), `403` (Pro-gated endpoint),
`404` (unknown currency), `429` (rate limit), plus network and malformed-response
errors.

## Development

```bash
bundle install
bundle exec rspec      # WebMock-based mock tests
bundle exec rubocop
```

<!-- unirate-ecosystem-footer:start -->
## UniRate ecosystem

UniRate ships official integrations for 40+ ecosystems, all maintained under the
[UniRate-API](https://github.com/UniRate-API) org.

**Core clients (9 languages)**
[Python](https://github.com/UniRate-API/unirate-api-python) ·
[Node.js / TypeScript](https://github.com/UniRate-API/unirate-api-nodejs) ·
[Go](https://github.com/UniRate-API/unirate-api-go) ·
[Rust](https://github.com/UniRate-API/unirate-api-rust) ·
[Java](https://github.com/UniRate-API/unirate-api-java) ·
[Ruby](https://github.com/UniRate-API/unirate-api-ruby) ·
[PHP](https://github.com/UniRate-API/unirate-api-php) ·
[.NET](https://github.com/UniRate-API/unirate-api-dotnet) ·
[Swift](https://github.com/UniRate-API/unirate-api-swift)

**JavaScript / TypeScript**
[React](https://github.com/UniRate-API/react-unirate) ·
[Next.js](https://github.com/UniRate-API/next-unirate) ·
[Remix](https://github.com/UniRate-API/remix-unirate) ·
[SvelteKit](https://github.com/UniRate-API/sveltekit-unirate) ·
[Vue](https://github.com/UniRate-API/vue-unirate) ·
[Angular](https://github.com/UniRate-API/angular-unirate) ·
[Nuxt](https://github.com/UniRate-API/nuxt-unirate) ·
[NestJS](https://github.com/UniRate-API/nestjs-unirate) ·
[tRPC](https://github.com/UniRate-API/trpc-unirate)

**Static-site generators**
[Astro](https://github.com/UniRate-API/astro-unirate) ·
[Eleventy](https://github.com/UniRate-API/eleventy-unirate) ·
[Hugo](https://github.com/UniRate-API/hugo-unirate) ·
[Jekyll](https://github.com/UniRate-API/jekyll-unirate)

**CMS & e-commerce**
[Wagtail](https://github.com/UniRate-API/wagtail-unirate) ·
[WordPress](https://github.com/UniRate-API/unirate-currency-converter) ·
[WooCommerce](https://github.com/UniRate-API/unirate-woocs) ·
[Drupal](https://github.com/UniRate-API/drupal-unirate) ·
[Strapi](https://github.com/UniRate-API/strapi-plugin-unirate) ·
[Medusa](https://github.com/UniRate-API/medusa-plugin-unirate) ·
[Symfony](https://github.com/UniRate-API/unirate-bundle) ·
[Laravel](https://github.com/UniRate-API/laravel-money-unirate) ·
[Directus](https://github.com/UniRate-API/directus-extension-unirate)

**Data, AI & backend**
[LangChain (Python)](https://github.com/UniRate-API/langchain-unirate) ·
[LangChain.js](https://github.com/UniRate-API/langchain-js-unirate) ·
[FastAPI](https://github.com/UniRate-API/fastapi-unirate) ·
[Flask](https://github.com/UniRate-API/flask-unirate) ·
[Django REST Framework](https://github.com/UniRate-API/djangorestframework-unirate) ·
[Apache Airflow](https://github.com/UniRate-API/airflow-provider-unirate) ·
[dbt](https://github.com/UniRate-API/dbt-unirate)

**Platform & tools**
[MCP server](https://github.com/UniRate-API/unirate-mcp) ·
[CLI](https://github.com/UniRate-API/unirate-cli) ·
[Cloudflare Workers](https://github.com/UniRate-API/cloudflare-workers-unirate) ·
[Home Assistant](https://github.com/UniRate-API/unirate-home-assistant) ·
[n8n](https://github.com/UniRate-API/n8n-nodes-unirate) ·
[Google Sheets](https://github.com/UniRate-API/unirate-sheets) ·
[VS Code](https://github.com/UniRate-API/vscode-unirate) ·
[Obsidian](https://github.com/UniRate-API/obsidian-currency)

**Money library bridges**
[money gem (Ruby)](https://github.com/UniRate-API/money-unirate-api) ·
[NodaMoney (.NET)](https://github.com/UniRate-API/UniRateApi.NodaMoney)

Get a free API key at [unirateapi.com](https://unirateapi.com).
<!-- unirate-ecosystem-footer:end -->

## License

MIT — see [LICENSE](LICENSE).