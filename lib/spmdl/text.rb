SPMDL_INT_INVALID = -2147483648

def error_puts(text)
  $stderr.puts("error: " + text)
end

def line_error(line_no, text)
  error_puts("line " + line_no.to_s + ": " + text)
end

def whitespace_char(ch)
  ch == " " || ch == "\t" || ch == "\r" || ch == "\n"
end

def split_words(text)
  words = []
  word = ""

  i = 0
  while i < text.length
    ch = text[i]
    if whitespace_char(ch)
      if word.length > 0
        words.push(word)
        word = ""
      end
    else
      word = word + ch
    end
    i = i + 1
  end

  if word.length > 0
    words.push(word)
  end
  words
end

def path_looks_like_directory(path)
  if path.length < 1
    return 1
  end
  if path == "." || path == ".."
    return 1
  end
  if path[path.length - 1] == "/"
    return 1
  end
  0
end

def digit_char(ch)
  ch == "0" || ch == "1" || ch == "2" || ch == "3" || ch == "4" ||
    ch == "5" || ch == "6" || ch == "7" || ch == "8" || ch == "9"
end

def signed_int_value(text)
  if text.length < 1
    return SPMDL_INT_INVALID
  end

  i = 0
  if text[0] == "-"
    if text.length < 2
      return SPMDL_INT_INVALID
    end
    i = 1
  end

  while i < text.length
    if !digit_char(text[i])
      return SPMDL_INT_INVALID
    end
    i = i + 1
  end

  text.to_i
end

def bounded_int_value(text, min, max, label, line_no)
  value = signed_int_value(text)
  if value == SPMDL_INT_INVALID
    line_error(line_no, label + " must be an integer: " + text)
    return SPMDL_INT_INVALID
  end
  if value < min || value > max
    line_error(line_no, label + " must be " + min.to_s + ".." + max.to_s + ": " + text)
    return SPMDL_INT_INVALID
  end
  value
end

def command_exact(words, count, usage_text, line_no)
  if words.length != count
    line_error(line_no, "expected " + usage_text)
    return 0
  end
  1
end

def command_between(words, min_count, max_count, usage_text, line_no)
  if words.length < min_count || words.length > max_count
    line_error(line_no, "expected " + usage_text)
    return 0
  end
  1
end
