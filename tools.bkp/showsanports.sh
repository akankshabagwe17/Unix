#!/usr/bin/ksh
################################################################################
# Description: Script to show HBA SW SAN ports
#
# Created on 22Nov2011 by Jewsco
#
# Update On: April 25, 2012 - Jewsco added the -disk option to get the disks as well
#            August 25, 2014 - fixed the issuw where some disk and hba greater than 10 doesn't show up
#
# Usage(1): 
#
# $ ./showsanports.sh 
# 
# Output:
# 
#  HBA      TargetHbtl           HBA-WWP                    SP-WWP                    Strg-WWN
# ---------------------------------------------------------------------------------------------------------
# host5     target5:0:0        0x2100001b329a529c        0x50060160bb2017ca        0x500601633b2417ca
# host5     target5:0:1        0x2100001b329a529c        0x50060160bb2017ca        0x5006016c3b2417ca
# host7     target7:0:0        0x21000024ff21b0e6        0x50060160bb2017ca        0x5006016b3b2017ca
# host7     target7:0:1        0x21000024ff21b0e6        0x50060160bb2017ca        0x500601643b2017ca
#
#
# Usage(2): 
#
# ./showsanports.sh -disk comtrans_sys3
#
#  Disk           SubPath    HBA      TargetHbtl           HBA-WWP                    SP-WWP                 Strg-WWN
# -------------------------------------------------------------------------------------------------------------------------
# comtrans_sys3      sdcl   host2     target2:0:0      0x10000000c9e76320    0x50060160bb2017ca    0x500601613b2017ca
# comtrans_sys3      sddw   host4     target4:0:0      0x10000000c9e763ca    0x50060160bb2017ca    0x500601673b2017ca
# comtrans_sys3      sdiw   host4     target4:0:1      0x10000000c9e763ca    0x50060160bb2017ca    0x500601693b2017ca
# comtrans_sys3      sdjs   host2     target2:0:1      0x10000000c9e76320    0x50060160bb2017ca    0x5006016f3b2017ca
#
#
# Usage(3): 
# ./showsanports.sh -disk -all
# This will take some time..please wait...
#
#  Disk           SubPath    HBA      TargetHbtl           HBA-WWP                    SP-WWP                 Strg-WWN
# -------------------------------------------------------------------------------------------------------------------------
# cmil2101_local1    sdes   host2     target2:0:0      0x10000000c9e76320    0x50060160bb2017ca    0x500601613b2017ca
# cmil2101_local1    sdey   host4     target4:0:0      0x10000000c9e763ca    0x50060160bb2017ca    0x500601673b2017ca
# cmil2101_local1    sdkc   host4     target4:0:1      0x10000000c9e763ca    0x50060160bb2017ca    0x500601693b2017ca
# cmil2101_local1    sdkv   host2     target2:0:1      0x10000000c9e76320    0x50060160bb2017ca    0x5006016f3b2017ca
# cmil2101_local2    sdam   host2     target2:0:0      0x10000000c9e76320    0x50060160bb2017ca    0x500601613b2017ca
# cmil2101_local2    sdct   host4     target4:0:0      0x10000000c9e763ca    0x50060160bb2017ca    0x500601673b2017ca
# cmil2101_local2    sdhm   host2     target2:0:1      0x10000000c9e76320    0x50060160bb2017ca    0x5006016f3b2017ca
# cmil2101_local2    sdid   host4     target4:0:1      0x10000000c9e763ca    0x50060160bb2017ca    0x500601693b2017ca
# cmil2101_local3    sdao   host4     target4:0:0      0x10000000c9e763ca    0x50060160bb2017ca    0x500601673b2017ca
# cmil2101_local3    sdb    host2     target2:0:0      0x10000000c9e76320    0x50060160bb2017ca    0x500601613b2017ca
# cmil2101_local3    sdfa   host2     target2:0:1      0x10000000c9e76320    0x50060160bb2017ca    0x5006016f3b2017ca
# cmil2101_local3    sdfc   host4     target4:0:1      0x10000000c9e763ca    0x50060160bb2017ca    0x500601693b2017ca
# cmil2101_swap1     sdeg   host2     target2:0:0      0x10000000c9e76320    0x50060160bb2017ca    0x500601613b2017ca
# cmil2101_swap1     sdev   host4     target4:0:0      0x10000000c9e763ca    0x50060160bb2017ca    0x500601673b2017ca
# cmil2101_swap1     sdjy   host4     target4:0:1      0x10000000c9e763ca    0x50060160bb2017ca    0x500601693b2017ca
# cmil2101_swap1     sdkt   host2     target2:0:1      0x10000000c9e76320    0x50060160bb2017ca    0x5006016f3b2017ca
#
##############################################################################
SysTool=/usr/bin/systool
HostParm=fc_host
TransParm=fc_transport
Verbose="-v"
FcHostOut=/tmp/fchostout.$$
FcTransOut=/tmp/fctransout.$$
MultipathOut=/tmp/multipath.out.$$
SortedDisks=/tmp/sortedpath.out.$$
StdOut=/tmp/stdout.$$
Sudo=/usr/bin/sudo
Multipath=/sbin/multipath

$SysTool -c $HostParm	$Verbose > $FcHostOut
$SysTool -c $TransParm	$Verbose > $FcTransOut
$Sudo $Multipath -ll > $MultipathOut

