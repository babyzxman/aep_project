import csv
import sys

input_file=sys.argv[1]
output_file=sys.argv[2]
replace_column_list=sys.argv[3].split(',') # 1,2,3

with open(output_file,"w") as write_csv_file:
    csv_writer = csv.writer(write_csv_file, delimiter=',', quotechar='"', quoting=csv.QUOTE_MINIMAL)

    with open (input_file,"r") as read_csv_file:
        csv_reader = csv.reader(read_csv_file,delimiter=',', quotechar='"')
        for row in csv_reader:
            result=[]
            for idx in range(0,len(row)):
                if str(idx+1) in replace_column_list:
                    tmp = row[idx].strip()
                    if  tmp == "-":
                        result.append(0)
                    else:
                        result.append(tmp.replace(",",""))
                else:
                    result.append(row[idx]) 
            csv_writer.writerow(result)
