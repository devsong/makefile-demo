#include <stdio.h>
#include "static.h"
#include "shared.h"

int main() {
    printf("Running main program\n");
//    static_function();
    shared_function();
    return 0;
}
