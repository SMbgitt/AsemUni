#include <stdio.h>
#include <stdint.h>

uint16_t a,b,c;
int64_t numerator, denominator;
int64_t result;
extern int main16(void);

void move(){
    int64_t temp1 = (int64_t)a + (int64_t)b * (int64_t)c - 1;
    int64_t temp2 = a / 3 + 1;
    printf("C: Numerator: %ld, Denominator: %ld, Result = %ld\n", temp1, temp2, temp1/temp2);
}

int main(){
    printf("Enter a,b,c:");
    scanf("%hd %hd %hd", &a, &b, &c);
    main16();
    printf("Asm: Numerator: %ld, Denominator: %ld, Result = %ld\n", numerator, denominator, result);
    move();
    return 0;
}