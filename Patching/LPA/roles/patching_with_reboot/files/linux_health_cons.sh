#!/bin/bash



# Script to do healthcheck of Linux hosts after the reboot
## Usage : sh health.ksh pre , sh health.ksh post

#LOGFILE=/root/health_post
#>$LOGFILE
export PATH=$PATH:/sbin:/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin
#echo "Healthchecks for `hostname`"
echo "<br>"
echo "<h1><font color=darkpurple; size="3">Healthchecks for `hostname`</font> </h1>"
echo '<body><table border="1">'
echo " <tr><th> Checks </th> <th> Pre-Maintenance </th> <th> Post-Maintenance </th> </tr>"
echo " <tr><th colspan=3> Configuration Checks </th>  </tr>"

collectconfig() {

cat /etc/redhat-release > /root/release.pre
cat /proc/cpuinfo  > /root/cpuinfo.pre
free -g > /root/free.pre
uptime > /root/uptime.pre
uname -r > /root/uname.pre
/usr/sbin/ntpq -p > /root/ntp.pre
sysctl -a > /root/kernel.pre
/sbin/ip addre show > /root/ip.pre
/sbin/vgs 2>/dev/null| awk '{print $1}' | grep -v VG > /root/vgs.pre
df -Ph > /root/df.pre
/opt/hp/hp_fibreutils/adapter_info > /root/fibres.pre
netstat -rn | egrep -v 'routing|Destination' | sort -n > /root/route.pre
cat /etc/passwd > /root/passwd.pre
cat /etc/shadow > /root/shadow.pre
cp /boot/initramfs-$(uname -r).img /boot/initramfs-$(uname -r).bak.$(date +%m-%d-%H%M%S).img; dracut -f
}


getconfig() {

CPU=`cat /root/cpuinfo.pre | grep -i processor | wc -l`
POSTCPU=`cat /proc/cpuinfo | grep -i processor | wc -l`

if [[ $CPU -ne $POSTCPU ]]
then
#       echo " <tr><td> CPU </td> <td><font color=green> $CPU </font> </td> <td><font color=green> $POSTCPU </font> </td> </tr>"
#else
         echo " <tr><td> CPU </td> <td><font color=green> $CPU </font> </td> <td><font color=red> $POSTCPU </font> </td> </tr>"
fi

MEM=`cat /root/free.pre | grep Mem | awk '{print $2}'`
POSTMEM=`free -g  | grep Mem | awk '{print $2}'`


if [[ $MEM -ne $POSTMEM ]]
then
#        echo " <tr><td> Memory (GB)  </td> <td><font color=green> $MEM </font> </td> <td><font color=green> $POSTMEM </font> </td> </tr>"
#else
         echo " <tr><td> Memory (GB)  </td> <td><font color=green> $MEM </font> </td> <td><font color=red> $POSTMEM </font> </td> </tr>"
fi

SWAP=`cat /root/free.pre | grep Swap | awk '{print $2}' `
POSTSWAP=`free -g  | grep Swap | awk '{print $2}' `


if [[ $SWAP -ne $POSTSWAP ]]
then
#       echo " <tr><td> SWAP (GB) </td> <td><font color=green> $SWAP </font> </td> <td><font color=green> $POSTSWAP </font> </td> </tr>"
#else
        echo " <tr><td> SWAP (GB)  </td> <td><font color=green> $SWAP </font> </td> <td><font color=red $POSTSWAP </font> </td> </tr>"
fi

preupt=`cat /root/uptime.pre | awk -F "," '{print $1}'`
upt=`uptime | awk -F "," '{print $1}'`
echo " <tr><td> UPTIME </td> <td><font color=green> $preupt </font> </td> <td><font color=red> $upt </font> </td> </tr>"

preunm=`cat /root/uname.pre`
postunm=`uname -r`

if [[ $preunm != $postunm ]]
then
#       echo " <tr><td> Kernel version </td> <td><font color=green> $preunm </font> </td> <td><font color=green> $postunm </font> </td> </tr>"
#else
        echo " <tr><td> Kernel version </td> <td><font color=green> $preunm </font> </td> <td><font color=red> $postunm </font> </td> </tr>"
fi



prerel=`cat /root/release.pre | awk '{print $7}'`
postrel=`cat /etc/redhat-release | awk '{print $7}' `

echo " <tr><td> RHEL version </td> <td><font color=green> $prerel </font> </td> <td><font color=green> $postrel </font> </td> </tr>"
}


ntpck() {
echo " <tr><th colspan=3> Daemons/services Checks </th>  </tr>"
/usr/sbin/ntpq -p | grep "^*" > /dev/null
if [ $? -ne 0 ]
then
#       echo " <tr><td> NTP </td> <td><font color=green colspan="2"> Running </font> </td><td><font color=green> Running </font> </td></tr>"
#else
        echo " <tr><td> NTP </td> <td><font color=red> Not Running </font> </td> </td><td><font color=red> Not Running </font> </td></tr>"
fi

}


ipck() {

echo " <tr><th colspan=3> Networking Checks </th>  </tr>"
ippre=`cat /root/ip.pre | grep inet | grep bond | awk '{print $2, $NF}'`
ippost=`ip addre show | grep inet | grep bond | awk '{print $2, $NF}'`

if [[ "$ippre" != "$ippost" ]]
then
#       echo " <tr><td> IP Address </td> <td><font color=green> $ippre </font> </td> <td><font color=green> $ippost </font> </td> </tr>"
#else
        echo " <tr><td> IP Address </td> <td><font color=green> $ippre </font> </td> <td><font color=red> $ippost </font> </td> </tr>"
fi

}


