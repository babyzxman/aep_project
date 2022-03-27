#echo $1
#date +"%d/%m/%Y %H:%M:%S:%3N"
DIR=$(dirname "${1}")
FILENAME=${1##*/}
echo "splited valeu :: Dir=$DIR - FilePath=$FILENAME"
cd $DIR
cp $FILENAME $FILENAME.t
uncompress $FILENAME
mv $FILENAME.t $FILENAME
cd -
echo "ext create|ok|$FILENAME|$(cat ${FILENAME} | awk 'NR' | wc -l)"
#date +"%d/%m/%Y %H:%M:%S:%3N"


