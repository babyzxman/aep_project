#echo $1
#date +"%d/%m/%Y %H:%M:%S:%3N"
DIR=$(dirname "${1}")
FILENAME=${1##*/}
echo "splited valeu :: Dir=$DIR - FilePath=$FILENAME"
cd $DIR
cp $FILENAME $FILENAME.t
unzip $FILENAME
mv $FILENAME.t $FILENAME
rm -rf ${1}
cd -
echo "ext create|ok|$FILENAME"
#date +"%d/%m/%Y %H:%M:%S:%3N"
