# hemoforge

**Forged from Rust. Reborn in Blood.**

HemoForge is a modular game engine in [Anomaly Blood](https://blood-lang.org/).
The current foundation runs deterministic headless simulations. The demo
moves an entity through six fixed updates, propagates a parent transform,
drains messages and removes a temporary entity.

Follow [setup](docs/development/BUILD.md) for the pinned Linux toolchain.

```sh
export PATH="$HOME/.local/share/hemoforge:$PATH"
blood pkg fetch
blood --frozen check
blood lint
BLOOD_NO_VERDICT_CACHE=1 blood test
mkdir -p out
blood --frozen build headless.main --release -o out/headless
./out/headless
```

Expected output is `entities=2 x=8.0 messages=7 ns=60000000`.

See the [example](examples/headless/main.blood), [architecture](docs/architecture/OVERVIEW.md),
[status](docs/roadmap/STATUS.md), [coverage](docs/compatibility/PORTING-MATRIX.md)
and [contribution guide](CONTRIBUTING.md).

## License

HemoForge is licensed under either of:

- MIT License
- Apache License, Version 2.0

at your option, except where otherwise noted.

## Acknowledgments

HemoForge is an independent port of the Bevy game
engine architecture to the Blood programming language.

HemoForge is not affiliated with or endorsed by
the Bevy project or Anomaly.
