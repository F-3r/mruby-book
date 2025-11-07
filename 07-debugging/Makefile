# Makefile for debugging examples

MRUBY_ROOT ?= $(PWD)/../03-gems-json/mruby
MRUBY_BUILD ?= $(MRUBY_ROOT)/build/host

ifeq ($(wildcard $(MRUBY_BUILD)),)
  MRUBY_BUILD = $(shell which mruby | xargs dirname | xargs dirname)
endif

CFLAGS = $(shell $(MRUBY_BUILD)/bin/mruby-config --cflags) -I.
LDFLAGS = $(shell $(MRUBY_BUILD)/bin/mruby-config --ldflags)
LIBS = $(shell $(MRUBY_BUILD)/bin/mruby-config --libs)

CC = cc

# Targets
BROKEN_TARGET = test_broken
FIXED_TARGET = test_fixed
DEBUG_TARGET = debug_example

all: $(BROKEN_TARGET)

# Compile broken example (demonstrates silent failures)
broken_bytecode.h: broken.rb
	@echo "Compiling broken.rb to bytecode..."
	$(MRUBY_BUILD)/bin/mrbc -B broken_bytecode -o broken_bytecode.h broken.rb

$(BROKEN_TARGET): broken_bytecode.h main.c
	@echo "Building error handling demonstration..."
	$(CC) $(CFLAGS) main.c $(LDFLAGS) $(LIBS) -o $(BROKEN_TARGET)

# Compile fixed example with debug symbols
fixed_bytecode.h: fixed.rb
	@echo "Compiling fixed.rb to bytecode with debug symbols..."
	$(MRUBY_BUILD)/bin/mrbc -g -B fixed_bytecode -o fixed_bytecode.h fixed.rb

# Compile debug example with debug symbols
debug_example_bytecode.h: debug_example.rb
	@echo "Compiling debug_example.rb with debug symbols..."
	$(MRUBY_BUILD)/bin/mrbc -g -B debug_example_bytecode -o debug_example_bytecode.h debug_example.rb

# Run the error handling demo
run: $(BROKEN_TARGET)
	@echo "Running error handling demonstration..."
	@echo ""
	./$(BROKEN_TARGET)

# Run fixed version with script
run-fixed:
	@echo "Running fixed examples..."
	$(MRUBY_BUILD)/bin/mruby fixed.rb

# Run broken version with script to see errors
run-broken-script:
	@echo "Running broken example (will show error)..."
	@echo "Edit broken.rb to uncomment one test function first!"
	@$(MRUBY_BUILD)/bin/mruby broken.rb || true

# Debug with mrdb (interactive debugger)
debug: debug_example_bytecode.h
	@echo "Starting mrdb debugger..."
	@echo "Try these commands:"
	@echo "  break 10        - Set breakpoint at line 10"
	@echo "  run            - Run the program"
	@echo "  step           - Step through code"
	@echo "  print n        - Print variable 'n'"
	@echo "  continue       - Continue execution"
	@echo "  quit           - Exit debugger"
	@echo ""
	$(MRUBY_BUILD)/bin/mrdb -b debug_example_bytecode.h

# Debug Ruby source (not bytecode)
debug-source:
	@echo "Debugging Ruby source..."
	$(MRUBY_BUILD)/bin/mrdb debug_example.rb

# Show bytecode size comparison
bytecode-size: broken_bytecode.h fixed_bytecode.h debug_example_bytecode.h
	@echo "Bytecode file sizes:"
	@ls -lh broken_bytecode.h fixed_bytecode.h debug_example_bytecode.h | awk '{print $$9 ": " $$5}'
	@echo ""
	@echo "Note: -g flag increases size by ~15-20% but adds debug info"

clean:
	rm -f $(BROKEN_TARGET) $(FIXED_TARGET) $(DEBUG_TARGET)
	rm -f *_bytecode.h

config:
	@echo "MRUBY_ROOT: $(MRUBY_ROOT)"
	@echo "MRUBY_BUILD: $(MRUBY_BUILD)"

.PHONY: all run run-fixed run-broken-script debug debug-source bytecode-size clean config
