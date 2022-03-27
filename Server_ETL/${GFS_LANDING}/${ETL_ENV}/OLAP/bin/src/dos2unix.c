#include <stdio.h>
#include <string.h>
#include <strings.h>

int main(int argc, char *argv[])
{
    FILE *pInputFile, *pOutputFile;
    char csRead[1024], csWrite[1024];
    int  nRead, nWrite, nTotalRead;
    int  nReadSize, nBlockSize;

    if(argc != 3)
    {
        fprintf(stderr,"%s: Input parameter is required.\n", argv[0]);
        fprintf(stderr,"  1.Input file name \n");
        fprintf(stderr,"  2.Output file name \n");
        return 1;
    }

    if(!(pInputFile = fopen(argv[1],"r")))
    {
        fprintf(stderr,"Input file not found: %s\n", argv[1]);
        return 2;
    }

    if(!(pOutputFile = fopen(argv[2],"w")))
    {
        fprintf(stderr,"Error in writing output file: %s\n", argv[2]);
        fclose(pInputFile);
        return 3;
    }

    nReadSize = sizeof(csRead)-1;
    nBlockSize = sizeof(char);

    while(nTotalRead = fread(csRead, nBlockSize, nReadSize, pInputFile))
    {
        nWrite=0;
        for(nRead=0; nRead<nTotalRead; nRead++)
        {
            if(csRead[nRead] != '\r')
            {
                csWrite[nWrite] = csRead[nRead];
                nWrite++;
            }
        }

        csWrite[nWrite]='\0';
        fwrite(csWrite, nBlockSize, nWrite, pOutputFile);
    }

    fclose(pInputFile);
    fclose(pOutputFile);

    return 0;
}
