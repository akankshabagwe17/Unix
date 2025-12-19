#!/bin/sh -xv
mysql -u root -p'Unix_22!' --host=10.124.30.195   -e "use syspatchdb; select hostname from SPR_NONPROD where precheck_status = 'Completed' AND precheck_remark = 'Package' AND patch_status = 'Pending' AND CRQ_number = '$CRQ' " > /ansible/CMI/SPRINT/non-prod/build_logs/patch/patch_servers.csv

> /ansible/CMI/SPRINT/non-prod/build_logs/patch/patchlog.csv

tail -n +2 /ansible/CMI/SPRINT/non-prod/build_logs/patch/patch_servers.csv |tr ' ' '\n' > /ansible/CMI/SPRINT/non-prod/build_logs/patch/host_$BUILD_DISPLAY_NAME
