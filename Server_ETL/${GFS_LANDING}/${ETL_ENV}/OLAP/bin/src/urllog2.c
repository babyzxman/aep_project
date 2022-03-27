#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>

/***** Input file format *****
------------------------------
  column name
------------------------------
 0. log_date
 1. unknow
 2. cs_username
 3. cs_ip
 4. status
 5. size
 6. method
 7. cs_host
 8. cs_port
 9. content_url
10. content_type
11. user_agent
*****************************/

#define BUFFSIZE           10240

#define LOG_DATE               0
#define UNKNOWN                1
#define CS_USERNAME            2
#define CS_IP                  3
#define STATUS                 4
#define SIZE                   5
#define METHOD                 6
#define CS_HOST                7
#define CS_PORT                8
#define CONTENT_URL            9
#define CONTENT_TYPE          10
#define USER_AGENT            11

#define MAXLEN_DEFAULT       256
#define MAXLEN_LOG_DATE       15
#define MAXLEN_UNKNOWN        50
#define MAXLEN_CS_USERNAME    50
#define MAXLEN_CS_IP          50
#define MAXLEN_STATUS         50
#define MAXLEN_SIZE           50
#define MAXLEN_METHOD         20
#define MAXLEN_CS_HOST       250
#define MAXLEN_CS_PORT        20
#define MAXLEN_CONTENT_URL   MAXLEN_DEFAULT
#define MAXLEN_CONTENT_TYPE  MAXLEN_DEFAULT
#define MAXLEN_USER_AGENT    MAXLEN_DEFAULT

#define NUM_OF_COLUMN         12

