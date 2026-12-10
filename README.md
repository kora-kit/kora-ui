# kora-ui

The shared Flutter design system for every Kora app, in the package `packages/kora_ui`: colour, spacing, radius, type and motion tokens, light and dark themes, and the components the apps build their screens from (scaffold, buttons, inputs, sheets, list rows, empty states and more).

It holds no app screens, no copy and no app state, and depends on no platform plugin and no state-management package. Apps pass their own strings in. The rules every change follows are in [`AGENTS.md`](AGENTS.md).

## Using it

Apps depend on it by path during development:

```yaml
dependencies:
  kora_ui:
    path: ../../../kora-ui/packages/kora_ui
```

## Checks

From `packages/kora_ui`:

```sh
dart format --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
```

## The Kora suite

Kora is a set of free, open-source, offline-first phone apps that share one Rust engine and one Flutter design system. Each part lives in its own repository:

| Repository | What it is |
| --- | --- |
| [kora-core](https://github.com/kora-kit/kora-core) | Shared Rust engine: typed command bus and encrypted SQLite storage |
| [kora-ui](https://github.com/kora-kit/kora-ui) | Shared Flutter design system: tokens, theme and components |
| [kora-scan](https://github.com/kora-kit/kora-scan) | Kora Scan, an offline document scanner |
| [kora-clean](https://github.com/kora-kit/kora-clean) | Kora Clean, a photo and video library cleaner |
| [kora-remote](https://github.com/kora-kit/kora-remote) | Kora Remote, a remote for your own TVs and streaming devices |

Website: [kora-kit.github.io](https://kora-kit.github.io)

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE))
- MIT License ([LICENSE-MIT](LICENSE-MIT))

at your option. Third-party material and its licences are listed in [ATTRIBUTION.md](ATTRIBUTION.md) and [NOTICE](NOTICE).

Unless you state otherwise, any contribution you submit for inclusion in this repository is dual licensed as above, without any additional terms or conditions.
