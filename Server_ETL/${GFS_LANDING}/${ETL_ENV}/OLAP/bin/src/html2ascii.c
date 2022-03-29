#include <stdio.h>
#include <string.h>
#include <strings.h>
#include <stdlib.h>

#define LineSize  10240 /*LineSize = 10KB*/

int main(int argc, char* argv[])
{
    char ReadLine[LineSize];
    char WriteLine[LineSize];
    int TotalByte, ReadIndex, WriteIndex;

    while(gets(ReadLine))
    {
        TotalByte = strlen(ReadLine);
        WriteIndex = 0;

        for(ReadIndex=0; ReadIndex<TotalByte; ReadIndex++)
        {
            if(ReadLine[ReadIndex] >= 32 || ReadLine[ReadIndex] <0)
            {
                if(ReadLine[ReadIndex] == '|' && ReadLine[ReadIndex+1] == '|' && ReadLine[ReadIndex+2] == '|')
                {
                    WriteLine[WriteIndex]= '|';
                    WriteIndex++;
                    ReadIndex+=2;
                }
                else
                {
                    if(ReadLine[ReadIndex]=='&' && ReadLine[ReadIndex+1]=='#' && ReadLine[ReadIndex+6] == ';')
                    {
                        if(ReadLine[ReadIndex+2]=='3')
                        {
                                 if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='8' && ReadLine[ReadIndex+5]=='5') {WriteLine[WriteIndex]=161; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='8' && ReadLine[ReadIndex+5]=='6') {WriteLine[WriteIndex]=162; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='8' && ReadLine[ReadIndex+5]=='7') {WriteLine[WriteIndex]=163; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='8' && ReadLine[ReadIndex+5]=='8') {WriteLine[WriteIndex]=164; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='8' && ReadLine[ReadIndex+5]=='9') {WriteLine[WriteIndex]=165; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='9' && ReadLine[ReadIndex+5]=='0') {WriteLine[WriteIndex]=166; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='9' && ReadLine[ReadIndex+5]=='1') {WriteLine[WriteIndex]=167; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='9' && ReadLine[ReadIndex+5]=='2') {WriteLine[WriteIndex]=168; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='9' && ReadLine[ReadIndex+5]=='3') {WriteLine[WriteIndex]=169; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='9' && ReadLine[ReadIndex+5]=='4') {WriteLine[WriteIndex]=170; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='9' && ReadLine[ReadIndex+5]=='5') {WriteLine[WriteIndex]=171; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='9' && ReadLine[ReadIndex+5]=='6') {WriteLine[WriteIndex]=172; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='9' && ReadLine[ReadIndex+5]=='7') {WriteLine[WriteIndex]=173; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='9' && ReadLine[ReadIndex+5]=='8') {WriteLine[WriteIndex]=174; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='5' && ReadLine[ReadIndex+4]=='9' && ReadLine[ReadIndex+5]=='9') {WriteLine[WriteIndex]=175; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='0' && ReadLine[ReadIndex+5]=='0') {WriteLine[WriteIndex]=176; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='0' && ReadLine[ReadIndex+5]=='1') {WriteLine[WriteIndex]=177; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='0' && ReadLine[ReadIndex+5]=='2') {WriteLine[WriteIndex]=178; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='0' && ReadLine[ReadIndex+5]=='3') {WriteLine[WriteIndex]=179; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='0' && ReadLine[ReadIndex+5]=='4') {WriteLine[WriteIndex]=180; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='0' && ReadLine[ReadIndex+5]=='5') {WriteLine[WriteIndex]=181; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='0' && ReadLine[ReadIndex+5]=='6') {WriteLine[WriteIndex]=182; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='0' && ReadLine[ReadIndex+5]=='7') {WriteLine[WriteIndex]=183; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='0' && ReadLine[ReadIndex+5]=='8') {WriteLine[WriteIndex]=184; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='0' && ReadLine[ReadIndex+5]=='9') {WriteLine[WriteIndex]=185; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='0') {WriteLine[WriteIndex]=186; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='1') {WriteLine[WriteIndex]=187; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='2') {WriteLine[WriteIndex]=188; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='3') {WriteLine[WriteIndex]=189; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='4') {WriteLine[WriteIndex]=190; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='5') {WriteLine[WriteIndex]=191; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='6') {WriteLine[WriteIndex]=192; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='7') {WriteLine[WriteIndex]=193; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='8') {WriteLine[WriteIndex]=194; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='9') {WriteLine[WriteIndex]=195; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='0') {WriteLine[WriteIndex]=196; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='1') {WriteLine[WriteIndex]=197; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='2') {WriteLine[WriteIndex]=198; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='3') {WriteLine[WriteIndex]=199; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='4') {WriteLine[WriteIndex]=200; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='5') {WriteLine[WriteIndex]=201; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='6') {WriteLine[WriteIndex]=202; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='7') {WriteLine[WriteIndex]=203; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='8') {WriteLine[WriteIndex]=204; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='9') {WriteLine[WriteIndex]=205; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='3' && ReadLine[ReadIndex+5]=='0') {WriteLine[WriteIndex]=206; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='3' && ReadLine[ReadIndex+5]=='1') {WriteLine[WriteIndex]=207; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='3' && ReadLine[ReadIndex+5]=='2') {WriteLine[WriteIndex]=208; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='3' && ReadLine[ReadIndex+5]=='3') {WriteLine[WriteIndex]=209; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='3' && ReadLine[ReadIndex+5]=='4') {WriteLine[WriteIndex]=210; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='3' && ReadLine[ReadIndex+5]=='5') {WriteLine[WriteIndex]=211; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='3' && ReadLine[ReadIndex+5]=='6') {WriteLine[WriteIndex]=212; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='3' && ReadLine[ReadIndex+5]=='7') {WriteLine[WriteIndex]=213; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='3' && ReadLine[ReadIndex+5]=='8') {WriteLine[WriteIndex]=214; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='3' && ReadLine[ReadIndex+5]=='9') {WriteLine[WriteIndex]=215; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='4' && ReadLine[ReadIndex+5]=='0') {WriteLine[WriteIndex]=216; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='4' && ReadLine[ReadIndex+5]=='1') {WriteLine[WriteIndex]=217; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='4' && ReadLine[ReadIndex+5]=='2') {WriteLine[WriteIndex]=218; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='4' && ReadLine[ReadIndex+5]=='3') {WriteLine[WriteIndex]=219; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='4' && ReadLine[ReadIndex+5]=='4') {WriteLine[WriteIndex]=220; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='4' && ReadLine[ReadIndex+5]=='5') {WriteLine[WriteIndex]=221; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='4' && ReadLine[ReadIndex+5]=='6') {WriteLine[WriteIndex]=222; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='4' && ReadLine[ReadIndex+5]=='7') {WriteLine[WriteIndex]=223; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='4' && ReadLine[ReadIndex+5]=='8') {WriteLine[WriteIndex]=224; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='4' && ReadLine[ReadIndex+5]=='9') {WriteLine[WriteIndex]=225; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='5' && ReadLine[ReadIndex+5]=='0') {WriteLine[WriteIndex]=226; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='5' && ReadLine[ReadIndex+5]=='1') {WriteLine[WriteIndex]=227; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='5' && ReadLine[ReadIndex+5]=='2') {WriteLine[WriteIndex]=228; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='5' && ReadLine[ReadIndex+5]=='3') {WriteLine[WriteIndex]=229; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='5' && ReadLine[ReadIndex+5]=='4') {WriteLine[WriteIndex]=230; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='5' && ReadLine[ReadIndex+5]=='5') {WriteLine[WriteIndex]=231; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='5' && ReadLine[ReadIndex+5]=='6') {WriteLine[WriteIndex]=232; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='5' && ReadLine[ReadIndex+5]=='7') {WriteLine[WriteIndex]=233; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='5' && ReadLine[ReadIndex+5]=='8') {WriteLine[WriteIndex]=234; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='5' && ReadLine[ReadIndex+5]=='9') {WriteLine[WriteIndex]=235; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='6' && ReadLine[ReadIndex+5]=='0') {WriteLine[WriteIndex]=236; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='6' && ReadLine[ReadIndex+5]=='1') {WriteLine[WriteIndex]=237; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='6' && ReadLine[ReadIndex+5]=='2') {WriteLine[WriteIndex]=238; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='6' && ReadLine[ReadIndex+5]=='3') {WriteLine[WriteIndex]=239; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='6' && ReadLine[ReadIndex+5]=='4') {WriteLine[WriteIndex]=240; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='6' && ReadLine[ReadIndex+5]=='5') {WriteLine[WriteIndex]=241; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='6' && ReadLine[ReadIndex+5]=='6') {WriteLine[WriteIndex]=242; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='6' && ReadLine[ReadIndex+5]=='7') {WriteLine[WriteIndex]=243; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='6' && ReadLine[ReadIndex+5]=='8') {WriteLine[WriteIndex]=244; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='6' && ReadLine[ReadIndex+5]=='9') {WriteLine[WriteIndex]=245; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='7' && ReadLine[ReadIndex+5]=='0') {WriteLine[WriteIndex]=246; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='7' && ReadLine[ReadIndex+5]=='1') {WriteLine[WriteIndex]=247; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='7' && ReadLine[ReadIndex+5]=='2') {WriteLine[WriteIndex]=248; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='6' && ReadLine[ReadIndex+4]=='7' && ReadLine[ReadIndex+5]=='3') {WriteLine[WriteIndex]=249; WriteIndex++; ReadIndex += 6;}
                        }
                        else if(ReadLine[ReadIndex+2]=='8')
                        {
                                 if(ReadLine[ReadIndex+3]=='2' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='1') {WriteLine[WriteIndex]=150; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='2' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='2') {WriteLine[WriteIndex]=151; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='2' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='6') {WriteLine[WriteIndex]=145; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='2' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='7') {WriteLine[WriteIndex]=146; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='2' && ReadLine[ReadIndex+4]=='1' && ReadLine[ReadIndex+5]=='8') {WriteLine[WriteIndex]= 46; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='2' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='0') {WriteLine[WriteIndex]=147; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='2' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='1') {WriteLine[WriteIndex]=148; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='2' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='2') {WriteLine[WriteIndex]= 20; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='2' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='4') {WriteLine[WriteIndex]= 16; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='2' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='5') {WriteLine[WriteIndex]= 20; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='2' && ReadLine[ReadIndex+4]=='2' && ReadLine[ReadIndex+5]=='6') {WriteLine[WriteIndex]=149; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='2' && ReadLine[ReadIndex+4]=='3' && ReadLine[ReadIndex+5]=='0') {WriteLine[WriteIndex]=133; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='2' && ReadLine[ReadIndex+4]=='4' && ReadLine[ReadIndex+5]=='0') {WriteLine[WriteIndex]= 20; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='3' && ReadLine[ReadIndex+4]=='6' && ReadLine[ReadIndex+5]=='4') {WriteLine[WriteIndex]=128; WriteIndex++; ReadIndex += 6;}
                            else if(ReadLine[ReadIndex+3]=='4' && ReadLine[ReadIndex+4]=='8' && ReadLine[ReadIndex+5]=='2') {WriteLine[WriteIndex]= 20; WriteIndex++; ReadIndex += 6;}
                        }
                        else
                        {
                            WriteLine[WriteIndex]=ReadLine[ReadIndex];
                            WriteIndex++;
                        }
                    }
                    else
                    {
                        if(   ReadLine[ReadIndex  ] == 'n'
                          &&  ReadLine[ReadIndex+1] == 'u'
                          &&  ReadLine[ReadIndex+2] == 'l'
                          &&  ReadLine[ReadIndex+3] == 'l'
                          && (ReadLine[ReadIndex+4] == '|' || ReadIndex == TotalByte-1)
                          && (ReadIndex == 0 || (ReadIndex > 0 && ReadLine[ReadIndex-1] == '|')) )
                        {
                            ReadIndex+=3;
                        }
                        else
                        {
                            if(ReadLine[ReadIndex] == '|')
                            {
                                WriteLine[WriteIndex++] = '~';
                                WriteLine[WriteIndex++] = '~';
                            }
                            else if(ReadLine[ReadIndex] == ' ')
                            {
                                if(ReadLine[ReadIndex-1] != ' ')
                                {
                                    WriteLine[WriteIndex] = ReadLine[ReadIndex];
                                    WriteIndex++;
                                }
                            }
                            else
                            {
                                WriteLine[WriteIndex] = ReadLine[ReadIndex];
                                WriteIndex++;
                            }
                        }
                    }
                }
            }
        }

        WriteLine[WriteIndex] = '\0';
        printf("%s\n", WriteLine);
    }
}
