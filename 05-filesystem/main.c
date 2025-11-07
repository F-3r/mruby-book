/*
 * mruby Filesystem Example - C Wrapper
 *
 * This demonstrates embedding mruby code that reads files from the filesystem.
 * The program expects config.json to exist in the same directory.
 */

#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include "mruby.h"
#include "mruby/irep.h"
#include "mruby/compile.h"

/* Include our compiled bytecode */
#include "read_config_bytecode.h"

int main(int argc, char *argv[])
{
  mrb_state *mrb;
  int exit_code = 0;

  /*
   * Check if config file exists before starting mruby
   * This provides a better error message than letting Ruby fail
   */
  if (access("config.json", R_OK) != 0) {
    fprintf(stderr, "Error: config.json not found or not readable\n");
    fprintf(stderr, "Please ensure config.json exists in the current directory\n");
    return EXIT_FAILURE;
  }

  /* Initialize mruby state */
  mrb = mrb_open_core(mrb_default_context(), NULL);

  if (!mrb) {
    fprintf(stderr, "Failed to initialize mruby\n");
    return EXIT_FAILURE;
  }

  /* Load and execute the compiled bytecode */
  mrb_load_irep(mrb, read_config_bytecode);

  /* Check for exceptions */
  if (mrb->exc) {
    fputs("Error executing Ruby code:\n", stderr);
    mrb_print_error(mrb);
    exit_code = EXIT_FAILURE;
  }

  /* Clean up */
  mrb_close(mrb);

  return exit_code;
}
