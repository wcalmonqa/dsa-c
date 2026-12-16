/*
 * Toolchain smoke test: INFRASTRUCTURE, not study code (see README.md).
 * Proves that -std=c23 with the build-check flags, <stdckdint.h> and the
 * ASan/UBSan runtimes work. It contains no deliberate bug.
 */
#include <stdckdint.h>
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    size_t sum = 0;
    bool overflow = ckd_add(&sum, (size_t)40, (size_t)2); /* bool is a C23 keyword */
    unsigned char *block = malloc(16);                     /* exercises the ASan allocator */

    if (overflow || sum != 42 || block == NULL) {
        free(block);
        fputs("smoke: FAILED\n", stderr);
        return EXIT_FAILURE;
    }
    block[15] = 1;
    free(block);

    printf("smoke: ok (__STDC_VERSION__ = %ld)\n", (long)__STDC_VERSION__);
    return EXIT_SUCCESS;
}
