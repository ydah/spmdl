TPQ_DEFAULT = 480

def put_byte(buf, n)
  buf.push(n % 256)
  buf
end

def put_ascii(buf, text)
  bytes = text.bytes
  put_buffer(buf, bytes)
end

def put_buffer(buf, bytes)
  i = 0
  while i < bytes.length
    put_byte(buf, bytes[i])
    i = i + 1
  end
  buf
end

def put_be16(buf, n)
  put_byte(buf, (n / 256) % 256)
  put_byte(buf, n % 256)
  buf
end

def put_be24(buf, n)
  put_byte(buf, (n / 65536) % 256)
  put_byte(buf, (n / 256) % 256)
  put_byte(buf, n % 256)
  buf
end

def put_be32(buf, n)
  put_byte(buf, (n / 16777216) % 256)
  put_byte(buf, (n / 65536) % 256)
  put_byte(buf, (n / 256) % 256)
  put_byte(buf, n % 256)
  buf
end

def put_vlq(buf, n)
  stack = []
  stack.push(n % 128)
  n = n / 128
  while n > 0
    stack.push((n % 128) + 128)
    n = n / 128
  end

  i = stack.length - 1
  while i >= 0
    put_byte(buf, stack[i])
    i = i - 1
  end
  buf
end

def put_meta_text(track, delta, meta_type, text)
  put_vlq(track, delta)
  put_byte(track, 255)
  put_byte(track, meta_type)
  data = text.bytes
  put_vlq(track, data.length)
  put_buffer(track, data)
end

def put_tempo(track, delta, bpm)
  us = 60000000 / bpm
  put_vlq(track, delta)
  put_byte(track, 255)
  put_byte(track, 81)
  put_byte(track, 3)
  put_be24(track, us)
end

def put_program(track, delta, channel, program)
  put_vlq(track, delta)
  put_byte(track, 192 + channel)
  put_byte(track, program)
end

def put_end_track(track, delta)
  put_vlq(track, delta)
  put_byte(track, 255)
  put_byte(track, 47)
  put_byte(track, 0)
end

def start_music_track(name, channel, program)
  track = []
  put_meta_text(track, 0, 3, name)
  put_program(track, 0, channel, program)
  track
end

def conductor_track(title, bpm)
  track = []
  put_meta_text(track, 0, 3, title)
  put_tempo(track, 0, bpm)
  put_end_track(track, 0)
  track
end

def append_track_chunk(out, track)
  put_ascii(out, "MTrk")
  put_be32(out, track.length)
  put_buffer(out, track)
end

def read_be16(bytes, pos)
  (bytes[pos] * 256) + bytes[pos + 1]
end

def read_be32(bytes, pos)
  (bytes[pos] * 16777216) + (bytes[pos + 1] * 65536) + (bytes[pos + 2] * 256) + bytes[pos + 3]
end

def read_vlq(bytes, pos, limit)
  value = 0
  done = 0
  count = 0
  while done == 0 && pos < limit && count < 4
    b = bytes[pos]
    pos = pos + 1
    count = count + 1
    if b >= 128
      value = (value * 128) + (b - 128)
    else
      value = (value * 128) + b
      done = 1
    end
  end
  [value, pos, done]
end
