#!/bin/sh

mysql --user=root --host=gsspocweb << EOF > /ansible/DEMO/build_logs/patch/patch_servers.csv
use gsspocpatch;
select Hostname from patchdata where Precheck_Status = "Pending" AND Precheck_Remark = "Pending" AND CRQ_Number = $CRQ_Number;
EOF

> /ansible/DEMO/build_logs/patch/patchlog.csv

tail -n +2 /ansible/DEMO/build_logs/patch/patch_servers.csv |tr ' ' '\n' > /ansible/DEMO/build_logs/patch/host_$BUILD_DISPLAY_NAME

mysql --user=root --host=10.124.30.195 -e 'use syspatchdb; select Hostname from patchinfo where Precheck_Status = '\''Pending'\'' AND Precheck_Remark = '\''Pending'\'' AND Patch_status = '\''Pending'\'' AND CRQ_number = '\''CRQ000000238389'\'' AND project = '\''USCC'\'';'
