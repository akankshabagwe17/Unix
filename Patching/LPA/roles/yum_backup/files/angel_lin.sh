#!/usr/bin/ksh
DT=`date '+%m%d%y_%H%M'`
dt=`date|awk '{print $2$3"09"}'`
echo "\tCreating directory at /var/crash/tmp"
mkdir -p /var/crash/tmp/$DT
cd /var/crash/tmp/$DT
/bin/netstat -i >  /var/crash/tmp/$DT/netstati.$DT
/bin/netstat -rnv >  /var/crash/tmp/$DT/netstatrnv.$DT
/bin/netstat -rn >  /var/crash/tmp/$DT/netstatrn.$DT
/sbin/ifconfig -a > /var/crash/tmp/$DT/ifconfiga.$DT
/bin/rpm -qa > /var/crash/tmp/$DT/rpmqa.$DT
/usr/sbin/dmidecode > /var/crash/tmp/$DT/dmidecode.$DT
/sbin/multipath -ll > /var/crash/tmp/$DT/multipath.$DT
/usr/bin/systool -v -c fc_host > /var/crash/tmp/$DT/systoolhba.$DT
/usr/bin/systool -v -c scsi_tape  > /var/crash/tmp/$DT/systooltape.$DT
/usr/bin/systool -v -c scsi_disk > /var/crash/tmp/$DT/systooldisk.$DT
/usr/sbin/clustat > /var/crash/tmp/$DT/clusterinfo.$DT
/usr/sbin/clustat -l > /var/crash/tmp/$DT/clusterinfo1.$DT
/sbin/vgdisplay -v > /var/crash/tmp/$DT/vgdisplat.out.$DT
/sbin/sysctl -a > /var/crash/tmp/$DT/sysctl_a.$DT
/usr/bin/free -m > /var/crash/tmp/$DT/free_m.$DT
uname -a > /var/crash/tmp/$DT/uname_a.$DT
/usr/bin/sudo cp /boot/initramfs-$(uname -r).img /boot/initramfs-$(uname -r).img.$(date +%m-%d-%H%M%S).bak
usr/bin/sudo /bin/netstat  -anpl  >  /var/crash/tmp/$DT/netstatanpl.out
cat /etc/resolv.conf  > /var/crash/tmp/$DT/resolv.conf.out
/usr/bin/sudo /usr/bin/chronyc sources > /var/crash/tmp/$DT/chronyc.out
/usr/sbin/ntpq  -p > /var/crash/tmp/$DT/ntpout.out
cat /proc/cpuinfo > /var/crash/tmp/$DT/cpuinfo.$DT
cat /proc/meminfo >  /var/crash/tmp/$DT/meminfo.$DT
cat /proc/net/bonding/bond* > /var/crash/tmp/$DT/proc_net_bonding_bond_all.$DT
/sbin/multipath -v4 -ll > /var/crash/tmp/$DT/multipath_-v4_-ll.txt.$DT 2>&1
/sbin/dmsetup info >  /var/crash/tmp/$DT/dmsetup_info.txt.$DT
/usr/bin/sudo /usr/sbin/iptables  -L >  /var/crash/tmp/$DT/iptables.list.out
/usr/bin/sudo /usr/bin/tar -cvf /var/crash/tmp/$DT/mail.tar   /etc/mail
( echo lspci ; /sbin/lspci ; echo /sbin/lspci -nvv ; /sbin/lspci -nvv ; echo /sbin/lspci -tv ; /sbin/lspci -tv) > /var/crash/tmp/$DT/lspci.txt.$DT
cp -rp /etc/modprobe.conf /var/crash/tmp/$DT/modprobe.conf.$DT
cp -rp /boot/grub/grub.conf /var/crash/tmp/$DT/grub.conf.$DT
cp -rp /etc/sysctl.conf /var/crash/tmp/$DT/sysctl.conf.$DT
cp -rp /etc/passwd /var/crash/tmp/$DT/passwd.$DT
cp -rp /etc/shadow /var/crash/tmp/$DT/shadow.$DT
cp -rp /etc/cluster/cluster.conf /var/crash/tmp/$DT/cluster.conf.$DT
cp -rp /etc/security/limits.conf /var/crash/tmp/$DT/limits.conf.$DT
cp -rp /etc/security/limits.d/90-nproc.conf /var/crash/tmp/$DT/90-nproc.conf.$DT
cp -rp /etc/mail/sendmail.cf /var/crash/tmp/$DT/sendmail.cf.$DT
cp -rp /etc/mail/submit.cf /var/crash/tmp/$DT/submit.cf.$DT
ps -ef > /var/crash/tmp/$DT/ps.out.$DT
ps -ef | grep -i pmon > /var/crash/tmp/$DT/ps.pmonDB.out
cp -rp /etc/sysctl.conf  /var/crash/tmp/$DT/sysctl.conf.bkp.$DT
df -Pkh  > /var/crash/tmp/$DT/DFKH.out.$DT
cp -rp /etc/fstab /var/crash/tmp/$DT/fstab.bkp.$DT
cat /etc/redhat-release >  /var/crash/tmp/$DT/RedhatRele.txt.$DT
cat /etc/rc.local >  /var/crash/tmp/$DT/rc.local.$DT
uname -a  >  /var/crash/tmp/$DT/UNAME.$DT
/sbin/ip addr list >  /var/crash/tmp/$DT/IPADDRLIST.out.$DT
cd /var/crash/tmp;tar  cvf /var/crash/`hostname`.angel.tar *
