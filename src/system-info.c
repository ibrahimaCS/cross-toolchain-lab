/**
 * \file system-info.c 
 * \brief prints the informations on the system where the binary runs on
 * \details
 * A direct demontration of the utility of cross-compilation: the same binary
 *  ARM, executed on a x86_64 via qemu_user, or on a real Raspberry Pi, will
 * return different informations. 
 */

// Exposes the definitions of gethostname(), getpid(), and getppid(), which are otherwise hidden by the -std=c11 compiler flag.
#define _POSIX_C_SOURCE 200112L

#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/utsname.h>

#define HOSTNAME_MAX 256

int main(void){
    char hostname[HOSTNAME_MAX];
    struct utsname uts; // Structure describing the system and machine

    //The name of the machine 
    if(gethostname(hostname, sizeof(hostname)) != 0){
        perror("gethostname");
        return EXIT_FAILURE;
    }
    printf("Hostname : %s\n", hostname);

    if(uname(&uts) != 0){ // writes into &uts the informations about the system
        perror("uname");
        return EXIT_FAILURE;
    }
    printf("System : %s\n", uts.sysname); // name of the implementation of the operating system
    printf("Kernel Version : %s\n", uts.release); // Current release level of this implementation
    printf("Build Kernel : %s\n", uts.version); //Current version of this release
    printf("Machine(CPU) : %s\n", uts.machine); //name of the hardware type the system is running on

    // PID and PID of the parent
    printf("PID : %d\n", getpid());
    printf("PID of the parent : %d\n", getppid());

    // The compilation architecture?
#if defined(__x86_64__)
    printf("Compiled for : x86_64\n");
#elif defined(__aarch64__)
    printf("Compiled for : aarch64\n");
#elif defined(__arm__)
    printf("Compiled for : arm(32-bit)\n");
#else
    printf("Unknown compiler\n");
#endif

    return EXIT_SUCCESS;
}
