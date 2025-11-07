/*
 * Error Handling Demonstration - C Wrapper
 *
 * This shows the CRITICAL importance of checking mrb->exc
 * Compare behavior with and without error checking.
 */

#include <stdio.h>
#include <stdlib.h>
#include "mruby.h"
#include "mruby/irep.h"
#include "mruby/compile.h"

/* Include bytecode */
#include "broken_bytecode.h"

/*
 * Run WITHOUT error checking (BAD!)
 * This will fail silently - the worst kind of bug
 */
int run_without_error_checking(void)
{
  mrb_state *mrb;

  printf("Running WITHOUT error checking:\n");
  printf("----------------------------------------\n");

  mrb = mrb_open_core(mrb_default_context(), NULL);
  if (!mrb) {
    fprintf(stderr, "Failed to initialize mruby\n");
    return EXIT_FAILURE;
  }

  /* Execute bytecode */
  mrb_load_irep(mrb, broken_bytecode);

  /* NO ERROR CHECKING HERE - BUG! */

  mrb_close(mrb);

  printf("Program exited with code 0\n");
  printf("(Even though there was an error!)\n\n");

  return EXIT_SUCCESS;
}

/*
 * Run WITH error checking (GOOD!)
 * This properly catches and reports errors
 */
int run_with_error_checking(void)
{
  mrb_state *mrb;
  int exit_code = EXIT_SUCCESS;

  printf("Running WITH error checking:\n");
  printf("----------------------------------------\n");

  mrb = mrb_open_core(mrb_default_context(), NULL);
  if (!mrb) {
    fprintf(stderr, "Failed to initialize mruby\n");
    return EXIT_FAILURE;
  }

  /* Execute bytecode */
  mrb_load_irep(mrb, broken_bytecode);

  /* CRITICAL: Check for exceptions */
  if (mrb->exc) {
    fprintf(stderr, "\n!!! Ruby Exception Occurred !!!\n");
    fprintf(stderr, "----------------------------------------\n");
    mrb_print_error(mrb);
    fprintf(stderr, "----------------------------------------\n");
    exit_code = EXIT_FAILURE;
  }

  mrb_close(mrb);

  if (exit_code == EXIT_SUCCESS) {
    printf("\nProgram completed successfully\n");
  } else {
    printf("\nProgram failed with error\n");
  }

  return exit_code;
}

int main(int argc, char *argv[])
{
  printf("========================================\n");
  printf("mruby Error Handling Demonstration\n");
  printf("========================================\n\n");

  printf("This demonstrates why checking mrb->exc is CRITICAL!\n");
  printf("Without it, errors fail silently.\n\n");

  /* First run without checking - WRONG */
  run_without_error_checking();

  printf("========================================\n\n");

  /* Then run with checking - CORRECT */
  run_with_error_checking();

  printf("\n========================================\n");
  printf("KEY LESSON:\n");
  printf("  ALWAYS check mrb->exc after execution!\n");
  printf("  Use mrb_print_error() to show details!\n");
  printf("========================================\n");

  return EXIT_SUCCESS;
}
