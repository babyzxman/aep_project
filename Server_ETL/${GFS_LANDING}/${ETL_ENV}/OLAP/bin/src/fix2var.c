/*****************************************************************************************
 * *  Program Name           : fix2var                                                      *
 * *  Source code            : fix2var.c                                                    *
 * *  Purpose                : Convert fix length record to '|' delimiter record.           *
 * *  Parameter              : 1. Mapping file                                              *
 * *                           2. Input file                                                *
 * *                           3. Output file                                               *
 * *                           4. Reject file                                               *
 * ******************************************************************************************
 * ******************************************************************************************
 * * Change History :
 * * Change Date  Changed By             Change Description
 * * -----------  ---------------------  ----------------------------------------------------
 * *
 * *****************************************************************************************/
#include <strings.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>

#define MAX_FILENAME_LENGTH    256
#define MAX_BUFFER_LENGTH      10000
#define MAX_MAPPING_COLUMN     1000

void trim(char* pText, int nLength)
{
    int  nLastIndex;
    int  nTextIndex;

    char *pTextIndex;
    char csTextTemp[MAX_BUFFER_LENGTH];

    nLastIndex  = nLength - 1;
    csTextTemp[0] = '\0';

    for(nTextIndex = nLastIndex; nTextIndex >= 0; nTextIndex--)
    {
        /*if(pText[nTextIndex] != ' '
 *             && pText[nTextIndex] != '\r'
 *                         && pText[nTextIndex] != '\n'
 *                                     && pText[nTextIndex] != '\t')*/
        if(pText[nTextIndex] > 32)
        {
            nLastIndex=nTextIndex;
            pText[nTextIndex+1] = '\0';
            break;
        }
    }

    for(nTextIndex = 0; nTextIndex <= nLastIndex; nTextIndex++)
    {
        if(pText[nTextIndex] > 32)
        {
            strcpy(csTextTemp, pText+nTextIndex);
            break;
        }
    }

    if(nTextIndex > 0)
    {
        strcpy(pText, csTextTemp);
    }
}

