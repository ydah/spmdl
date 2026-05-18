RUBY ?= ruby
SPINEL ?= ../spinel/spinel

ENTRYPOINT := exe/spmdl.rb
BINARY := out/spmdl
SOURCES := $(ENTRYPOINT) lib/spmdl.rb lib/spmdl/*.rb

.PHONY: build check check-ruby ci examples clean spmdl

build: $(BINARY)

spmdl: $(BINARY)

$(BINARY): $(SOURCES)
	mkdir -p $(dir $(BINARY))
	$(SPINEL) $(ENTRYPOINT) -o $(BINARY)

check-ruby:
	SPMDL_SKIP_BIN=1 $(RUBY) test/run_checks.rb

check: build
	$(RUBY) test/run_checks.rb

ci: check-ruby

examples: build
	mkdir -p out/examples
	for f in examples/*.score; do $(BINARY) make "$$f" "out/examples/$$(basename "$$f" .score).mid"; done

clean:
	rm -rf out spmdl spmdl.c spmdl.dSYM