if [ "`wc -l $FcTransOut | awk '{print $1}'`" -lt 7 ]; then
   echo 
   echo "It appears that Ports may not be zoned yet. Getting WWID of HBA anyway.."
   echo
   for Hba in /sys/class/fc_host/host*
   do
      Base=$(basename $Hba)
      echo "HBA[$Base] - $Hba - WWID[`cat $Hba/port_name`]"
   done
   echo
   echo "Exiting.."
   exit
fi

set -A HostBusArray
while read fchostinfo; do

   if [[ "$fchostinfo" = *Class*Device*path*=* ]]; then
        HostBus=$(basename `echo $fchostinfo | awk -F\" '{print $2}'`) 
        HostNum=$(echo $HostBus | sed -e 's/host//g')
        continue

   elif [[ "$fchostinfo" = *Class*Device*=*  ]]; then
        continue

   elif [[ "$fchostinfo" = *port_name* ]]; then
        LocalPort=$(echo $fchostinfo | awk -F\" '{print $2}')

        ## Debug
        ## echo "$HostNum -- HostBus:[$HostBus] LocalPort:[$LocalPort]" 

        HostBusArray[$HostNum]=$LocalPort
 	continue
   fi
  
done  < $FcHostOut

while read transinfo; do
 

   if [[ "$transinfo" = *node_name* ]]; then
        StrgWwn=$(echo $transinfo | awk -F\" '{print $2}')       
        continue 

   elif [[ "$transinfo" = *port_name* ]]; then
	StrgSPWwn=$(echo $transinfo | awk -F\" '{print $2}')
	continue

   elif [[ "$transinfo" = Device*path* ]]; then
        TargetDev=$(echo $transinfo | awk -F\" -v host="host[0-9]+/" '{print substr($2,match($2,host),RLENGTH-1)}')
        TargetHbtl=$(echo $transinfo |  awk -F\" -v target="target[0-9]+:[0-9]+:[0-9]+" '{print substr($2,match($2,target),RLENGTH)}')
        TargetNum=$(echo $TargetDev | sed -e 's/host//g')

        ## Debug
        ## echo "TargetDev:[$TargetDev] LocalPort:[${HostBusArray[$TargetNum]}] StrgWwn:[$StrgWwn] StrgSPWwn:[$StrgSPWwn]"

        typeset -L9 TargetDev 
        typeset -L15 TargetHbtl
        typeset -L21 HostBusArray
        typeset -L21 StrgWwn
        typeset -L21 StrgSPWwn
        echo "$TargetDev $TargetHbtl  ${HostBusArray[$TargetNum]} $StrgWwn $StrgSPWwn" >> $StdOut
        continue
        unset TargetDev HostBusArray StrgWwn StrgSPWwn
   fi
 
done < $FcTransOut


if [[ "[$1]" = '[-disk]' ]] && [[ "[$2]" = '[-all]' ]]; then

  echo
  echo " Disk                       SubPath    HBA      TargetHbtl           HBA-WWP                    SP-WWP		   Strg-WWN  "
  echo "---------------------------------------------------------------------------------------------------------------------------------"

  while read PathDetails; do

     if [[ "$PathDetails" = *\(*\)*  ]]; then
         DiskPath=$(echo $PathDetails | awk '{print $1}')
         continue

     elif [[ "$PathDetails" = *[0-9]:[0-9]* ]]; then
         DevPath=$(echo $PathDetails | awk '{print $2}' | cut -d\: -f1-3)
         SubPath=$(echo $PathDetails | awk '{print $3}')
         Match=$(grep -w target$DevPath $StdOut)
         Disk=$DiskPath
         typeset -L30 Disk
         SubDisk=$SubPath
         typeset -L6 SubDisk
         echo "$Disk $SubDisk $Match"
         continue
     else
         continue
     fi

  done < $MultipathOut

elif [[ "[$1]" = '[-disk]' ]]; then

    if [ ! -h /dev/mpath/$2 ]; then
       echo
       echo "Disk path /dev/mpath/$2 doesn not exist..Exiting!"
       echo
       exit
    fi

    echo "This will take some time..please wait..."

    $Sudo $Multipath -ll $2  | while read PathDetails; do

    if [[ "$PathDetails" = *[0-9]:[0-9]* ]]; then
         DevPath=$(echo $PathDetails | awk '{print $2}' | cut -d\: -f1-3)
         SubPath=$(echo $PathDetails | awk '{print $3}')
         Match=$(grep -w target$DevPath $StdOut) 
         Disk=$2
         typeset -L30 Disk
         SubDisk=$SubPath 
         typeset -L6 SubDisk
         echo "$Disk $SubDisk $Match" >> $SortedDisks
    else
         continue
    fi

   done

   echo
   echo " Disk                       SubPath    HBA      TargetHbtl           HBA-WWP                    SP-WWP		   Strg-WWN  "
   echo "-------------------------------------------------------------------------------------------------------------------------------"
   sort $SortedDisks | uniq
   echo

else

   echo
   echo " HBA      TargetHbtl           HBA-WWP                    SP-WWP		    Strg-WWN      "
   echo "---------------------------------------------------------------------------------------------------------"
   sort $StdOut | uniq
   echo

fi

[ -f $FcHostOut  ] && rm $FcHostOut
[ -f $FcTransOut ] && rm $FcTransOut