int main (int argc, char* argv[] )
{
    char csInpFile[MAX_FILENAME_LENGTH];
    char csOutFile[MAX_FILENAME_LENGTH];
    char csMapFile[MAX_FILENAME_LENGTH];
    char csRejFile[MAX_FILENAME_LENGTH];
    char csReadBuff[MAX_BUFFER_LENGTH];
    char* pBuffer;

    int  nMapCols[MAX_MAPPING_COLUMN];
    int  nColCount;
    int  nRecCount;
    int  nRejCount;
    int  nColLength;
    int  nRecLength;

    FILE *pMapFile, *pInpFile, *pOutFile, *pRejFile;

    if( argc < 4 )
    {
        fprintf(stderr, "Invalid arguments:\n");
        fprintf(stderr, "Usage: %s [mapping file] [input file] [output file] [reject file]\n", argv[0]);
        return 1;
    }

    pMapFile=0;
    pInpFile=0;
    pOutFile=0;
    pRejFile=0;

    strcpy(csMapFile, argv[1]);
    strcpy(csInpFile, argv[2]);
    strcpy(csOutFile, argv[3]);
    strcpy(csRejFile, argv[4]);
/*
 *     pBuffer = (char*)strrchr(csRejFile, '/');
 *         if(!pBuffer)
 *             {
 *                     pBuffer = (char*)strrchr(csRejFile,'\\');
 *                         }
 *
 *                             if(pBuffer && strlen(pBuffer) > 1)
 *                                 {
 *                                         pBuffer = (char*)strrchr(pBuffer,'.');
 *                                             }
 *                                                 else
 *                                                     {
 *                                                             pBuffer = (char*)strrchr(csRejFile,'.');
 *                                                                 }
 *
 *                                                                     if(pBuffer)
 *                                                                         {
 *                                                                                 sprintf(pBuffer, ".reject");
 *                                                                                     }
 *                                                                                         else
 *                                                                                             {
 *                                                                                                     strcat(csRejFile, ".reject");
 *                                                                                                         }
 *                                                                                                         */
    pInpFile = fopen(csInpFile, "r");
    if(!pInpFile)
    {
        fprintf(stderr, "Can not read the input file: %s\n", csInpFile);
        return 2;
    }

    pOutFile = fopen(csOutFile, "w");
    if(!pOutFile)
    {
        fprintf(stderr, "Can not create the output file: %s\n", csOutFile);
        return 2;
    }

    pMapFile = fopen(csMapFile, "r");
    if(!pMapFile)
    {
        fprintf(stderr, "Can not read the mapping file: %s\n", csMapFile);
        return 2;
    }

    nColCount  = 0;
    nColLength = 0;
    nRecLength = 0;

    while ( fgets(csReadBuff, MAX_BUFFER_LENGTH, pMapFile) && nColCount < MAX_MAPPING_COLUMN )
    {
        pBuffer = (char*)strchr(csReadBuff, '|');
        if(pBuffer)
        {
            nColLength = atoi(pBuffer+1);

            if(nColLength > 0)
            {
                nMapCols[nColCount] = nColLength;
                nRecLength += nColLength;
                nColCount++;
            }
        }
    }

    fclose(pMapFile);

    nRecCount = 0;
    nRejCount = 0;

    if(nRecLength > 0 && nColCount > 0)
    {
        int  nColIndex;
        int  nBufIndex;
        int  nReadLine = 0;
        int  nReadLength = 0;
        int  nTrimLength = 0;
        int  nWriteLength = 0;
        char csColumnBuff[MAX_BUFFER_LENGTH];
        char csWriteBuff[MAX_BUFFER_LENGTH];

        while( fgets(csReadBuff, MAX_BUFFER_LENGTH, pInpFile) )
        {
            nReadLine++;
            nBufIndex = 0;
            nWriteLength = 0;
            csWriteBuff[0]='\0';

            nReadLength = strlen(csReadBuff);
            if(csReadBuff[nReadLength-1] == '\n')
            {
                nReadLength--;
                csReadBuff[nReadLength] = '\0';
            }

            if(nReadLength == nRecLength)
            {
                for(nColIndex = 0; nColIndex < nColCount; nColIndex++)
                {
                    strncpy(csColumnBuff, csReadBuff + nBufIndex, nMapCols[nColIndex]);
                    csColumnBuff[nMapCols[nColIndex]]='\0';
                    nBufIndex += nMapCols[nColIndex];

                    trim(csColumnBuff, nMapCols[nColIndex]);
                    nTrimLength = strlen(csColumnBuff);

                    if(nColIndex == (nColCount-1))
                    {
                        strncpy(csWriteBuff+nWriteLength, csColumnBuff, nTrimLength);
                        nWriteLength += nTrimLength;
                        csWriteBuff[nWriteLength] = '\0';
                    }
                    else
                    {
                        strncpy(csWriteBuff+nWriteLength, csColumnBuff, nTrimLength);
                        nWriteLength += nTrimLength;
                        csWriteBuff[nWriteLength++] = '|';
                    }
                }

                fprintf(pOutFile, "%s\n", csWriteBuff);
                nRecCount++;
            }
            else
            {
                if(!pRejFile)
                {
                    pRejFile = fopen(csRejFile,"w");
                    if(pRejFile)
                    {
                        fprintf(pRejFile, "LINE[%d]:%s\n", nReadLine, csReadBuff);
                        nRejCount++;                        
                    }
                }
                else
                {
                    fprintf(pRejFile, "LINE[%d]:%s\n", nReadLine, csReadBuff);
                    nRejCount++;
                }
            }
        }
    }

    fclose(pInpFile);
    fclose(pOutFile);

    if(pRejFile)
    {
        fclose(pRejFile);
    }

    return 0;
}

