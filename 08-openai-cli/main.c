/*
 * OpenAI CLI - Production C Wrapper
 *
 * This is our complete, production-ready wrapper that demonstrates
 * all the best practices we've learned:
 * - Proper ARGV initialization
 * - Error handling with mrb->exc
 * - Clean resource management
 */

#include <stdio.h>
#include <stdlib.h>
#include "mruby.h"
#include "mruby/irep.h"
#include "mruby/compile.h"
#include "mruby/array.h"
#include "mruby/variable.h"

/* Include compiled bytecode modules */
#include "openai_client_bytecode.h"
#include "cli_bytecode.h"

/*
 * Set up ARGV for Ruby code
 */
static void setup_argv(mrb_state *mrb, int argc, char *argv[])
{
  mrb_value rb_argv;
  int i;

  /* Create Ruby Array for arguments */
  rb_argv = mrb_ary_new_capa(mrb, argc);

  /* Add each argument */
  for (i = 0; i < argc; i++) {
    mrb_ary_push(mrb, rb_argv, mrb_str_new_cstr(mrb, argv[i]));
  }

  /* Define ARGV constant */
  mrb_define_global_const(mrb, "ARGV", rb_argv);
}

int main(int argc, char *argv[])
{
  mrb_state *mrb;
  int exit_code = EXIT_SUCCESS;

  /* Initialize mruby */
  mrb = mrb_open_core(mrb_default_context(), NULL);

  if (!mrb) {
    fprintf(stderr, "Failed to initialize mruby\n");
    return EXIT_FAILURE;
  }

  /* Set up ARGV (skip program name) */
  if (argc > 1) {
    setup_argv(mrb, argc - 1, argv + 1);
  } else {
    setup_argv(mrb, 0, NULL);
  }

  /*
   * Load modules in order:
   * 1. OpenAI client (library)
   * 2. CLI (main program)
   */
  mrb_load_irep(mrb, openai_client_bytecode);

  /* Check for errors after loading client */
  if (mrb->exc) {
    fputs("Error loading OpenAI client:\n", stderr);
    mrb_print_error(mrb);
    exit_code = EXIT_FAILURE;
    goto cleanup;
  }

  /* Load and run CLI */
  mrb_load_irep(mrb, cli_bytecode);

  /* Check for errors after running CLI */
  if (mrb->exc) {
    fputs("Error executing CLI:\n", stderr);
    mrb_print_error(mrb);
    exit_code = EXIT_FAILURE;
  }

cleanup:
  /* Clean up resources */
  mrb_close(mrb);

  return exit_code;
}
