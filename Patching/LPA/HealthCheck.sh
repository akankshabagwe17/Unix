#!/bin/bash
host=`hostname`
uptime=`uptime |awk '{print $3$4}'`
uptime1=`sed -e 's/,//' <<<$uptime`
os=`cat /etc/os-release |grep ID |grep -v \_ | cut -d '=' -f 2`
os1=`sed -e 's/^"//' -e 's/"$//' <<<$os`
#version=`cat /etc/os-release |grep VERSION |grep -v \_ |cut -d '=' -f2|cut -d ' ' -f1`
version=`cat /etc/redhat-release |awk '{print $7}'`
#version1=`sed -e 's/"//' <<<$version`
kernel=`uname -r`
IP=`hostname -I`
ntp_enable=`timedatectl status |grep enabled`
ntp_status=`timedatectl status |grep synchronized`
dns=`cat /etc/resolv.conf | sed '1 d' | awk '{print $2}'`
ethlink=`dmesg |grep eth |cut -d ":" -f4 `
gateway=`/usr/sbin/ip r |head -1 |awk '{print $2 " " $3 " "  $5}'`
runlevel=`who -r |awk '{print $1 " " $2}'`
ssh=`systemctl status sshd |grep Active |awk '{print $2 $3}'`

(echo $host; echo $IP; echo $gateway; echo $ethlink; echo $uptime1; echo $ssh; echo $runlevel; echo $os1; echo $version; echo $kernel; echo $ntp_enable; echo $ntp_status)|tr '\n' ','
echo
