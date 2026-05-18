ROOT = File.expand_path("..", __dir__)
RUBY_ENTRYPOINT = "ruby exe/spmdl.rb"
NATIVE_ENTRYPOINT = "out/spmdl"
TMP_ROOT = File.expand_path(ENV["RUNNER_TEMP"] || ENV["TMPDIR"] || "/tmp")

def tmp_path(name)
  File.join(TMP_ROOT, name)
end

def run_ok(cmd)
  puts "$ " + cmd
  if !system(cmd)
    puts "failed: " + cmd
    exit(1)
  end
end

def capture_ok(cmd)
  puts "$ " + cmd
  output = `#{cmd} 2>&1`
  print output
  if !$?.success?
    puts "failed: " + cmd
    exit(1)
  end
  output
end

def run_fail(cmd)
  puts "$ " + cmd
  output = `#{cmd} 2>&1`
  print output
  if $?.success?
    puts "unexpected success: " + cmd
    exit(1)
  end
  if output.include?("Traceback")
    puts "unexpected Ruby traceback: " + cmd
    exit(1)
  end
end

def expect_fail(cmd, expected)
  puts "$ " + cmd
  output = `#{cmd} 2>&1`
  print output
  if $?.success?
    puts "unexpected success: " + cmd
    exit(1)
  end
  if !output.include?(expected)
    puts "expected failure output containing: " + expected
    exit(1)
  end
  if output.include?("Traceback")
    puts "unexpected Ruby traceback: " + cmd
    exit(1)
  end
end

def expect_scan(cmd, expected_tracks, expected_note_on)
  output = capture_ok(cmd)
  header = "format=1 tracks=" + expected_tracks.to_s + " "
  if !output.include?(header)
    puts "expected scan header containing: " + header
    exit(1)
  end
  notes = 0
  output.scan(/note_on=(\d+)/).each do |match|
    notes = notes + match[0].to_i
  end
  if notes != expected_note_on
    puts "expected note_on total " + expected_note_on.to_s + ", got " + notes.to_s
    exit(1)
  end
end

EXAMPLE_EXPECTATIONS = {
  "01_demo" => [6, 59],
  "02_major_scale" => [2, 16],
  "03_minor_phrase" => [2, 18],
  "04_chord_blocks" => [2, 24],
  "05_bass_and_lead" => [3, 28],
  "06_drum_grid" => [4, 22],
  "07_euclidean_drums" => [5, 26],
  "08_dotted_durations" => [2, 10],
  "09_raw_ticks" => [2, 15],
  "10_call_response" => [3, 16],
  "11_arpeggio_study" => [2, 32],
  "12_pad_progression" => [3, 20],
  "13_poly_meter" => [4, 31],
  "14_drum_break" => [4, 27],
  "15_minimal_loop" => [4, 12],
  "16_full_arrangement" => [7, 84],
}

def check_examples(prefix, suffix)
  Dir.glob("examples/*.score").sort.each do |path|
    name = File.basename(path, ".score")
    out = tmp_path("spmdl-example-" + name + "-" + suffix + ".mid")
    run_ok(prefix + " make " + path + " " + out)
    expected = EXAMPLE_EXPECTATIONS[name]
    expect_scan(prefix + " scan " + out, expected[0], expected[1])
  end
end

