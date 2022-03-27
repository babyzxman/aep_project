#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>

#define BUFFSIZE 5000

int main(int argc, char *argv[])
{
    char ReadLine[BUFFSIZE];
    char WriteLine[BUFFSIZE];

    int nField, nCount, nTotal;
    int nIndex, nWIndex, nRead;
    
    if(argc <= 1)
    {
        fprintf(stderr, "Usage: <number_of_field>\n");
        return 1;
    }

    nField=atoi(argv[1]) - 1;
    nTotal = 0;
    
    while(gets(ReadLine))
    {
        nRead = strlen(ReadLine);
        nWIndex = 0;
        nCount = 0;

        for(nIndex=0; nIndex < nRead ;nIndex++)
        {
            if(ReadLine[nIndex] == '|')
            {
                nCount++;
            }

            if(ReadLine[nIndex] > 31 || ReadLine[nIndex] < 0)
            {
                WriteLine[nWIndex]=ReadLine[nIndex];
                nWIndex++;
            }
        }

        WriteLine[nWIndex]='\0';

        if(nTotal > 0 && nTotal < nField && nCount == nField)
        {
            printf("\n");
            nTotal = nCount;
        }
        else
        {
            nTotal += nCount;
        }

        if(nTotal >= nField)
        {
            printf("%s\n", WriteLine);
            nTotal = 0;
        }
        else
        {
            printf("%s ", WriteLine);
        }
    }

    if(nTotal > 0 && nTotal < nField)
    {
        printf("\n");
    }

    return 0;
}

