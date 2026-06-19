# Changelog

All notable changes to this project are documented here. The format is based
on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-06-19

### Added

- Initial release.
- Build-time `Jekyll::Generator` that fetches one single-base exchange-rate
  snapshot from the UniRate API and exposes it to the build.
- Liquid filters: `unirate_rate`, `unirate_convert`, `unirate_money`,
  `unirate_price`.
- Liquid tags: `{% unirate_rate %}`, `{% unirate_convert %}`,
  `{% unirate_price %}`.
- `site.data["unirate"]` rate map for direct template iteration.
- Cross-rates derived on demand from the single-base snapshot.
- Graceful degradation: a failed fetch logs a warning and never breaks the
  build; helpers fall back to unconverted amounts.

[0.1.0]: https://github.com/UniRate-API/jekyll-unirate/releases/tag/v0.1.0
