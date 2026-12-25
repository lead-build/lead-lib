#include <stdio.h>

/* Defined by the linker script */
extern char link_value[];

int main(void)
{
    printf("%lu\n", (unsigned long)link_value);
    return 0;
}
