#include <stdio.h>
#include "static.h"
#include "static2.h"


void static_function() {
    printf("This is a function from static library\n");
}


int s_add(int a,int b)
{
    return s_add_2(a,b);
}