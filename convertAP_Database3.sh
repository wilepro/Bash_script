#
# Bash file
#
# *****************************************************************
Format_record () {
   cat $1                                  | \
        tr '\r' '\n'                       | \
        sed -e 's/^--More--.*$//'          | \
        grep -v '^.*mynode.*$'             | \
        grep -v ' . = .*$'                 | \
        grep -v 'Total APs'                | \
        sed -e 's/^AP Database.*$//'       | \
        sed -e 's/^----.*$//'              | \
        sed -e 's/^Name.*User$//'          | \
        sed -e 's/Up //'                   | \
        sed -e 's/ *$//'                   | \
        grep .                             | \
        sed -e 's/  */;/g'                 
}

# *****************************************************************
convert_to_time () {

duration=`echo $1 | sed -e 's/[a-z]//g'`
nb_field=`echo $duration | awk -F : '{print NF}'`
if [ $nb_field = 4 ]
then
   jours=`echo $duration | awk -F : '{print $1}'`
   heures=`echo $duration | awk -F : '{print $2}'`
   minutes=`echo $duration | awk -F : '{print $3}'`
   secondes=`echo $duration | awk -F : '{print $4}'`

   jour_en_hrs=`echo "24*$jours" | bc`
   heures=`echo "$jour_en_hrs+$heures" | bc`

else
   heures=`echo $duration | awk -F : '{print $1}'`
   minutes=`echo $duration | awk -F : '{print $2}'`
   secondes=`echo $duration | awk -F : '{print $3}'`
fi 
uptime="$heures:$minutes:$secondes"
echo $uptime
}

# *****************************************************************
Add_uptime_for_Excel () {

#uptime=17d:10h:50m:57s

for lines in $(cat $1)
do
   nb_field=`echo $lines | awk -F \; '{print NF}'`
   if [ $nb_field = 12 ]
   then
      uptime=`echo $lines | awk -F \; '{print $5}'`
      if [ $uptime != "Down" ] && [ $uptime != "Status" ]
      then
        echo -n "OK;$lines;"
        convert_to_time $uptime
      else
        echo "OK;$lines;"
      fi
   else
      echo "Champ manquant;$lines;"
   fi
done
}

# *****************************************************************
# MAIN PROGRAM
#
# Generation du header
tmpOutFile=/tmp/convertApDB$$
cat $1                                     | \
        tr '\r' '\n'                       | \
        head -10                           | \
        grep '^Name.*User$'                | \
        sed -e 's/AP Type/AP_Type/'        | \
        sed -e 's/IP Address/IP_Address/'  | \
        sed -e 's/Switch IP/Switch_IP/'    | \
        sed -e 's/Standby IP/Standby_IP/'  | \
        sed -e 's/Wired MAC Address/Wired_MAC_Address/'  | \
        sed -e 's/Serial #/Serial_#/'      | \
        sed -e 's/Port//'  | \
        sed -e 's/Outer IP/Outer_IP/'      | \
        sed -e 's/User/UpTimeInHour/'      | \
        sed -e 's/  */;/g'                 > $tmpOutFile

# Generation du détail
Format_record $1  >> $tmpOutFile

# Ajout de l'heure pour un format Excel
Add_uptime_for_Excel $tmpOutFile

#
# END OF SCRIPT

