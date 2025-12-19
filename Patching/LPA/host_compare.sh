#!/bin/bash

crq_inventory=/ansible/CMI/SPRINT/non-prod/build_logs/patch/host_$BUILD_DISPLAY_NAME
#crq_inventory=file1
user_input=/ansible/CMI/SPRINT/non-prod/build_logs/patch/host_patch
#user_input=file2
final_inv=/ansible/CMI/SPRINT/non-prod/build_logs/patch/host_final_$BUILD_DISPLAY_NAME
#final_inv=file3

>$final_inv

for i in `cat $crq_inventory`;
do
	for j in `cat $user_input`;
do

if [ "$i" ==  "$j" ]; then
 
	echo "$j" >> $final_inv

else

	if [ "$j" == "ALL" ]; then

 		/usr/bin/sudo cat $crq_inventory > $final_inv	

	fi
fi	
done
done
