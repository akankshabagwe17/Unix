#!/bin/sh -xv


#mysql -u root -p'Unix_22!' --host=10.124.30.195 << EOF > /ansible/CMI/SB/non-prod/build_logs/patch/patch_servers.csv
#use syspatchdb;
#select hostname from SB/non-prod where  CRQ_number= $CRQ;
#EOF

mysql --user=root --password='Unix_22!' --host=10.124.30.195   -e " use syspatchdb; select hostname from SB_NONPROD where precheck_status = 'Pending' AND precheck_remark = 'Pending' AND patch_status = 'Pending' AND CRQ_number=$CRQ " > /ansible/CMI/SB/non-prod/build_logs/precheck/precheck_servers.csv

> /ansible/CMI/SB/non-prod/build_logs/patch/patchlog.csv

tail -n +2 /ansible/CMI/SB/non-prod/build_logs/patch/patch_servers.csv |tr ' ' '\n' > /ansible/CMI/SB/non-prod/build_logs/patch/host_$BUILD_DISPLAY_NAME
