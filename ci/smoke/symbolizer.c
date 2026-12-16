/*
 * Toolchain smoke test: INFRASTRUCTURE, not study code (see README.md).
 * Asks the sanitizer runtime to print the current stack trace, in the same
 * format as every ASan or UBSan report. With llvm-symbolizer installed, the
 * frame for main reads "in main .../symbolizer.c:<line>"; without it, the
 * trace shows only addresses. `make smoke` checks the output. It contains no
 * deliberate bug.
 */
#include <sanitizer/common_interface_defs.h>
#include <stdio.h>

int main(void)
{
    __sanitizer_print_stack_trace();
    puts("symbolizer probe: stack trace printed");
    return 0;
}