int main(int argc, char *argv[])
{
    char ReadLine[BUFFSIZE];
    char WriteLine[BUFFSIZE];
    int nWriteIndex, nReadIndex, nReadByte, nColIndex, nColLength, nColMaxLength;

    while(gets(ReadLine))
    {
        nReadByte=strlen(ReadLine);
        nWriteIndex=0;
        nReadIndex=0;
        WriteLine[0]='\0';

        if(  ReadLine[ 0] < '0' || ReadLine[ 0] > '9'
          || ReadLine[ 1] < '0' || ReadLine[ 1] > '9'
          || ReadLine[ 2] < '0' || ReadLine[ 2] > '9'
          || ReadLine[ 3] < '0' || ReadLine[ 3] > '9'
          || ReadLine[ 4] < '0' || ReadLine[ 4] > '9'
          || ReadLine[ 5] < '0' || ReadLine[ 5] > '9'
          || ReadLine[ 6] < '0' || ReadLine[ 6] > '9'
          || ReadLine[ 7] < '0' || ReadLine[ 7] > '9'
          || ReadLine[ 8] != ' '
          || ReadLine[ 9] < '0' || ReadLine[ 9] > '9'
          || ReadLine[10] < '0' || ReadLine[10] > '9'
          || ReadLine[11] != ':'
          || ReadLine[12] < '0' || ReadLine[12] > '9'
          || ReadLine[13] < '0' || ReadLine[13] > '9'
          || ReadLine[14] != ':'
          || ReadLine[15] < '0' || ReadLine[15] > '9'
          || ReadLine[16] < '0' || ReadLine[16] > '9' )
        {
            /*Ignore record does not begin with "YYYYMMDD HH:MI:SS"*/
            continue;
        }

        WriteLine[ 0] = ReadLine[ 0]; /* y */
        WriteLine[ 1] = ReadLine[ 1]; /* y */
        WriteLine[ 2] = ReadLine[ 2]; /* y */
        WriteLine[ 3] = ReadLine[ 3]; /* y */
        WriteLine[ 4] = '-';          /* - */
        WriteLine[ 5] = ReadLine[ 4]; /* m */
        WriteLine[ 6] = ReadLine[ 5]; /* m */
        WriteLine[ 7] = '-';          /* - */
        WriteLine[ 8] = ReadLine[ 6]; /* d */
        WriteLine[ 9] = ReadLine[ 7]; /* d */

        WriteLine[10] = ReadLine[ 8];

        WriteLine[11] = ReadLine[ 9]; /* h */
        WriteLine[12] = ReadLine[10]; /* h */
        WriteLine[13] = ReadLine[11]; /* : */
        WriteLine[14] = ReadLine[12]; /* m */
        WriteLine[15] = ReadLine[13]; /* m */
        WriteLine[16] = ReadLine[14]; /* : */
        WriteLine[17] = ReadLine[15]; /* s */
        WriteLine[18] = ReadLine[16]; /* s */
        WriteLine[19] = '|';
        nWriteIndex=20;

        for(nReadIndex=18;nReadIndex<nReadByte; nReadIndex++)
        {
            if(ReadLine[nReadIndex] == '|')
            {
                nReadIndex++;
                break;
            }
        }

        if( ReadLine[nReadIndex]   < '0' || ReadLine[nReadIndex]   > '9'
         || ReadLine[nReadIndex+1] < '0' || ReadLine[nReadIndex+1] > '9'
         || ReadLine[nReadIndex+2] < '0' || ReadLine[nReadIndex+2] > '9'
         || ReadLine[nReadIndex+3] < '0' || ReadLine[nReadIndex+3] > '9'
         || ReadLine[nReadIndex+4] < '0' || ReadLine[nReadIndex+4] > '9'
         || ReadLine[nReadIndex+5] < '0' || ReadLine[nReadIndex+5] > '9'
         || ReadLine[nReadIndex+6] < '0' || ReadLine[nReadIndex+6] > '9'
         || ReadLine[nReadIndex+7] < '0' || ReadLine[nReadIndex+7] > '9'
         || ReadLine[nReadIndex+8] < '0' || ReadLine[nReadIndex+8] > '9'
         || ReadLine[nReadIndex+9] < '0' || ReadLine[nReadIndex+9] > '9')
        {
            /*Ignore record with null value or non mobile_no on column CS_USERNAME*/
            continue;
        }

        nColIndex = CS_USERNAME;
        nColMaxLength = MAXLEN_CS_USERNAME;
        nColLength=0;
        

        for(; nReadIndex<nReadByte; nReadIndex++)
        {
            if((ReadLine[nReadIndex] < 0 || ReadLine[nReadIndex] >= 32) && nColLength < nColMaxLength)
            {
                WriteLine[nWriteIndex]=ReadLine[nReadIndex];
                nWriteIndex++;
            }

            if(ReadLine[nReadIndex] == '|')
            {
                if(nColLength >= nColMaxLength)
                {
                    WriteLine[nWriteIndex]='|';
                    nWriteIndex++;
                }

                nColIndex++;
                nColLength=0;

                if(nColIndex >= NUM_OF_COLUMN)
                {
                    nWriteIndex--;
                    break;
                }
                else
                {
                    switch(nColIndex)
                    {
                        case LOG_DATE    : nColMaxLength = MAXLEN_LOG_DATE    ; break;
                        case CS_USERNAME : nColMaxLength = MAXLEN_CS_USERNAME ; break;
                        case CS_IP       : nColMaxLength = MAXLEN_CS_IP       ; break;
                        case STATUS      : nColMaxLength = MAXLEN_STATUS      ; break;
                        case SIZE        : nColMaxLength = MAXLEN_SIZE        ; break;
                        case METHOD      : nColMaxLength = MAXLEN_METHOD      ; break;
                        case CS_HOST     : nColMaxLength = MAXLEN_CS_HOST     ; break;
                        case CS_PORT     : nColMaxLength = MAXLEN_CS_PORT     ; break;
                        case CONTENT_URL : nColMaxLength = MAXLEN_CONTENT_URL ; break;
                        case CONTENT_TYPE: nColMaxLength = MAXLEN_CONTENT_TYPE; break;
                        case USER_AGENT  : nColMaxLength = MAXLEN_USER_AGENT  ; break;
                        default          : nColMaxLength = MAXLEN_DEFAULT     ;
                    }
                }
            }
            else
            {
                nColLength++;
            }
        }

        if(nReadIndex>=nReadByte)
        {
            nColIndex++;
        }

        if(nColIndex < NUM_OF_COLUMN)
        {
            int nRemainCol;

            for(nRemainCol=NUM_OF_COLUMN-nColIndex; nRemainCol > 0; nRemainCol--)
            {
                WriteLine[nWriteIndex]='|';
                nWriteIndex++;
            }
        }

        WriteLine[nWriteIndex]='\0';
        printf("%s\n", WriteLine);
    }

    return 0;
}
