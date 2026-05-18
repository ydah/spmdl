def duration_ticks(name, tpq, line_no)
  ticks = -1
  if name == "w"
    ticks = tpq * 4
  elsif name == "h"
    ticks = tpq * 2
  elsif name == "q"
    ticks = tpq
  elsif name == "e"
    ticks = tpq / 2
  elsif name == "s"
    ticks = tpq / 4
  elsif name == "t"
    ticks = tpq / 3
  elsif name == "w."
    ticks = tpq * 6
  elsif name == "h."
    ticks = tpq * 3
  elsif name == "q."
    ticks = tpq + (tpq / 2)
  elsif name == "e."
    ticks = (tpq / 2) + (tpq / 4)
  elsif name == "s."
    ticks = (tpq / 4) + (tpq / 8)
  else
    ticks = bounded_int_value(name, 1, 2147483647, "duration", line_no)
  end

  if ticks == SPMDL_INT_INVALID
    return -1
  end
  if ticks < 1
    line_error(line_no, "duration must be at least 1 tick: " + name)
    return -1
  end
  ticks
end
