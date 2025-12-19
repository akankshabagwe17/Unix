#!/bin/sh

mysql --user=root --password='Unix_22!' --host=10.124.30.195   -e " use syspatchdb; create table temp_sprnp1 (Hostname varchar(20), OS_version varchar(99), kernel varchar(99), primary key(Hostname)) "     

mysql --user=root --password='Unix_22!' --host=10.124.30.195   -e " use syspatchdb; create table temp_sprnp2 (Hostname varchar(20), patch_status varchar(15), patch_remark varchar(15), patch_date varchar(10), primary key (Hostname) ) "     

mysql --user=root --password='Unix_22!' --host=10.124.30.195   -e " use syspatchdb; LOAD DATA LOCAL INFILE '/ansible/CMI/SPRINT/non-prod/build_logs/patch/os_info.csv' INTO TABLE temp_sprnp1 FIELDS TERMINATED BY ',' (Hostname, OS_version, kernel )"     

mysql --user=root --password='Unix_22!' --host=10.124.30.195   -e " use syspatchdb; LOAD DATA LOCAL INFILE '/ansible/CMI/SPRINT/non-prod/build_logs/patch/patchlog.csv' INTO TABLE temp_sprnp2 FIELDS TERMINATED BY ',' (Hostname, patch_status, patch_remark,patch_date)"     

mysql --user=root --password='Unix_22!' --host=10.124.30.195   -e " use syspatchdb; UPDATE SPR_NONPROD INNER JOIN temp_sprnp1 ON temp_sprnp1.Hostname = SPR_NONPROD.hostname SET SPR_NONPROD.os_version = temp_sprnp1.OS_version, SPR_NONPROD.kernel = temp_sprnp1.kernel "    

mysql --user=root --password='Unix_22!' --host=10.124.30.195   -e " use syspatchdb; UPDATE SPR_NONPROD INNER JOIN temp_sprnp2 ON temp_sprnp2.Hostname = SPR_NONPROD.hostname SET SPR_NONPROD.patch_status = temp_sprnp2.patch_status, SPR_NONPROD.patch_remark = temp_sprnp2.patch_remark, SPR_NONPROD.patch_date = temp_sprnp2.patch_date "    
 
mysql --user=root --password='Unix_22!' --host=10.124.30.195   -e " use syspatchdb; drop table temp_sprnp1 "     
mysql --user=root --password='Unix_22!' --host=10.124.30.195   -e " use syspatchdb; drop table temp_sprnp2 "     

> /ansible/CMI/SPRINT/non-prod/build_logs/patch/patchlog.csv 
> /ansible/CMI/SPRINT/non-prod/build_logs/patch/os_info.csv 
echo "Database Updated after OS Prechecks on `date | cut -d " " -f1,2,4,7` time `date | cut -d " " -f5,6`" >> /ansible/CMI/SPRINT/non-prod/build_logs/patch/dbupdatelogs.csv

