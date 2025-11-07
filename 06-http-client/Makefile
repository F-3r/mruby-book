# Makefile for Mini Curl HTTP client

# Path to custom mruby build (with HTTP gem)
MRUBY_ROOT ?= $(PWD)/mruby
MRUBY_BUILD ?= $(MRUBY_ROOT)/build/host

# Fallback to system mruby
ifeq ($(wildcard $(MRUBY_BUILD)),)
  MRUBY_BUILD = $(shell which mruby | xargs dirname | xargs dirname)
endif

# Compiler configuration
CFLAGS = $(shell $(MRUBY_BUILD)/bin/mruby-config --cflags) -I.
LDFLAGS = $(shell $(MRUBY_BUILD)/bin/mruby-config --ldflags)
LIBS = $(shell $(MRUBY_BUILD)/bin/mruby-config --libs)

CC = cc

TARGET = mini_curl
RUBY_SRC = mini_curl.rb
BYTECODE_HEADER = mini_curl_bytecode.h
C_SRC = main.c

all: $(TARGET)

# Compile Ruby to bytecode
$(BYTECODE_HEADER): $(RUBY_SRC)
	@echo "Compiling Ruby to bytecode..."
	$(MRUBY_BUILD)/bin/mrbc -B mini_curl_bytecode -o $(BYTECODE_HEADER) $(RUBY_SRC)

# Compile and link C program
$(TARGET): $(BYTECODE_HEADER) $(C_SRC)
	@echo "Compiling C wrapper..."
	$(CC) $(CFLAGS) $(C_SRC) $(LDFLAGS) $(LIBS) -o $(TARGET)
	@echo "Built $(TARGET)"

# Build custom mruby with HTTP support
build-mruby:
	@if [ ! -d "mruby" ]; then \
		echo "Cloning mruby..."; \
		git clone --depth=1 https://github.com/mruby/mruby.git; \
	fi
	@echo "Copying build configuration..."
	@cp build_config.rb mruby/build_config.rb
	@echo "Building mruby with HTTP gem..."
	@echo "This may take a few minutes..."
	@cd mruby && MRUBY_CONFIG=$(PWD)/build_config.rb rake
	@echo "Custom mruby built successfully!"

# Run with script interpreter
run-script:
	$(MRUBY_BUILD)/bin/mruby $(RUBY_SRC) https://httpbin.org/json

# Run the compiled binary
run: $(TARGET)
	./$(TARGET) https://httpbin.org/json

# Test with output file
test-file: $(TARGET)
	./$(TARGET) https://api.github.com output.json
	@echo ""
	@echo "Output file contents:"
	@cat output.json

# Test error handling
test-error: $(TARGET)
	@echo "Testing with invalid URL..."
	./$(TARGET) https://this-domain-does-not-exist-12345.com || true

# Test without arguments (should show usage)
test-usage: $(TARGET)
	./$(TARGET) || true

# Clean build artifacts
clean:
	rm -f $(TARGET) $(BYTECODE_HEADER) output.json

# Clean everything including mruby build
distclean: clean
	rm -rf mruby

# Show configuration
config:
	@echo "MRUBY_ROOT: $(MRUBY_ROOT)"
	@echo "MRUBY_BUILD: $(MRUBY_BUILD)"
	@echo "CFLAGS: $(CFLAGS)"
	@echo "LDFLAGS: $(LDFLAGS)"
	@echo "LIBS: $(LIBS)"

.PHONY: all build-mruby run-script run test-file test-error test-usage clean distclean config
