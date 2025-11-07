/*
 * mruby with JSON gem example
 *
 * This demonstrates using a compiled-in mrbgem (JSON).
 * The JSON functionality is compiled into our custom mruby build.
 */

#include <stdio.h>
#include <stdlib.h>
#include "mruby.h"
#include "mruby/irep.h"
#include "mruby/compile.h"

/* Include our compiled bytecode */
#include "json_example_bytecode.h"

int main(int argc, char *argv[])
{
  mrb_state *mrb;
  int exit_code = 0;

  /* Initialize mruby state */
  mrb = mrb_open_core(mrb_default_context(), NULL);

  if (!mrb) {
    fprintf(stderr, "Failed to initialize mruby\n");
    return EXIT_FAILURE;
  }

  /* Load and execute the compiled bytecode */
  mrb_load_irep(mrb, json_example_bytecode);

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
