#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <time.h>

/***** Input file format *****
------------------------------
  column name
------------------------------
 0. log_date
 1. cs_username
 2. cs_ip
 3. status
 4. size
 5. method
 6. cs_host
 7. cs_port
 8. content_url
 9. content_type
10. user_agent
*****************************/

#define BUFFSIZE           10240

#define LOG_DATE               0
#define CS_USERNAME            1
#define CS_IP                  2
#define STATUS                 3
#define SIZE                   4
#define METHOD                 5
#define CS_HOST                6
#define CS_PORT                7
#define CONTENT_URL            8
#define CONTENT_TYPE           9
#define USER_AGENT            10

#define MAXLEN_DEFAULT       256
#define MAXLEN_LOG_DATE       15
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

#define NUM_OF_COLUMN         11

int main(int argc, char *argv[])
{
    char ReadLine[BUFFSIZE];
    char WriteLine[BUFFSIZE];
    int nWriteIndex, nReadIndex, nReadByte, nColIndex, nColLength, nColMaxLength;

    /*
    struct tm
    {
        int tm_sec  ; //seconds after the minute - [0, 60]
        int tm_min  ; //minutes after the hour - [0, 59]
        int tm_hour ; //hour since midnight - [0, 23]
        int tm_mday ; //day of the month - [1, 31]
        int tm_mon  ; //months since January - [0, 11]
        int tm_year ; //years since 1900
        int tm_wday ; //days since Sunday - [0, 6]
        int tm_yday ; //days since January 1 - [0, 365]
        int tm_isdst; //flag for alternate daylight savings time
    }
    */
    time_t Tnow;
    struct tm* TMnow;
    int YearNow, YearPrev;
    int MonthNow;
    int nDataMonth, nDataYear;

    Tnow = time((time_t*) NULL);
    TMnow = localtime(&Tnow);
    YearNow = TMnow->tm_year+1900;
    MonthNow = TMnow->tm_mon;

    while(gets(ReadLine))
    {
        nReadByte=strlen(ReadLine);
        nWriteIndex=0;
        nReadIndex=0;
        WriteLine[0]='\0';

        if(strncmp(ReadLine,"Jan",3) == 0) {nDataMonth = 0;}
        else if(strncmp(ReadLine,"Feb",3) == 0) {nDataMonth =  1;}
        else if(strncmp(ReadLine,"Mar",3) == 0) {nDataMonth =  2;}
        else if(strncmp(ReadLine,"Apr",3) == 0) {nDataMonth =  3;}
        else if(strncmp(ReadLine,"May",3) == 0) {nDataMonth =  4;}
        else if(strncmp(ReadLine,"Jun",3) == 0) {nDataMonth =  5;}
        else if(strncmp(ReadLine,"Jul",3) == 0) {nDataMonth =  6;}
        else if(strncmp(ReadLine,"Aug",3) == 0) {nDataMonth =  7;}
        else if(strncmp(ReadLine,"Sep",3) == 0) {nDataMonth =  8;}
        else if(strncmp(ReadLine,"Oct",3) == 0) {nDataMonth =  9;}
        else if(strncmp(ReadLine,"Nov",3) == 0) {nDataMonth = 10;}
        else if(strncmp(ReadLine,"Dec",3) == 0) {nDataMonth = 11;}
        else {nDataMonth = 99;}

        if(  nDataMonth > 11
          /*|| ReadLine[ 4] < '0' || ReadLine[ 4] > '9'*/
          ||(ReadLine[ 4] < '0' && ReadLine[ 4] != ' ') || ReadLine[ 4] > '9'
          || ReadLine[ 5] < '0' || ReadLine[ 5] > '9'
          || ReadLine[ 6] != ' '
          || ReadLine[ 7] < '0' || ReadLine[ 7] > '9'
          || ReadLine[ 8] < '0' || ReadLine[ 8] > '9'
          || ReadLine[ 9] != ':'
          || ReadLine[10] < '0' || ReadLine[10] > '9'
          || ReadLine[11] < '0' || ReadLine[11] > '9'
          || ReadLine[12] != ':'
          || ReadLine[13] < '0' || ReadLine[13] > '9'
          || ReadLine[14] < '0' || ReadLine[14] > '9' )
        {
            /*Ignore record does not begin with "MON DD HH:MI:SS"*/
            continue;
        }

        if(nDataMonth > MonthNow)
        {
            nDataYear = YearNow-1;
        }
        else
        {
            nDataYear = YearNow;
        }

        sprintf(WriteLine, "%04d-%02d-", nDataYear, nDataMonth+1);
        WriteLine[ 8] =(ReadLine[ 4] != ' ')?ReadLine[ 4]:'0';
        WriteLine[ 9] = ReadLine[ 5];
        WriteLine[10] = ReadLine[ 6];
        WriteLine[11] = ReadLine[ 7];
        WriteLine[12] = ReadLine[ 8];
        WriteLine[13] = ReadLine[ 9];
        WriteLine[14] = ReadLine[10];
        WriteLine[15] = ReadLine[11];
        WriteLine[16] = ReadLine[12];
        WriteLine[17] = ReadLine[13];
        WriteLine[18] = ReadLine[14];
        WriteLine[19] = '|';
        nWriteIndex=20;

        for(nReadIndex=15;nReadIndex<nReadByte; nReadIndex++)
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
