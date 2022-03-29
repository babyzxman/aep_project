#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Sendmail_Monitor.ksh
# Description    : Send monitoring report
# Parameter      : 1. Process Name (require)
#                  2. Process Parameter (optional)
#                  3. Mail CC (optional)
#                  4. Mail BCC (optional)
# Create Date    : 12-FEB-2020                                                           #
# Author         : Gun Thep-injai                                                        #
# Usage          : Ebiz_OLAP_Sendmail_Monitor.ksh <PROCESS_NAME> [PARAMETER] [MAILL_CC] [MAILL_BCC]
##########################################################################################
. /usr/home/AEP/aepsrv/setpath.sh

ProcName="${1}"
ProcPara="${2}"
MailCc="${3}"
MailBcc="${4}"

## export VSQL_DATABASE='prodgp'
## export VSQL_HOST='10.251.54.71'
## export VSQL_PORT='5432'
export VSQL_USER='gunt'
export PATH_OUTBOUND='/usr/home/AEP/aepsrv/OLAP/outbound'

##########################################################################################
# Script defined function:
##########################################################################################
Func_Get_Recipient()
{
    psql -tqc "select owner_process_name from prod_log.process_summary_daily_details where process_name='${ProcName}' group by 1;" | head -1 | sed s/' '//g
}

Func_Get_DataFile()
{
    Path="${PATH_OUTBOUND}"
    File="-"

    if [[ "${ProcName}" != "" ]]
    then
        if [[ "${ProcPara}" != "" ]]
        then
            File=`ls -t ${Path}/${ProcName}_${ProcPara}_??????.sync | head -1`
        else
            File=`ls -t ${Path}/${ProcName}_????????_??????.sync | head -1`
        fi
        
        File=`echo ${File} | sed s/'\.sync$'/'.dat'/`
        if [[ ! -f ${File} ]]
        then
            File="-"
        fi
    fi
    
    echo ${File}
}

Func_Chart_Builder()
{
    JarPath='/data-backup/vol/TDSOURCE/DW320/OLAP/java'
    java -jar ${JarPath}/SimpleChart.jar "${FileName}"
}

Func_Mail_Header()
{
    echo "From: $(whoami)@$(hostname)
To: ${MailTo}
Cc: ${MailCc}
Bcc: ${MailBcc}
Subject: ${Subject}
Mime-Version: 1.0
Content-Type: multipart/mixed; boundary=\"boundary-line\"

This is a MIME multipart mail message.

--boundary-line
Content-Type: text/html; charset=\"windows-874\"
"
}

