#include <stdio.h>
#include <stdlib.h>
#include <stdbool.h>
#include <string.h>

int getNumberOfDigits(int n);
bool isArmstrongNumber(int candidate);

int main()
{
	int i = 0;
	int cnt = 1;
    while (cnt <= 28) {
    	if (isArmstrongNumber(i) == true) {
			//printf("Enter a number to verify if it is an Armstrong number: ");
    		//scanf("%d", &userNumber);
    		printf("%d, %d\n", cnt, i);
			cnt++;
		}
		i++;
	}
	return 0;
}


bool isArmstrongNumber(int candidate)
{
    //char Digits[1000] = candidate;
	int numberOfDigits = sizeof candidate;
    int sum = 0;
    for(int i = candidate; i != 0; i /= 10)
    {
	    int num = i % 10;
	    int n = 1;
	    for(int j = 0; j < numberOfDigits; j++)
		{
			n *= num;
		}
	    sum += n;
    }
    return sum == candidate;
}

int getNumberOfDigits(int n)
{
    int sum = 0;
    while(n != 0)
    {
        n /= 10;
        ++sum;
    }
    return sum;
}
