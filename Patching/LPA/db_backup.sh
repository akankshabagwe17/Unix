#!/bin/sh

export d=`date "+%Y_%m_%d"`

echo "create table patchdata_$d like patchdata; insert patchdata_$d select * from patchdata;" > /tmp/res

mysql -u root -h gsspocweb -D gsspocpatch -e "source /tmp/res"
