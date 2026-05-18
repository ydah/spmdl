def note_number(name)
  if name == "r" || name == "R" || name == "rest" || name == "REST"
    return -1
  end

  if name == "BD" || name == "bd" || name == "KICK" || name == "kick"
    return 36
  end
  if name == "SN" || name == "sn" || name == "SNARE" || name == "snare"
    return 38
  end
  if name == "CLAP" || name == "clap"
    return 39
  end
  if name == "HH" || name == "hh" || name == "HAT" || name == "hat"
    return 42
  end
  if name == "OH" || name == "oh" || name == "OPENHAT" || name == "openhat"
    return 46
  end
  if name == "RIDE" || name == "ride"
    return 51
  end

  if name.length < 2
    return -2
  end

  c = name[0]
  semi = -100
  if c == "C" || c == "c"
    semi = 0
  end
  if c == "D" || c == "d"
    semi = 2
  end
  if c == "E" || c == "e"
    semi = 4
  end
  if c == "F" || c == "f"
    semi = 5
  end
  if c == "G" || c == "g"
    semi = 7
  end
  if c == "A" || c == "a"
    semi = 9
  end
  if c == "B" || c == "b"
    semi = 11
  end
  if semi < 0
    return -2
  end

  idx = 1
  if name.length > 2
    a = name[1]
    if a == "#"
      semi = semi + 1
      idx = 2
    end
    if a == "b"
      semi = semi - 1
      idx = 2
    end
  end

  if idx >= name.length
    return -2
  end
  oct_text = name[idx, name.length - idx]
  oct = signed_int_value(oct_text)
  if oct == SPMDL_INT_INVALID
    return -2
  end
  pitch = (oct + 1) * 12 + semi
  if pitch < 0 || pitch > 127
    return -2
  end
  pitch
end

def valid_note_group_text(note_text, line_no)
  if note_text.length < 1
    line_error(line_no, "empty note token")
    return 0
  end

  previous_plus = 1
  i = 0
  while i < note_text.length
    if note_text[i] == "+"
      if previous_plus == 1
        line_error(line_no, "invalid note group: " + note_text)
        return 0
      end
      previous_plus = 1
    else
      previous_plus = 0
    end
    i = i + 1
  end

  if previous_plus == 1
    line_error(line_no, "invalid note group: " + note_text)
    return 0
  end
  1
end
