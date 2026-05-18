class ScoreCompiler
  def compile_title(words, line_no)
    if command_exact(words, 2, "title NAME", line_no) == 0
      return 1
    end
    @title = words[1]
    0
  end

  def compile_tempo(words, line_no)
    if command_exact(words, 2, "tempo BPM", line_no) == 0
      return 1
    end
    v = bounded_int_value(words[1], 4, 1000, "tempo", line_no)
    if v == SPMDL_INT_INVALID
      return 1
    end
    @bpm = v
    0
  end

  def compile_tpq(words, line_no)
    if command_exact(words, 2, "tpq TICKS_PER_QUARTER", line_no) == 0
      return 1
    end
    v = bounded_int_value(words[1], 8, 32767, "tpq", line_no)
    if v == SPMDL_INT_INVALID
      return 1
    end
    @tpq = v
    0
  end

  def compile_track(words, line_no)
    finish_current_track
    @channel = 0
    @program = 0
    @velocity = 96
    @default_dur = "q"

    tname = "track"
    if words.length > 1
      tname = words[1]
    end
    if command_between(words, 1, 5, "track [NAME [CHANNEL [PROGRAM [VELOCITY]]]]", line_no) == 0
      return 1
    end
    if parse_optional_track_numbers(words, line_no) != 0
      return 1
    end

    @track = start_music_track(tname, @channel, @program)
    @pending_delta = 0
    @current_open = 1
    0
  end

  def parse_optional_track_numbers(words, line_no)
    if words.length > 2
      @channel = bounded_int_value(words[2], 0, 15, "channel", line_no)
      if @channel == SPMDL_INT_INVALID
        return 1
      end
    end
    if words.length > 3
      @program = bounded_int_value(words[3], 0, 127, "program", line_no)
      if @program == SPMDL_INT_INVALID
        return 1
      end
    end
    if words.length > 4
      @velocity = bounded_int_value(words[4], 1, 127, "velocity", line_no)
      if @velocity == SPMDL_INT_INVALID
        return 1
      end
    end
    0
  end

  def compile_channel(words, line_no)
    if command_exact(words, 2, "channel CHANNEL", line_no) == 0
      return 1
    end
    @channel = bounded_int_value(words[1], 0, 15, "channel", line_no)
    if @channel == SPMDL_INT_INVALID
      return 1
    end
    0
  end

  def compile_program(words, line_no)
    if command_exact(words, 2, "program PROGRAM", line_no) == 0
      return 1
    end
    @program = bounded_int_value(words[1], 0, 127, "program", line_no)
    if @program == SPMDL_INT_INVALID
      return 1
    end
    if @current_open == 1
      put_program(@track, @pending_delta, @channel, @program)
      @pending_delta = 0
    end
    0
  end

  def compile_velocity(words, line_no)
    if command_exact(words, 2, "velocity VELOCITY", line_no) == 0
      return 1
    end
    @velocity = bounded_int_value(words[1], 1, 127, "velocity", line_no)
    if @velocity == SPMDL_INT_INVALID
      return 1
    end
    0
  end

  def compile_default(words, line_no)
    if command_exact(words, 2, "default DURATION", line_no) == 0
      return 1
    end
    if duration_ticks(words[1], @tpq, line_no) < 0
      return 1
    end
    @default_dur = words[1]
    0
  end

  def compile_euclid(words, line_no)
    if command_between(words, 5, 6, "euclid NOTE HITS STEPS DUR [ROTATE]", line_no) == 0
      return 1
    end
    open_default_track
    note = note_number(words[1])
    if note == -2
      line_error(line_no, "unknown note: " + words[1])
      return 1
    end
    hits = bounded_int_value(words[2], 0, 100000, "hits", line_no)
    if hits == SPMDL_INT_INVALID
      return 1
    end
    steps = bounded_int_value(words[3], 1, 100000, "steps", line_no)
    if steps == SPMDL_INT_INVALID
      return 1
    end
    ticks = duration_ticks(words[4], @tpq, line_no)
    if ticks < 0
      return 1
    end
    rotate = 0
    if words.length > 5
      rotate = bounded_int_value(words[5], -100000, 100000, "rotate", line_no)
      if rotate == SPMDL_INT_INVALID
        return 1
      end
    end
    @pending_delta = emit_euclid(@track, note, hits, steps, ticks, rotate, @channel, @velocity, @pending_delta)
    0
  end

  def compile_note_words(words, line_no)
    open_default_track
    j = 0
    while j < words.length
      @pending_delta = emit_token(@track, words[j], @default_dur, @tpq, @channel, @velocity, @pending_delta, line_no)
      if @pending_delta < 0
        return 1
      end
      j = j + 1
    end
    0
  end
end
