#include <stdio.h>
#include <stdint.h>

int8_t a,b,c;
int16_t numerator, denominator, result;
extern int main8(void);

void move(){
    int16_t temp1 = (int16_t)a + (int16_t)b * (int16_t)c - 1;
    int16_t temp2 = a / 3 + 1;
    printf("C: Numerator: %hd, Denominator: %hd, Result = %hd\n", temp1, temp2, temp1/temp2);
}

int main(){
    printf("Enter a,b,c:");
    scanf("%hhd %hhd %hhd", &a, &b, &c);
    main8();
    printf("Asm: Numerator: %hd, Denominator: %hd, Result = %hd\n", numerator, denominator, result);
    move();
    return 0;
}