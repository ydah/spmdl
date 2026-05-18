# spmdl examples

Each file is a complete score that can be rendered directly:

```sh
ruby exe/spmdl.rb make examples/01_demo.score /tmp/spmdl-demo.mid
out/spmdl make examples/01_demo.score /tmp/spmdl-demo.mid
```

Recommended first pass:

- `01_demo.score`: lead, chords, bass, and drums in one compact demo
- `02_major_scale.score`: basic notes and quarter notes
- `03_minor_phrase.score`: accidentals and rests
- `04_chord_blocks.score`: chord tokens with `+`
- `05_bass_and_lead.score`: two melodic tracks
- `06_drum_grid.score`: basic General MIDI drums
- `07_euclidean_drums.score`: Euclidean rhythm commands
- `08_dotted_durations.score`: dotted durations
- `09_raw_ticks.score`: numeric tick durations
- `10_call_response.score`: alternating lead phrases
- `11_arpeggio_study.score`: broken chords
- `12_pad_progression.score`: long sustained chords
- `13_poly_meter.score`: tracks with different phrase lengths
- `14_drum_break.score`: kick, snare, hats, open hats
- `15_minimal_loop.score`: compact loop sketch
- `16_full_arrangement.score`: lead, chords, bass, and drums
