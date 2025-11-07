/*
 * Mini Curl - C Wrapper with ARGV Support
 *
 * This demonstrates passing command-line arguments from C to mruby.
 * The ARGV constant must be manually set up in the C code.
 */

#include <stdio.h>
#include <stdlib.h>
#include "mruby.h"
#include "mruby/irep.h"
#include "mruby/compile.h"
#include "mruby/array.h"
#include "mruby/variable.h"

/* Include our compiled bytecode */
#include "mini_curl_bytecode.h"

/*
 * Set up ARGV for Ruby code
 *
 * mruby doesn't automatically pass argv to Ruby code.
 * We need to create an Array and assign it to the ARGV constant.
 */
static void setup_argv(mrb_state *mrb, int argc, char *argv[])
{
  mrb_value rb_argv;
  int i;

  /* Create a new Ruby Array */
  rb_argv = mrb_ary_new_capa(mrb, argc);

  /* Add each argument to the array */
  for (i = 0; i < argc; i++) {
    mrb_ary_push(mrb, rb_argv, mrb_str_new_cstr(mrb, argv[i]));
  }

  /* Set ARGV as a global constant */
  mrb_define_global_const(mrb, "ARGV", rb_argv);
}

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

  /*
   * CRITICAL: Set up ARGV before loading Ruby code
   * Skip argv[0] (program name) and pass only arguments
   */
  if (argc > 1) {
    setup_argv(mrb, argc - 1, argv + 1);
  } else {
    /* No arguments - create empty ARGV */
    setup_argv(mrb, 0, NULL);
  }

  /* Load and execute the compiled bytecode */
  mrb_load_irep(mrb, mini_curl_bytecode);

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
