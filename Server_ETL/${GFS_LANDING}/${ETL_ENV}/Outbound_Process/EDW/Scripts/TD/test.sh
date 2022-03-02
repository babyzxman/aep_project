

Func_Gen_Random_Word()
{
    if [ $# -ne 1 ]
    then
        echo "Please specify number of random words, Which you want to generate !" | tee -a ${LOGFILE}
    else
        Func_Gen_Random_Word=temp_`date +%Y%m%d%H%M%S`.$$.$RANDOM.tmp
    fi

    # Constants
    X=0
    ALL_NON_RANDOM_WORDS=$(cat /usr/share/dict/words | egrep -io -e '([a-zA-Z0-9_][a-zA-Z0-9_])*')

    # total number of non-random words available
    non_random_words=`cat $ALL_NON_RANDOM_WORDS | wc -l`

    RANDWRD=""
    # while loop to generate random words
    # number of random generated words depends on supplied argument
    while [ "$X" -lt "$1" ]
    do
        random_number=$(od -N3 -An -i /dev/urandom | awk -v f=0 -v r="$non_random_words" '{printf "%i\n", f + r * $1 / 16777216}')
        echo $random_number
        RANDWRD=temp_${RANDWRD}$(sed `echo $random_number`"q;d" $ALL_NON_RANDOM_WORDS)
        
        let "X = X + 1"
    done
    Func_Gen_Random_Word=${RANDWRD}_$(date +%Y%m%d%H%M%S).$$.$RANDOM.tmp
}


echo $(Func_Gen_Random_Word 2)

