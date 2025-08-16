#include <stdio.h>

int main(void){
    int n = 0;
    char *s = "hello world\n";

    while (1) {
        printf("%d: %s", n, s);
        n++;
    }
}