Func_Content_Header()
{
    echo "<html xmlns:o=\"urn:schemas-microsoft-com:office:office\" xmlns:x=\"urn:schemas-microsoft-com:office:excel\" xmlns=\"http://www.w3.org/TR/REC-html40\">
<head>
<meta http-equiv=Content-Type content=\"text/html; charset=windows-874\">
<meta name=ProgId content=Excel.Sheet>
<meta name=Generator content=\"Microsoft Excel 14\">
<link rel=File-List href=\"table_template_files/filelist.xml\">
<style id=\"sendmail_table_template_32243_Styles\"><!--table
	{mso-displayed-decimal-separator:\"\.\";
	mso-displayed-thousand-separator:\"\,\";}
.xl6532243
	{padding-top:1px;
	padding-right:1px;
	padding-left:1px;
	mso-ignore:padding;
	color:black;
	font-size:11.0pt;
	font-weight:400;
	font-style:normal;
	text-decoration:none;
	font-family:Calibri, sans-serif;
	mso-font-charset:222;
	mso-number-format:\"\@\";
	text-align:general;
	vertical-align:bottom;
	mso-background-source:auto;
	mso-pattern:auto;
	white-space:nowrap;}
.xl6632243
	{padding-top:1px;
	padding-right:1px;
	padding-left:1px;
	mso-ignore:padding;
	color:black;
	font-size:11.0pt;
	font-weight:400;
	font-style:normal;
	text-decoration:none;
	font-family:Calibri, sans-serif;
	mso-font-charset:222;
	mso-number-format:\"_-* \#\,\#\#0\.00_-\;\\-* \#\,\#\#0\.00_-\;_-* \0022-\0022??_-\;_-\@_-\";
	text-align:general;
	vertical-align:bottom;
	mso-background-source:auto;
	mso-pattern:auto;
	white-space:nowrap;}
.xl6732243
	{padding-top:1px;
	padding-right:1px;
	padding-left:1px;
	mso-ignore:padding;
	color:black;
	font-size:11.0pt;
	font-weight:400;
	font-style:normal;
	text-decoration:none;
	font-family:Calibri, sans-serif;
	mso-font-charset:222;
	mso-number-format:General;
	text-align:general;
	vertical-align:bottom;
	mso-background-source:auto;
	mso-pattern:auto;
	white-space:nowrap;}
.xl6832243
	{padding-top:1px;
	padding-right:1px;
	padding-left:1px;
	mso-ignore:padding;
	color:black;
	font-size:11.0pt;
	font-weight:400;
	font-style:normal;
	text-decoration:none;
	font-family:Calibri, sans-serif;
	mso-font-charset:222;
	mso-number-format:\"\@\";
	text-align:center;
	vertical-align:middle;
	mso-background-source:auto;
	mso-pattern:auto;
	white-space:nowrap;}
.xl6932243
	{padding-top:1px;
	padding-right:1px;
	padding-left:1px;
	mso-ignore:padding;
	color:black;
	font-size:11.0pt;
	font-weight:400;
	font-style:normal;
	text-decoration:none;
	font-family:Calibri, sans-serif;
	mso-font-charset:222;
	mso-number-format:0;
	text-align:center;
	vertical-align:middle;
	border-top:none;
	border-right:.5pt solid windowtext;
	border-bottom:.5pt solid windowtext;
	border-left:.5pt solid windowtext;
	mso-background-source:auto;
	mso-pattern:auto;
	white-space:nowrap;}
.xl7032243
	{color:black;
	font-size:11.0pt;
	font-weight:400;
	font-style:normal;
	text-decoration:none;
	font-family:Calibri, sans-serif;
	mso-font-charset:222;
	mso-number-format:0;
	text-align:right;
	vertical-align:middle;
	border-top:none;
	border-right:.5pt solid windowtext;
	border-bottom:.5pt solid windowtext;
	border-left:none;
	mso-background-source:auto;
	mso-pattern:auto;
	white-space:nowrap;
	padding-right:3px;}
.xl7132243
	{padding-top:1px;
	padding-right:1px;
	padding-left:1px;
	mso-ignore:padding;
	color:black;
	font-size:11.0pt;
	font-weight:700;
	font-style:normal;
	text-decoration:none;
	font-family:Calibri, sans-serif;
	mso-font-charset:0;
	mso-number-format:0;
	text-align:center;
	vertical-align:middle;
	border:.5pt solid windowtext;
	background:#D8E4BC;
	mso-pattern:black none;
	white-space:normal;}
.xl7232243
	{padding-top:1px;
	padding-right:1px;
	padding-left:1px;
	mso-ignore:padding;
	color:black;
	font-size:11.0pt;
	font-weight:700;
	font-style:normal;
	text-decoration:none;
	font-family:Calibri, sans-serif;
	mso-font-charset:0;
	mso-number-format:0;
	text-align:center;
	vertical-align:middle;
	border:.5pt solid windowtext;
	background:#92D050;
	mso-pattern:black none;
	white-space:nowrap;}
--></style>
</head>"
}

Func_Content_Body()
{
    echo "<body>"
    AllLabel=`head -1 ${FileName}`
    AllGroup=`awk -F'|' 'BEGIN {label=""} {if(NR>1 && label != $1){label=$1; print label;}}' ${FileName}`

    LabelA1=`echo $AllLabel | awk -F'|' '{print $2}' | awk -F',' '{print $NF}'`
    Loop=0
    #echo "${AllGroup}" | while read -r Label
    for Label in `echo "${AllGroup}"`
    do
        LabelGroup[${Loop}]="${Label}"
        Loop="$((${Loop} + 1))"
    done
    
    Loop=0
    #echo "${AllLabel}" | awk -F'|' '{for(i=1; i<=NF; i++){if(i>2){print $i}}}' | while read -r Label
    TmpLabel=$(echo "${AllLabel}" | awk -F'|' '{for(i=1; i<=NF; i++){if(i>2){print $i}}}')
    for Label in `echo ${TmpLabel}`
    do
        LabelSubGroup[${Loop}]="${Label}"
        Loop="$((${Loop} + 1))"
    done
    
    NumOfGroup="${#LabelGroup[*]}"
    NumOfSubGroup="${#LabelSubGroup[*]}"
    TotalSubGroup="$((${NumOfGroup} * ${NumOfSubGroup}))"
    
    for PicFile in `ls ${FileName}_??.png | awk -F'/' '{print $NF}'`
    do
        echo "<img width=\"1024\" height=\"300\" src=\"${PicFile}\"><br/><br/>"
    done
    
    echo "<table border=0 cellpadding=0 cellspacing=0 width=1046 style='border-collapse: collapse;table-layout:fixed;width:789pt'>"
    ##echo "<col class=xl6532243 width=56 style='mso-width-source:userset;mso-width-alt: 2048;width:42pt'>
    ##      <col class=xl6632243 width=110 span=${TotalSubGroup} style='mso-width-source:userset; mso-width-alt:4022;width:83pt'>"
    
    echo "<tr class=xl6732243 height=20 style='height:15.0pt'><td rowspan=2 height=40 class=xl7132243 width=56 style='height:30.0pt; width:42pt'>${LabelA1}</td>"
    Loop=0
    while [[ ${Loop} -lt ${NumOfGroup} ]]
    do
        echo "<td colspan=${NumOfSubGroup} class=xl7132243 width=330 style='border-left:none;width:249pt'><span style='mso-spacerun:yes'>&nbsp;</span>${LabelGroup[${Loop}]}<span style='mso-spacerun:yes'>&nbsp;</span></td>"
        Loop="$((${Loop} + 1))"
    done
    echo "</tr>"
    
    echo "<tr class=xl6832243 height=20 style='mso-height-source:userset;height:15.0pt'>"
    Loop=0
    while [[ ${Loop} -lt ${NumOfGroup} ]]
    do
        SubLoop=0
        while [[ ${SubLoop} -lt ${NumOfSubGroup} ]]
        do
            if [[ ( ${Loop} -eq 0 ) && ( ${SubLoop} -eq 0 ) ]]
            then
                echo "<td height=20 class=xl7232243 style='height:15.0pt;border-top:none;  border-left:none'><span style='mso-spacerun:yes'>&nbsp;</span>${LabelSubGroup[${SubLoop}]}<span style='mso-spacerun:yes'>&nbsp;</span></td>"
            else
                echo "<td class=xl7232243 style='border-top:none;border-left:none'><span  style='mso-spacerun:yes'>&nbsp;</span>${LabelSubGroup[${SubLoop}]}<span style='mso-spacerun:yes'>&nbsp;</span></td>"
            fi
            SubLoop="$((${SubLoop} + 1))"
        done
        Loop="$((${Loop} + 1))"
    done
    echo "</tr>"
    
    Loop=0
    Label=''
    FirstLine='Y'
    while read -r ReadValue
    do
        if [[ "${FirstLine}" == 'Y' ]]
        then
            FirstLine='N'
        else
            TmpLabel=`echo "${ReadValue}" | awk -F'|' '{print $1}'`
            if [[ "${TmpLabel}" != "${Label}" ]]
            then
                Label="${TmpLabel}"
                Loop=0
            fi
            
            if [[ "${ValueList[${Loop}]}" == "" ]]
            then
                ReadValue=`echo "${ReadValue}" | cut -f2,3,4,5,6,7,8,9 -d'|'`
                ValueList[${Loop}]="${ReadValue}"
            else
                ReadValue=`echo "${ReadValue}" | cut -f3,4,5,6,7,8,9 -d'|'`
                ValueList[${Loop}]="${ValueList[${Loop}]}|${ReadValue}"
            fi
    
            Loop="$((${Loop} + 1))"
        fi
    done < ${FileName}
    
    MaxLoop="${#ValueList[*]}"
    Loop=0
    while [[ ${Loop} -lt ${MaxLoop} ]]
    do
        echo "<tr class=xl6732243 height=20 style='mso-height-source:userset;height:15.0pt'>"
        FirstValue='Y'
        #for Value in `echo "${ValueList[${Loop}]}" | awk -F'|' '{for(i=1; i<=NF; i++){print $i}}'`
        for Value in `echo "${ValueList[${Loop}]}" | awk -F'|' '{for(i=1; i<=NF; i++){if($i==""){print "&nbsp;";} else {print $i;}}}' | cut -f1 -d'.'`
        do
            if [[ "${FirstValue}" == 'Y' ]]
            then
                echo "<td height=20 class=xl6932243 style='height:15.0pt'>${Value}</td>"
                FirstValue='N'
            else
                echo "<td class=xl7032243>${Value}</td>"
            fi
        done
        echo "</tr>"
        Loop="$((${Loop} + 1))"
    done
    
    echo "
     <![if supportMisalignedColumns]>
     <tr height=0 style='display:none'>
      <td width=56 style='width:42pt'></td>"
      
    Loop=0
    while [[ ${Loop} -lt ${TotalSubGroup} ]]
    do
        echo "<td width=110 style='width:83pt'></td>"
        Loop="$((${Loop} + 1))"
    done
    
    echo "</tr>
     <![endif]>
    </table>
    </div>
    </body>"
}

Func_Content_Footer()
{
    echo "</html>"
    for PicFile in `ls ${FileName}_??.png`
    do
        PicName=`echo ${PicFile} | awk -F'/' '{print $NF}'`

        echo "--boundary-line"
        echo "Content-Type: image/png"
        echo "Content-Transfer-Encoding: base64"
        echo "Content-Location: ${PicName}"
        uuencode -m ${PicFile} ${PicName}
        rm ${PicFile}
    done
}

Func_Mail_Footer()
{
    echo ""
    echo "--boundary-line--"
    echo ""
}

##########################################################################################
# Program start here
##########################################################################################
Subject="DWH GREENPLUM <prodgp> : AUTO Summary Daily : ${ProcName} ${ProcPara}"
MailTo="$(Func_Get_Recipient)"
FileName="$(Func_Get_DataFile)"

ProcName=`echo ${ProcName} | sed s/' '//g`
ProcPara=`echo ${ProcPara} | sed s/' '//g`

if [[ ! -f ${FileName} ]]
then
    echo "[$(date +'%Y-%m-%d %H:%M:%S')]: Input file not found; ${FileName}"
    return 1
fi

Func_Chart_Builder

{
    Func_Mail_Header
    Func_Content_Header
    Func_Content_Body
    Func_Content_Footer
    Func_Mail_Footer
} | /usr/lib/sendmail -t 2>&1
