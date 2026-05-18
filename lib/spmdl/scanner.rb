def scan_midi(path)
  if !File.exist?(path)
    error_puts("MIDI file not found: " + path)
    return 1
  end
  if path_looks_like_directory(path) == 1
    error_puts("could not read MIDI file: " + path + ": path looks like a directory")
    return 1
  end

  bytes = []
  begin
    bytes = File.binread(path).bytes
  rescue => e
    error_puts("could not read MIDI file: " + path + ": " + e.message)
    return 1
  end
  if bytes.length < 14
    error_puts("not a MIDI file: too short")
    return 1
  end
  if bytes[0] != 77 || bytes[1] != 84 || bytes[2] != 104 || bytes[3] != 100
    error_puts("not a MIDI file: missing MThd")
    return 1
  end

  header_len = read_be32(bytes, 4)
  if header_len < 6
    error_puts("not a MIDI file: bad header length")
    return 1
  end
  if 8 + header_len > bytes.length
    error_puts("not a MIDI file: truncated header")
    return 1
  end
  format = read_be16(bytes, 8)
  if format > 2
    error_puts("not a MIDI file: unsupported format " + format.to_s)
    return 1
  end
  track_count = read_be16(bytes, 10)
  division = read_be16(bytes, 12)
  puts "format=" + format.to_s + " tracks=" + track_count.to_s + " division=" + division.to_s

  pos = 8 + header_len
  t = 0
  while t < track_count && pos + 8 <= bytes.length
    if bytes[pos] != 77 || bytes[pos + 1] != 84 || bytes[pos + 2] != 114 || bytes[pos + 3] != 107
      error_puts("track " + t.to_s + ": missing MTrk")
      return 1
    end
    len = read_be32(bytes, pos + 4)
    pos = pos + 8
    end_pos = pos + len
    if end_pos > bytes.length
      error_puts("track " + t.to_s + ": truncated")
      return 1
    end
    abs_tick = 0
    running = 0
    note_on = 0
    note_off = 0
    programs = 0
    tempos = 0
    metas = 0
    sysex = 0

    while pos < end_pos
      r = read_vlq(bytes, pos, end_pos)
      if r[2] == 0
        error_puts("track " + t.to_s + ": invalid delta-time")
        return 1
      end
      delta = r[0]
      pos = r[1]
      abs_tick = abs_tick + delta
      if pos >= end_pos
        error_puts("track " + t.to_s + ": truncated event")
        return 1
      else
        b = bytes[pos]
        status = b
        if b < 128
          if running == 0
            error_puts("track " + t.to_s + ": missing running status")
            return 1
          end
          status = running
        else
          pos = pos + 1
          if status < 240
            running = status
          end
        end

        if status == 255
          metas = metas + 1
          if pos >= end_pos
            error_puts("track " + t.to_s + ": truncated meta event")
            return 1
          end
          meta_type = bytes[pos]
          pos = pos + 1
          r2 = read_vlq(bytes, pos, end_pos)
          if r2[2] == 0
            error_puts("track " + t.to_s + ": invalid meta length")
            return 1
          end
          mlen = r2[0]
          pos = r2[1]
          if pos + mlen > end_pos
            error_puts("track " + t.to_s + ": truncated meta data")
            return 1
          end
          if meta_type == 81
            tempos = tempos + 1
          end
          pos = pos + mlen
        elsif status == 240 || status == 247
          sysex = sysex + 1
          r3 = read_vlq(bytes, pos, end_pos)
          if r3[2] == 0
            error_puts("track " + t.to_s + ": invalid sysex length")
            return 1
          end
          slen = r3[0]
          pos = r3[1]
          if pos + slen > end_pos
            error_puts("track " + t.to_s + ": truncated sysex data")
            return 1
          end
          pos = pos + slen
        elsif status >= 240
          error_puts("track " + t.to_s + ": unsupported status " + status.to_s)
          return 1
        else
          hi = status / 16
          if hi < 8 || hi > 14
            error_puts("track " + t.to_s + ": invalid status " + status.to_s)
            return 1
          end
          if hi == 12 || hi == 13
            if pos >= end_pos || bytes[pos] >= 128
              error_puts("track " + t.to_s + ": truncated channel event")
              return 1
            end
            if hi == 12
              programs = programs + 1
            end
            pos = pos + 1
          else
            if pos + 1 >= end_pos || bytes[pos] >= 128 || bytes[pos + 1] >= 128
              error_puts("track " + t.to_s + ": truncated channel event")
              return 1
            end
            d2 = bytes[pos + 1]
            if hi == 9
              if d2 == 0
                note_off = note_off + 1
              else
                note_on = note_on + 1
              end
            end
            if hi == 8
              note_off = note_off + 1
            end
            pos = pos + 2
          end
        end
      end
    end

    puts "track " + t.to_s + ": bytes=" + len.to_s + " end_tick=" + abs_tick.to_s + " note_on=" + note_on.to_s + " note_off=" + note_off.to_s + " program=" + programs.to_s + " tempo=" + tempos.to_s + " meta=" + metas.to_s + " sysex=" + sysex.to_s
    pos = end_pos
    t = t + 1
  end

  if t < track_count
    error_puts("truncated MIDI file")
    return 1
  end
  0
end
