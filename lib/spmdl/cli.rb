def usage
  puts "spmdl"
  puts "usage:"
  puts "  ruby exe/spmdl.rb make SCORE.txt OUT.mid"
  puts "  ruby exe/spmdl.rb scan FILE.mid"
  puts "  out/spmdl make SCORE.txt OUT.mid"
  puts "  out/spmdl scan FILE.mid"
  puts ""
  puts "score syntax:"
  puts "  title NAME"
  puts "  tempo BPM"
  puts "  tpq TICKS_PER_QUARTER"
  puts "  track NAME CHANNEL PROGRAM VELOCITY"
  puts "  default q|e|s|h|w|q.|..."
  puts "  C4:q D4:e E4:e F4:q C4+E4+G4:h r:q"
  puts "  euclid NOTE HITS STEPS DUR [ROTATE]"
end

def spmdl_main
  if ARGV.length < 1
    usage
    return 1
  end

  command = ARGV[0]
  if command == "help" || command == "--help" || command == "-h"
    usage
    return 0
  end

  if command == "make"
    if ARGV.length != 3
      error_puts("make requires SCORE.txt and OUT.mid")
      usage
      return 1
    end
    return make_midi(ARGV[1], ARGV[2])
  end

  if command == "scan"
    if ARGV.length != 2
      error_puts("scan requires FILE.mid")
      usage
      return 1
    end
    return scan_midi(ARGV[1])
  end

  error_puts("unknown command: " + command)
  usage
  1
end
