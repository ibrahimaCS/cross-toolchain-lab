/**
 * \file compute.c
 * \details
 * Computes the sum : 1² + 2² + 3² + ... + N² and measures the elapsed time
 * in nanoseconds 
 * The result is guaranted correct with the following formula:
 *  sum = N(N+1)(2N+1)/6
 */

// Exposes the definitions of clock_gettime() and CLOCK_MONOTONIC, which are otherwise hidden by the -std=c11 compiler flag.
#define _POSIX_C_SOURCE 199309L

#include <stdio.h>
#include <stdint.h>
#include <time.h>

#define N 100000000UL // 100 million (Unsigned Long)

int main(void){
    struct timespec start, end;
    uint64_t sum = 0;
    printf("Computing the sum de 1^2 + 2^2 + ... + %lu^2\n", (unsigned long)N);

    //Starting the stopwatch
    clock_gettime(CLOCK_MONOTONIC, &start);

    for(uint64_t i = 1; i <= N; i++){
        sum += i*i;
    }

    //Stoping the stopwatch
    clock_gettime(CLOCK_MONOTONIC, &end);

    // Computes the duration in seconds
    double seconds = (end.tv_sec - start.tv_sec) + (end.tv_nsec - start.tv_nsec) / 1e9;

    printf("Result : %lu\n", (unsigned long)sum);
    printf("Elapsed time : %.3f seconds\n", seconds);

    return 0;
}

