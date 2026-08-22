#include <stdio.h>
#include <stdint.h>

int16_t  a,b;
uint16_t  a1,b1;
int32_t result;
extern int mainsign(void);
extern int mainu(void);
void movesign(){
    if(a>b){
        //(b+a)/(a-1)
        result = ((int32_t)a + (int32_t)b)/((int32_t)a - 1);
        printf("C)a > b: %d\n",result);
        mainsign();
        printf("Asm)a > b: %d\n",result);
    }else if (a==b)
    {
        //23
        result = 23;
        printf("C)a = b: %d\n", result);
        mainu();
        printf("Asm)a = b: %d\n", result);
    }else{
        //(b * b)/8
        result = (int32_t)b * ((int32_t)b/8);
        printf("C)a < b: %d\n",result);
        mainsign();
        printf("Asm)a < b: %d\n",result);
    }
}
void moveu(){
    if(a1>b1){
        //(b+a)/(a-1)
        result = ((int32_t)a1 + (int32_t)b1)/((int32_t)a1 - 1);
        printf("C)a > b: %d\n",result);
        mainu();
        printf("Asm)a > b: %d\n",result);
    }else if (a1==b1)
    {
        //23
        result = 23;
        printf("C)a = b: %d\n", result);
        mainu();
        printf("Asm)a = b: %d\n", result);
    }else{
        //(b * b)/8
        result = (int32_t)b1 * ((int32_t)b1/8);
        printf("C)a < b: %d\n",result);
        mainu();
        printf("Asm)a < b: %d\n",result);
    }
}

int main(){
    printf("Enter a,b(uint_16):");
    scanf("%hd %hd", &a1, &b1);
    moveu();

    printf("Enter a,b(int_16):");
    scanf("%hd %hd", &a, &b);
    movesign();
    return 0;
}