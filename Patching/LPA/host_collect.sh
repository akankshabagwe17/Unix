#!/bin/bash

> /ansible/CMI/SPRINT/non-prod/build_logs/patch/host_patch
if [ $# -lt 1 ]; then
   echo "Syntax errror, exiting!"
   echo
   echo "Usage: $0 <target_server1> [target_server2] [target_server3]"
   echo
   exit 1
fi

InventoryFile=/ansible/CMI/SPRINT/non-prod/build_logs/patch/host_patch
Args=("$@")
Parameters=${#Args[@]}

for (( i=0;i<$Parameters;i++)); do
    echo ${Args[${i}]} >> $InventoryFile
done

