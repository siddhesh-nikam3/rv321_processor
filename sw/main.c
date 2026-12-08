#include "io.h"

int fib(int n) {
    if (n < 2) return n;
    return fib(n - 1) + fib(n - 2);
}

int main(void) {
    int sum = 0;
    for (int i = 1; i <= 10; i++)
        sum += i;

    OUT = sum;        // 55
    OUT = fib(10);    // 55

    return 0;         // exit code
}
