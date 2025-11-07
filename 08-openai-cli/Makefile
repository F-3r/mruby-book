# Production Makefile for OpenAI CLI

# Configuration
MRUBY_ROOT ?= $(PWD)/mruby
MRUBY_BUILD ?= $(MRUBY_ROOT)/build/host

ifeq ($(wildcard $(MRUBY_BUILD)),)
  MRUBY_BUILD = $(shell which mruby | xargs dirname | xargs dirname)
endif

CFLAGS = $(shell $(MRUBY_BUILD)/bin/mruby-config --cflags) -I.
LDFLAGS = $(shell $(MRUBY_BUILD)/bin/mruby-config --ldflags)
LIBS = $(shell $(MRUBY_BUILD)/bin/mruby-config --libs)

CC = cc

# Targets
TARGET = openai-cli
RUBY_SOURCES = openai_client.rb cli.rb
BYTECODE_HEADERS = openai_client_bytecode.h cli_bytecode.h
C_SRC = main.c

# Default: build the CLI
all: $(TARGET)

# Compile OpenAI client to bytecode
openai_client_bytecode.h: openai_client.rb
	@echo "Compiling OpenAI client..."
	$(MRUBY_BUILD)/bin/mrbc -B openai_client_bytecode -o $@ $<

# Compile CLI to bytecode
cli_bytecode.h: cli.rb
	@echo "Compiling CLI..."
	$(MRUBY_BUILD)/bin/mrbc -B cli_bytecode -o $@ $<

# Build the final binary
$(TARGET): $(BYTECODE_HEADERS) $(C_SRC)
	@echo "Building OpenAI CLI..."
	$(CC) $(CFLAGS) $(C_SRC) $(LDFLAGS) $(LIBS) -o $(TARGET)
	@echo "Built successfully: $(TARGET)"
	@echo ""
	@echo "Next steps:"
	@echo "  1. Edit config.json with your API key"
	@echo "  2. Run: ./$(TARGET) 'Your prompt here'"

# Build custom mruby
build-mruby:
	@if [ ! -d "mruby" ]; then \
		echo "Cloning mruby..."; \
		git clone --depth=1 https://github.com/mruby/mruby.git; \
	fi
	@echo "Building mruby with full configuration..."
	@cp build_config.rb mruby/build_config.rb
	@cd mruby && MRUBY_CONFIG=$(PWD)/build_config.rb rake
	@echo "mruby built successfully!"

# Initialize config file
init-config:
	@if [ ! -f config.json ]; then \
		echo "Creating config.json template..."; \
		cp config.json config.json.bak 2>/dev/null || true; \
		echo "Edit config.json and add your OpenAI API key"; \
	else \
		echo "config.json already exists"; \
	fi

# Test with example prompts
test: $(TARGET)
	@echo "Testing OpenAI CLI..."
	@echo ""
	@echo "Test 1: Show help"
	./$(TARGET) --help
	@echo ""
	@echo "Test 2: Simple prompt (requires API key)"
	@echo "Run manually: ./$(TARGET) 'Explain mruby in one sentence'"

# Production build (optimized, stripped)
production: $(TARGET)
	@echo "Creating production build..."
	strip $(TARGET)
	@ls -lh $(TARGET)
	@echo "Production binary ready!"

# Install to local bin
install: $(TARGET)
	@echo "Installing to /usr/local/bin..."
	@sudo cp $(TARGET) /usr/local/bin/
	@echo "Installed! Run with: $(TARGET)"

# Clean build artifacts
clean:
	rm -f $(TARGET) $(BYTECODE_HEADERS)

# Clean everything
distclean: clean
	rm -rf mruby

# Show build configuration
config:
	@echo "Build Configuration:"
	@echo "  MRUBY_ROOT: $(MRUBY_ROOT)"
	@echo "  MRUBY_BUILD: $(MRUBY_BUILD)"
	@echo "  TARGET: $(TARGET)"
	@echo ""
	@echo "Compiler Flags:"
	@echo "  CFLAGS: $(CFLAGS)"
	@echo "  LDFLAGS: $(LDFLAGS)"
	@echo "  LIBS: $(LIBS)"
	@echo ""
	@echo "Files:"
	@echo "  Ruby sources: $(RUBY_SOURCES)"
	@echo "  C sources: $(C_SRC)"
	@echo "  Bytecode: $(BYTECODE_HEADERS)"

.PHONY: all build-mruby init-config test production install clean distclean config
