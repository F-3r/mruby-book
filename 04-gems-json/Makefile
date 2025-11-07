# Makefile for mruby with custom gems
#
# This assumes you have a custom-built mruby with our build_config.rb

# Path to custom mruby build
# This should point to your mruby installation with our gems compiled in
MRUBY_ROOT ?= $(PWD)/mruby
MRUBY_BUILD ?= $(MRUBY_ROOT)/build/host

# If mruby is in PATH, use that
ifeq ($(wildcard $(MRUBY_BUILD)),)
  MRUBY_BUILD = $(shell which mruby | xargs dirname | xargs dirname)
endif

# Use mruby-config for flags
CFLAGS = $(shell $(MRUBY_BUILD)/bin/mruby-config --cflags) -I.
LDFLAGS = $(shell $(MRUBY_BUILD)/bin/mruby-config --ldflags)
LIBS = $(shell $(MRUBY_BUILD)/bin/mruby-config --libs)

CC = cc

TARGET = json_example
RUBY_SRC = json_example.rb
BYTECODE_HEADER = json_example_bytecode.h
C_SRC = main.c

all: $(TARGET)

# Compile Ruby to bytecode
$(BYTECODE_HEADER): $(RUBY_SRC)
	@echo "Compiling Ruby to bytecode..."
	$(MRUBY_BUILD)/bin/mrbc -B json_example_bytecode -o $(BYTECODE_HEADER) $(RUBY_SRC)

# Compile and link C program
$(TARGET): $(BYTECODE_HEADER) $(C_SRC)
	@echo "Compiling C wrapper..."
	$(CC) $(CFLAGS) $(C_SRC) $(LDFLAGS) $(LIBS) -o $(TARGET)
	@echo "Built $(TARGET)"

# Build custom mruby with our config
# This clones mruby and builds it with our build_config.rb
build-mruby:
	@if [ ! -d "mruby" ]; then \
		echo "Cloning mruby..."; \
		git clone --depth=1 https://github.com/mruby/mruby.git; \
	fi
	@echo "Copying build configuration..."
	@cp build_config.rb mruby/build_config.rb
	@echo "Building mruby with custom gems..."
	@cd mruby && MRUBY_CONFIG=$(PWD)/build_config.rb rake
	@echo "Custom mruby built in ./mruby/build/host/"

# Run the program with script interpreter (requires custom mruby)
run-script:
	$(MRUBY_BUILD)/bin/mruby $(RUBY_SRC)

# Run the compiled binary
run: $(TARGET)
	./$(TARGET)

# Clean build artifacts
clean:
	rm -f $(TARGET) $(BYTECODE_HEADER)

# Clean everything including custom mruby build
distclean: clean
	rm -rf mruby

# Show configuration
config:
	@echo "MRUBY_ROOT: $(MRUBY_ROOT)"
	@echo "MRUBY_BUILD: $(MRUBY_BUILD)"
	@echo "CFLAGS: $(CFLAGS)"
	@echo "LDFLAGS: $(LDFLAGS)"
	@echo "LIBS: $(LIBS)"

.PHONY: all build-mruby run-script run clean distclean config
