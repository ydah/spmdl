def emit_note_group(track, note_text, ticks, channel, velocity, pending_delta, line_no)
  if valid_note_group_text(note_text, line_no) == 0
    return -1
  end
  names = note_text.split("+")

  i = 0
  while i < names.length
    if note_number(names[i]) == -2
      line_error(line_no, "unknown note: " + names[i])
      return -1
    end
    i = i + 1
  end

  started = 0
  i = 0
  while i < names.length
    n = note_number(names[i])
    if n >= 0
      if started == 0
        put_vlq(track, pending_delta)
        pending_delta = 0
        started = 1
      else
        put_vlq(track, 0)
      end
      put_byte(track, 144 + channel)
      put_byte(track, n)
      put_byte(track, velocity)
    end
    i = i + 1
  end

  if started == 0
    return pending_delta + ticks
  end

  i = 0
  first_off = 1
  while i < names.length
    n = note_number(names[i])
    if n >= 0
      if first_off == 1
        put_vlq(track, ticks)
        first_off = 0
      else
        put_vlq(track, 0)
      end
      put_byte(track, 128 + channel)
      put_byte(track, n)
      put_byte(track, 0)
    end
    i = i + 1
  end

  0
end

def emit_token(track, token, default_dur, tpq, channel, velocity, pending_delta, line_no)
  colon_count = 0
  colon_pos = -1
  i = 0
  while i < token.length
    if token[i] == ":"
      colon_count = colon_count + 1
      colon_pos = i
    end
    i = i + 1
  end

  if colon_count > 1
    line_error(line_no, "invalid note token: " + token)
    return -1
  end
  if colon_pos == 0 || colon_pos == token.length - 1
    line_error(line_no, "invalid note token: " + token)
    return -1
  end

  note_text = token
  dur = default_dur
  if colon_count == 1
    note_text = token[0, colon_pos]
    dur = token[colon_pos + 1, token.length - colon_pos - 1]
  end
  ticks = duration_ticks(dur, tpq, line_no)
  if ticks < 0
    return -1
  end
  emit_note_group(track, note_text, ticks, channel, velocity, pending_delta, line_no)
end

def emit_note_number(track, note, ticks, channel, velocity, pending_delta)
  if note < 0
    return pending_delta + ticks
  end

  put_vlq(track, pending_delta)
  put_byte(track, 144 + channel)
  put_byte(track, note)
  put_byte(track, velocity)

  put_vlq(track, ticks)
  put_byte(track, 128 + channel)
  put_byte(track, note)
  put_byte(track, 0)
  0
end

def emit_euclid(track, note, hits, steps, ticks, rotate, channel, velocity, pending_delta)
  if hits > steps
    hits = steps
  end

  i = 0
  while i < steps
    a_pos = i + rotate
    b_pos = i + rotate + 1
    while a_pos < 0
      a_pos = a_pos + steps
    end
    while b_pos < 0
      b_pos = b_pos + steps
    end
    a_pos = a_pos % steps
    b_pos = b_pos % steps

    before = (a_pos * hits) / steps
    after = (b_pos * hits) / steps
    hit = 0
    if b_pos == 0 && hits > 0
      after = ((i + rotate + 1) * hits) / steps
      before = ((i + rotate) * hits) / steps
    end
    if after > before
      hit = 1
    end

    if hit == 1
      pending_delta = emit_note_number(track, note, ticks, channel, velocity, pending_delta)
    else
      pending_delta = pending_delta + ticks
    end
    i = i + 1
  end
  pending_delta
end
