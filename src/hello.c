/**
 * \file hello.c 
 * \details
 * print a message along the architecture in which the binary has been compiled
 * The macro that contains the architecture is defined at the moment of the compilation
 * by GCC, not during the the execution of the code.
 */

#include <stdio.h>

int main(void){
    printf("Hello from a cross-compiled binary!");

#if defined(__x86_64__)
    printf("Architecture : x86_64 (laptop natif)\n");

#elif defined(__aarch64__)
    printf("Architecture : aarch64 (ARM 64-bit)\n");

#elif defined(__arm__)
    printf("Architecture : arm (ARM 32-bit)\n");

#else
    printf("Architecture : unknown\n");

#endif

    return 0;
}
