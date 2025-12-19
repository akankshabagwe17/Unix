#!/bin/sh

MAIL="vijaypa@amdocs.com,ashwinka@amdocs.com,ITCMIUnixIndiaGroup@int.amdocs.com"

cat /ansible/CMI/TEST/build_logs/patch/patchlog.csv | tr -d \\\\r | mailx -s "Patch Status for $BUILD_DISPLAY_NAME" -S "from=CMI_Patching@amdocs.com" $MAIL

mysql -u root -p'Unix_22!' --host=10.124.30.195 << EOF 

use syspatchdb;


create table temp_table (hostname varchar(20), patch_status varchar(15), patch_remark varchar(15), patch_date varchar(15));

LOAD DATA LOCAL INFILE "/ansible/CMI/TEST/build_logs/patch/patchlog.csv" INTO TABLE temp_table FIELDS TERMINATED BY "," (hostname, patch_status, patch_remark, patch_date);

UPDATE TEST INNER JOIN temp_table ON temp_table.hostname = TEST.hostname SET TEST.patch_status = temp_table.patch_status, TEST.patch_remark = temp_table.patch_remark, TEST.patch_date = temp_table.patch_date;

drop table temp_table;

EOF

echo "Updated Patching Database after patching on `date | cut -d " " -f1,2,4,7` time `date | cut -d " " -f5,6`" >> /ansible/CMI/TEST/build_logs/patch/dbupdatelogs.csv