routeck() {

routepre=`cat /root/route.pre`
netstat -rn | egrep -v 'routing|Destination' | sort -n > /root/route.post
routepost=`cat /root/route.post`

if [[ "$routepre" != "$routepost" ]]
then
#       echo " <tr><td> Routes </td> <td><font color=green> `cat /root/route.pre| awk '{print $1" "$2" "$NF}' | perl -p -i -e 's#\n#<br>#g'` </font> </td> <td><font color=green> `cat /root/route.post| awk '{print $1" "$2" "$NF}'  | perl -p -i -e 's#\n#<br>#g' ` </font> </td> </tr>"
#else

        echo " <tr><td> Routes </td> <td><font color=green> `cat /root/route.pre| awk '{print $1" "$2" "$NF}'` </font> </td> <td><font color=red> `cat /root/route.post| awk '{print $1" "$2" "$NF}'` </font> </td> </tr>"
fi
}


cronck() {

ps -ef | grep cron | grep -v grep> /dev/null
if [ $? -ne 0 ]
then
#       echo " <tr><td> Cron </td> <td><font color=green> Running </font> </td><td><font color=green> Running </font> </td> </tr>"
#else
        echo " <tr><td> Cron </td> <td><font color=red> Not Running </font> </td><td><font color=red> Not Running </font> </td> </tr>"
fi




}



dfck() {

echo '</table>'
echo '<table border="1">'
echo "<tr><th colspan=2> Missing Filesystems </th></tr>"
j=0
for i in `cat /root/df.pre | awk '{print $NF}'| grep -v -w on`
do
        cat /etc/mtab | grep "$i" 1>/dev/null 2>/dev/null
        if [[ $? -ne 0 ]]
        then
                let j=j+1
                echo "<tr><td> Missing FS </td> <td><font color=red> "$i" </font> </td></tr>"
        fi
done

if [[ $j -eq 0 ]]
then
        echo "<tr><td> No Filesystems are missing </td> </tr>"
fi

##echo '</table>'

}

kernelck() {

Exclude="dev.cdrom|usb0|kernel.vers|net.core.netdev_rss_key|kernel.rand|eth[0-9]|ens[0-99]|bond[0-9]|net.ipv6|net.netfilter|net.brid|dev.parport|\
dev.mac_|debug.kprobes|virbr0|quota|kernel.host|dev.rtc|fs.dentry-sta|fs.inode-sta|fs.binfmt_mi|kernel.hung_task|kernel.sched_domain.cpu|fs.file-nr|fs.inode-nr"
sysctl -a > /root/kernel.post
#cat /root/kernel.pre /root/kernel.post | egrep -v "$Exclude" | awk '{print $1}' |sort | uniq > /root/kernel.out
cat /root/kernel.pre | egrep -v "$Exclude" | awk '{print $1}' |sort | uniq > /root/kernel.out

echo '</table>'
echo '<table border="1">'
echo "<tr><th colspan=3>Kernel Parameter Checks </th></tr>"
echo " <tr><td> Parameter </td> <td> Pre-reboot </td> <td> Post Reboot </td> </tr>"
cat /root/kernel.out | while read line
do
        param1=`cat /root/kernel.pre| grep -w $line`
        param2=`cat /root/kernel.post| grep -w $line`
       if [ -z "$param1" ]
       then
                Parval1="N/A"
       else
                Parval1=`echo $param1 | awk -F "=" '{print $2}'`
       fi


        if [ -z "$param2" ]
        then
                Parval2="N/A"
        else
                Parval2=`echo $param2 | awk -F "=" '{print $2}'`
        fi

        if [[ "$Parval1" = "$Parval2" ]]
        then
                continue
        else
                echo " <tr><td> $line </td> <td><font color=green> $Parval1 </font> </td><td><font color=red> $Parval2 </font> </td></tr>"
        fi

done


}

vgsck() {

prevg=`cat /root/vgs.pre`
postvg=`/sbin/vgs 2>/dev/null | awk '{print $1}' | grep -v VG`
if [[ "$prevg" !=  "$postvg" ]]
then
#       echo " <tr><td> Volume Groups </td> <td><font color=green> $prevg </font> </td><td><font color=green> $postvg </font> </td></tr>"
#else
        echo " <tr><td> Volume Groups </td> <td><font color=green> $prevg </font> </td><td><font color=red> $postvg </font> </td></tr>"
fi

}



if [[ $1 = pre ]]
then
        collectconfig

elif [ "$1" == "post" ]
then
        getconfig

        ntpck
        cronck

        ipck
        routeck
        vgsck
        vcsck
        kernelck
        dfck
        echo '</table>'
        echo '</body>'
#       cat  $LOGFILE | ssh prdpxadm01 "cat >> /var/www/html/linux_health.html"
#       cat /sa/prod/bin/mailheader1 "$LOGFILE" | sendmail -t
#       echo -e "Mail Sent... Please check Sections marked in Red.. \n"

else
        echo " usage : health.sh pre / health.sh post"
fi

