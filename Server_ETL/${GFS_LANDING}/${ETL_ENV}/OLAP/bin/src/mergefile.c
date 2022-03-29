#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>

char* substring(char*, int, int);

int main(int argc, char *argv[])
{
    FILE *pFileList, *pInputFile, *pOutputFile, *pFileLog;
    char cFilePattern[256];
    char cInputName[256];
    char cFileName[256];
    char cOutputName[256];
    char cOutputPath[256];
    char cFileList[256];
    char cFileLog[256];
    char cReadBuf[4096];
    char cFileDate[20];
    char cExtension[10];
    char cLogBuff[256];
    int  nBufSize;
    int  nNameLength;
    int  nMaxRecord;
    int  nMaxFile;
    int  nFileCount;
    int  nWriteRecord;
    int  nReadRecord;
    char *pointer;
    int  nPosition;
    int  nLength;
    
    if(argc != 10)
    {
        fprintf(stderr,"%s: Input parameter is required.\n", argv[0]);
        fprintf(stderr,"  1.file pattern\n");
        fprintf(stderr,"  2.file date   \n");
        fprintf(stderr,"  3.file list   \n");
        fprintf(stderr,"  4.max record  \n");
        fprintf(stderr,"  5.max output file\n");
        fprintf(stderr,"  6.output path \n");
        fprintf(stderr,"  7.file log    \n");
        fprintf(stderr,"  8.file extention\n");
        fprintf(stderr,"  9.Length source path\n");
        return 1;
    }

    sprintf(cFilePattern, "%s", argv[1]);
    sprintf(cFileDate   , "%s", argv[2]);
    sprintf(cFileList   , "%s", argv[3]);
    sprintf(cOutputPath , "%s", argv[6]);
    sprintf(cFileLog    , "%s", argv[7]);

    if(!(pFileList = fopen(cFileList,"r")))
    {
        fprintf(stderr,"%s: cannot open %s\n", argv[0], cFileList);
        return 2;
    }

    if(!(pFileLog = fopen(cFileLog,"w")))
    {
        fprintf(stderr,"%s: cannot write %s\n", argv[0], cFileLog);
        fclose(pFileList);
        return 3;
    }

    nMaxRecord   = atoi(argv[4]);
    nMaxFile     = atoi(argv[5]);
    nPosition    = atoi(argv[9]);
    nBufSize     = sizeof(cReadBuf);
    nNameLength  = sizeof(cInputName);
    nFileCount   = 1;
    nWriteRecord = 0;
    nReadRecord  = 0;

    if(strcmp(argv[8],".Z") == 0 || strcmp(argv[8],".gz") == 0 ||strcmp(argv[8],".zip") == 0)
     {
      sprintf(cExtension, "%s", argv[8]);
     } else {
      sprintf(cExtension, "%s", "");
     }

    if (nMaxFile == 1)
    {
      sprintf(cOutputName,"%s/%s_%s.dat", cOutputPath, cFilePattern, cFileDate);
    } else {
      sprintf(cOutputName,"%s/%s_%02d_%s.dat", cOutputPath, cFilePattern, nFileCount, cFileDate);
    }

    if(!(pOutputFile = fopen(cOutputName,"w")))
    {
        fprintf(stderr,"%s: cannot write %s\n", argv[0], cOutputName);
        return 4;
    }

    while(fgets(cInputName, nNameLength, pFileList))
    {
        cInputName[strlen(cInputName)-1]='\0';
        if(!(pInputFile = fopen(cInputName,"r")))
        {
            fprintf(stderr,"%s: cannot open %s\n", argv[0], cInputName);
            return 5;
        }
        
        nReadRecord=0;

        while(fgets(cReadBuf, nBufSize, pInputFile))
        {
            if ((nWriteRecord >= nMaxRecord) && (nFileCount < nMaxFile))
            {
                fclose(pOutputFile);
                if (nReadRecord > 0)
                {
                    fprintf(pFileLog,"%s|%s|%d\n",cInputName,cOutputName,nReadRecord);
                }

                nFileCount++;
                sprintf(cOutputName,"%s/%s_%02d_%s.dat", cOutputPath, cFilePattern, nFileCount, cFileDate);

                if(!(pOutputFile = fopen(cOutputName,"w")))
                {
                    fprintf(stderr,"%s: cannot write %s\n", argv[0], cOutputName);
                    return 6;
                }

                nWriteRecord=0;
                nReadRecord=0;
            }

            // Get FineName
            nLength = strlen(cInputName) - nPosition;
            pointer = substring(cInputName, nPosition, nLength);
            strcpy(cFileName, pointer);

            //fprintf(pOutputFile, "%s%s|%s", cInputName, cExtension, cReadBuf);
            fprintf(pOutputFile, "%s%s|%s", cFileName, cExtension, cReadBuf);

            free(pointer); //clear memory

            nWriteRecord++;
            nReadRecord++;
        }

        fclose(pInputFile);
        if (nReadRecord > 0)
        {
            fprintf(pFileLog,"%s|%s|%d\n",cInputName,cOutputName,nReadRecord);
        }
    }

    fclose(pFileList);
    fclose(pOutputFile);

    return 0;
}

/*C substring function: It returns a pointer to the substring */
char *substring(char *string, int position, int length)
{
   char *pointer;
   int c;
 
   pointer = malloc(length+1);
   
   if (pointer == NULL)
   {
      //printf("Unable to allocate memory.\n");
      exit(1);
   }
 
   for (c = 0 ; c < length ; c++)
   {
      *(pointer+c) = *(string+position);      
      string++;  
   }
 
   *(pointer+c) = '\0';

   return pointer;
}