Dir.chdir(ROOT) do
  demo_score = "examples/01_demo.score"
  ruby_check_midi = tmp_path("spmdl-ruby-check.mid")
  ruby_spacing_midi = tmp_path("spmdl-spacing-ruby.mid")
  bin_check_midi = tmp_path("spmdl-bin-check.mid")
  bin_spacing_midi = tmp_path("spmdl-spacing-bin.mid")
  bad_midi = tmp_path("spmdl-invalid-delta.mid")
  File.open(bad_midi, "wb") do |f|
    f.write([
      77, 84, 104, 100, 0, 0, 0, 6, 0, 1, 0, 1, 1, 224,
      77, 84, 114, 107, 0, 0, 0, 5, 129, 129, 129, 129, 0,
    ].pack("C*"))
  end

  run_ok("ruby -c exe/spmdl.rb")
  run_ok("ruby -c lib/spmdl.rb")
  run_ok(RUBY_ENTRYPOINT + " --help")
  run_ok(RUBY_ENTRYPOINT + " make " + demo_score + " " + ruby_check_midi)
  expect_scan(RUBY_ENTRYPOINT + " scan " + ruby_check_midi, 6, 59)
  run_ok(RUBY_ENTRYPOINT + " make test/fixtures/spacing.score " + ruby_spacing_midi)
  expect_scan(RUBY_ENTRYPOINT + " scan " + ruby_spacing_midi, 3, 10)
  check_examples(RUBY_ENTRYPOINT, "ruby")
  run_fail(RUBY_ENTRYPOINT + " make missing.score " + tmp_path("spmdl-missing.mid"))
  run_fail(RUBY_ENTRYPOINT + " make test/fixtures/invalid.score " + tmp_path("spmdl-invalid.mid"))
  run_fail(RUBY_ENTRYPOINT + " make test/fixtures/invalid_note.score " + tmp_path("spmdl-invalid-note.mid"))
  run_fail(RUBY_ENTRYPOINT + " make test/fixtures/invalid_token.score " + tmp_path("spmdl-invalid-token.mid"))
  run_fail(RUBY_ENTRYPOINT + " make test/fixtures/invalid_group.score " + tmp_path("spmdl-invalid-group.mid"))
  expect_fail(RUBY_ENTRYPOINT + " make test/fixtures/invalid_args.score " + tmp_path("spmdl-invalid-args.mid"), "expected tempo BPM")
  expect_fail(RUBY_ENTRYPOINT + " make test/fixtures/invalid_tempo.score " + tmp_path("spmdl-invalid-tempo.mid"), "tempo must be 4..1000")
  expect_fail(RUBY_ENTRYPOINT + " make test/fixtures/invalid_tpq.score " + tmp_path("spmdl-invalid-tpq.mid"), "tpq must be 8..32767")
  expect_fail(RUBY_ENTRYPOINT + " make /tmp " + tmp_path("spmdl-dir-score.mid"), "could not read score file")
  expect_fail(RUBY_ENTRYPOINT + " make " + demo_score + " /", "could not write output file")
  expect_fail(RUBY_ENTRYPOINT + " make " + demo_score + " /tmp", "could not write output file")
  expect_fail(RUBY_ENTRYPOINT + " scan /", "could not read MIDI file")
  expect_fail(RUBY_ENTRYPOINT + " scan /tmp", "could not read MIDI file")
  expect_fail(RUBY_ENTRYPOINT + " scan " + bad_midi, "invalid delta-time")
  expect_fail(RUBY_ENTRYPOINT + " make " + demo_score + " " + tmp_path("spmdl-extra.mid") + " extra", "make requires SCORE.txt and OUT.mid")
  expect_fail(RUBY_ENTRYPOINT + " scan " + ruby_check_midi + " extra", "scan requires FILE.mid")
  run_fail(RUBY_ENTRYPOINT + " unknown")

  if ENV["SPMDL_SKIP_BIN"] != "1" && File.exist?(NATIVE_ENTRYPOINT)
    run_ok(NATIVE_ENTRYPOINT + " --help")
    run_ok(NATIVE_ENTRYPOINT + " make " + demo_score + " " + bin_check_midi)
    expect_scan(NATIVE_ENTRYPOINT + " scan " + bin_check_midi, 6, 59)
    run_ok(NATIVE_ENTRYPOINT + " make test/fixtures/spacing.score " + bin_spacing_midi)
    expect_scan(NATIVE_ENTRYPOINT + " scan " + bin_spacing_midi, 3, 10)
    check_examples(NATIVE_ENTRYPOINT, "bin")
    run_fail(NATIVE_ENTRYPOINT + " make missing.score " + tmp_path("spmdl-missing-bin.mid"))
    run_fail(NATIVE_ENTRYPOINT + " make test/fixtures/invalid.score " + tmp_path("spmdl-invalid-bin.mid"))
    run_fail(NATIVE_ENTRYPOINT + " make test/fixtures/invalid_note.score " + tmp_path("spmdl-invalid-note-bin.mid"))
    run_fail(NATIVE_ENTRYPOINT + " make test/fixtures/invalid_token.score " + tmp_path("spmdl-invalid-token-bin.mid"))
    run_fail(NATIVE_ENTRYPOINT + " make test/fixtures/invalid_group.score " + tmp_path("spmdl-invalid-group-bin.mid"))
    expect_fail(NATIVE_ENTRYPOINT + " make test/fixtures/invalid_args.score " + tmp_path("spmdl-invalid-args-bin.mid"), "expected tempo BPM")
    expect_fail(NATIVE_ENTRYPOINT + " make test/fixtures/invalid_tempo.score " + tmp_path("spmdl-invalid-tempo-bin.mid"), "tempo must be 4..1000")
    expect_fail(NATIVE_ENTRYPOINT + " make test/fixtures/invalid_tpq.score " + tmp_path("spmdl-invalid-tpq-bin.mid"), "tpq must be 8..32767")
    expect_fail(NATIVE_ENTRYPOINT + " make /tmp " + tmp_path("spmdl-dir-score-bin.mid"), "could not read score file")
    expect_fail(NATIVE_ENTRYPOINT + " make " + demo_score + " /", "could not write output file")
    expect_fail(NATIVE_ENTRYPOINT + " make " + demo_score + " /tmp", "could not write output file")
    expect_fail(NATIVE_ENTRYPOINT + " scan /", "could not read MIDI file")
    expect_fail(NATIVE_ENTRYPOINT + " scan /tmp", "could not read MIDI file")
    expect_fail(NATIVE_ENTRYPOINT + " scan " + bad_midi, "invalid delta-time")
    expect_fail(NATIVE_ENTRYPOINT + " make " + demo_score + " " + tmp_path("spmdl-extra-bin.mid") + " extra", "make requires SCORE.txt and OUT.mid")
    expect_fail(NATIVE_ENTRYPOINT + " scan " + bin_check_midi + " extra", "scan requires FILE.mid")
    run_fail(NATIVE_ENTRYPOINT + " unknown")
  end
end
