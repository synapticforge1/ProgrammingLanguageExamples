// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data (fixed strings instead of input, markers and trimming as arguments). See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

void remove_comments(char *str, const char *sep)
{
   int i, j;

   for(i=0;str[i]!=00;i++)
   {
      if(strchr(sep,str[i]))
      {
         str[i]=00;
         break;
      }
   }
   /* trim whitespace at both ends */
   for(i=(int)strlen(str);i>0&&str[i-1]<=' ';i--)
      str[i-1]=00;
   for(j=0;str[j]!=00&&str[j]<=' ';j++)
      ;
   memmove(str,str+j,strlen(str+j)+1);
}

int main()
{
   char str[100];

   strcpy(str,"apples ; pears # and bananas");
   remove_comments(str,";#");
   printf("%s\n",str);

   strcpy(str,"apples ; pears # and bananas");
   remove_comments(str,"!");
   printf("%s\n",str);

   return 0;
}
