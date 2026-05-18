# spmdl

`spmdl` is a small Standard MIDI File tool written in Spinel-friendly Ruby.

It converts text score files to MIDI files and can scan MIDI files for a compact summary.

## Requirements

- Ruby
- Spinel, optional, for building the native executable

## Usage

Run with Ruby:

```sh
ruby exe/spmdl.rb make examples/01_demo.score /tmp/spmdl-demo.mid
ruby exe/spmdl.rb scan /tmp/spmdl-demo.mid
```

After building with Spinel:

```sh
make build SPINEL=/path/to/spinel/spinel
out/spmdl make examples/01_demo.score /tmp/spmdl-demo.mid
out/spmdl scan /tmp/spmdl-demo.mid
```

See `examples/README.md` for sample score files.

## Development

```sh
make ci
make check
make examples
make clean
```

- `make ci` runs Ruby-only checks.
- `make check` builds `out/spmdl` and runs the full check suite.
- `make examples` renders example MIDI files under `out/examples/`.
- `make clean` removes generated output.
