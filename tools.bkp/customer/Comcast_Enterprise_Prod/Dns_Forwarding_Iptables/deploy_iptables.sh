#!/bin/bash
###############################################################################################
# Description: Script to distribute the iptables script and make sure that all hosts are 
#              having  the same entry 
#
# Created by Jewsco on 5/12/2017
#
###############################################################################################
AnsiblePlaybook=/usr/bin/ansible-playbook
HostsGroup="hosts_needs_iptables"
IptablesDir=/sysadmin/tools/customer/Comcast_Enterprise_Prod/Dns_Forwarding_Iptables 
IptableScript=${IptablesDir}/iptables_forward_realIP_NATedIP.sh
IptablesPlaybook=${IptablesDir}/iptables.yml
InvFile=${IptablesDir}/hosts.ini



clear
echo
echo "WARNING: 
      Before you continue, make sure that you can SSH as ctsadmin to the target servers.
      without supplying a password."
echo 
echo  "     Verify: $ ssh ctsadmin@<target_server> uptime"
echo
echo -n "Please Hit ENTER to continue or Ctrl+C to cancel "
read

if [ ! -f $IptablesPlaybook ]; then
   echo
   echo "Missing $IptablesPlaybook, exiting.."
   exit

fi

if [ ! -f $InvFile ]; then 
   echo
   echo "Missing $InvFile, exiting.."
   exit
   
fi

if [ ! -f $IptableScript ]; then 
   echo
   echo "Missing $IptableScript, exiting.."
   exit
   
fi

$AnsiblePlaybook -u ctsadmin -i $InvFile -l $HostsGroup $IptablesPlaybook

