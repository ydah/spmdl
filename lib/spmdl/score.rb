class ScoreCompiler
  def initialize(score_path, out_path)
    @score_path = score_path
    @out_path = out_path
    @title = "spmdl"
    @bpm = 120
    @tpq = TPQ_DEFAULT
    @track_chunks = []
    @music_track_count = 0
    @current_open = 0
    @track = []
    @pending_delta = 0
    @channel = 0
    @program = 0
    @velocity = 96
    @default_dur = "q"
  end

  def compile
    if !File.exist?(@score_path)
      error_puts("score file not found: " + @score_path)
      return 1
    end
    if path_looks_like_directory(@score_path) == 1
      error_puts("could not read score file: " + @score_path + ": path looks like a directory")
      return 1
    end

    source = ""
    begin
      source = File.read(@score_path)
    rescue => e
      error_puts("could not read score file: " + @score_path + ": " + e.message)
      return 1
    end
    if source.length < 1
      error_puts("could not read score file: " + @score_path + ": empty file")
      return 1
    end

    lines = source.split("\n")
    i = 0
    while i < lines.length
      if compile_line(lines[i], i + 1) != 0
        return 1
      end
      i = i + 1
    end

    finish_current_track
    midi = build_midi_bytes
    if path_looks_like_directory(@out_path) == 1
      error_puts("could not write output file: " + @out_path + ": path looks like a directory")
      return 1
    end
    begin
      File.write(@out_path, midi.pack("C*"))
    rescue => e
      error_puts("could not write output file: " + @out_path + ": " + e.message)
      return 1
    end
    if !File.exist?(@out_path)
      error_puts("could not write output file: " + @out_path)
      return 1
    end
    if output_matches_midi(midi) == 0
      error_puts("could not write output file: " + @out_path)
      return 1
    end
    puts "wrote " + @out_path + " tracks=" + (@music_track_count + 1).to_s + " bytes=" + midi.length.to_s
    0
  end

  def output_matches_midi(midi)
    bytes = []
    begin
      bytes = File.binread(@out_path).bytes
    rescue
      return 0
    end
    if bytes.length != midi.length
      return 0
    end
    i = 0
    while i < midi.length
      if bytes[i] != midi[i]
        return 0
      end
      i = i + 1
    end
    1
  end

  def compile_line(source_line, line_no)
    line = source_line.strip
    if line.length < 1
      return 0
    end

    first = line[0]
    if first == "#" || first == ";"
      return 0
    end

    words = split_words(line)
    cmd = words[0]

    if cmd == "title"
      return compile_title(words, line_no)
    end
    if cmd == "tempo"
      return compile_tempo(words, line_no)
    end
    if cmd == "tpq"
      return compile_tpq(words, line_no)
    end
    if cmd == "track"
      return compile_track(words, line_no)
    end
    if cmd == "channel"
      return compile_channel(words, line_no)
    end
    if cmd == "program"
      return compile_program(words, line_no)
    end
    if cmd == "velocity"
      return compile_velocity(words, line_no)
    end
    if cmd == "default"
      return compile_default(words, line_no)
    end
    if cmd == "euclid"
      return compile_euclid(words, line_no)
    end

    compile_note_words(words, line_no)
  end

  def open_default_track
    if @current_open == 0
      @track = start_music_track("track", @channel, @program)
      @pending_delta = 0
      @current_open = 1
    end
  end

  def finish_current_track
    if @current_open == 1
      put_end_track(@track, @pending_delta)
      append_track_chunk(@track_chunks, @track)
      @music_track_count = @music_track_count + 1
      @current_open = 0
      @pending_delta = 0
    end
  end

  def build_midi_bytes
    midi = []
    put_ascii(midi, "MThd")
    put_be32(midi, 6)
    put_be16(midi, 1)
    put_be16(midi, @music_track_count + 1)
    put_be16(midi, @tpq)
    append_track_chunk(midi, conductor_track(@title, @bpm))
    put_buffer(midi, @track_chunks)
    midi
  end
end

def make_midi(score_path, out_path)
  ScoreCompiler.new(score_path, out_path).compile
end
