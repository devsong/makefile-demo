#include <stdio.h>
#include "shared.h"
#include "static.h"

void shared_function() {
    printf("the result is %d \n", s_add(1, 2));
    printf("This is a function from shared library\n");
}

int s_add(int a, int b)
{
    return a - b;
}
