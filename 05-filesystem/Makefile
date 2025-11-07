# Makefile for mruby filesystem example

# Path to custom mruby build (with JSON gem)
MRUBY_ROOT ?= $(PWD)/../03-gems-json/mruby
MRUBY_BUILD ?= $(MRUBY_ROOT)/build/host

# Fallback to system mruby if custom build not found
ifeq ($(wildcard $(MRUBY_BUILD)),)
  MRUBY_BUILD = $(shell which mruby | xargs dirname | xargs dirname)
endif

# Compiler configuration
CFLAGS = $(shell $(MRUBY_BUILD)/bin/mruby-config --cflags) -I.
LDFLAGS = $(shell $(MRUBY_BUILD)/bin/mruby-config --ldflags)
LIBS = $(shell $(MRUBY_BUILD)/bin/mruby-config --libs)

CC = cc

TARGET = read_config
RUBY_SRC = read_config.rb
BYTECODE_HEADER = read_config_bytecode.h
C_SRC = main.c
CONFIG = config.json

all: $(TARGET)

# Compile Ruby to bytecode
$(BYTECODE_HEADER): $(RUBY_SRC)
	@echo "Compiling Ruby to bytecode..."
	$(MRUBY_BUILD)/bin/mrbc -B read_config_bytecode -o $(BYTECODE_HEADER) $(RUBY_SRC)

# Compile and link C program
$(TARGET): $(BYTECODE_HEADER) $(C_SRC)
	@echo "Compiling C wrapper..."
	$(CC) $(CFLAGS) $(C_SRC) $(LDFLAGS) $(LIBS) -o $(TARGET)
	@echo "Built $(TARGET)"

# Run with script interpreter
run-script: $(CONFIG)
	@echo "Running with mruby interpreter..."
	$(MRUBY_BUILD)/bin/mruby $(RUBY_SRC)

# Run the compiled binary
run: $(TARGET) $(CONFIG)
	@echo "Running compiled binary..."
	./$(TARGET)

# Test with missing config file
test-missing-config: $(TARGET)
	@echo "Testing with missing config file..."
	@mv $(CONFIG) $(CONFIG).bak || true
	@./$(TARGET) || true
	@mv $(CONFIG).bak $(CONFIG) || true

# Clean build artifacts
clean:
	rm -f $(TARGET) $(BYTECODE_HEADER)

# Show configuration
config:
	@echo "MRUBY_ROOT: $(MRUBY_ROOT)"
	@echo "MRUBY_BUILD: $(MRUBY_BUILD)"
	@echo "CFLAGS: $(CFLAGS)"
	@echo "LDFLAGS: $(LDFLAGS)"
	@echo "LIBS: $(LIBS)"
	@echo "CONFIG exists: $(shell test -f $(CONFIG) && echo 'yes' || echo 'no')"

.PHONY: all run-script run test-missing-config clean config
