#include <stdio.h>
#include "static.h"
#include "shared.h"

int main() {
    printf("Running main program\n");
    shared_function();
    int r = s_add(1, 2);
    printf("s_add result %d\n",r);
    return 0;
}

// int s_add(int a,int b){
//     return 0;
// }
