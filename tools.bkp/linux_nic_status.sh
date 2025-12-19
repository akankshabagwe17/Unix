#!/usr/bin/ksh
##############################################################
# Script to list all the NIC and print the status
#
# Created on Nov 2, 2010 by Jewsco
#
############################################################## 
TmpFile=/tmp/linux_check_net.$$
CheckNet=/sbin/ethtool
IfCfgs=/etc/sysconfig/network-scripts
Base=/bin/basename


FormatLine() {
 echo $1 | cut -d":" -f2
}

PrintHeader() {
 echo 
 echo "  Device    Speed   Duplex Auto-negotiation Link detected"
 echo "----------------------------------------------------------"
}

PrintHeader
for Eth in `ls $IfCfgs/ifcfg-*`
do
   if [[ "$Eth" = *bon* ]] || [[ "$Eth" = *lo* ]]; then
      continue
   fi
   unset Spd Mode Nego Link
   typeset -L8 Iface; typeset -L8 Spd; typeset -L6 Mode; typeset -R8 Nego; typeset -L6 Link

   Iface=$($Base $Eth | cut -d"-" -f2)
   $CheckNet $Iface  > $TmpFile 2>/dev/null
   while read Line
   do
    
      if [[ "$Line" = *peed* ]]; then
          Spd=$(FormatLine "$Line")
      fi
 
      if [[ "$Line" = *plex* ]]; then
          Mode=$(FormatLine "$Line")
      fi

      if [[ "$Line" = *Auto-negot* ]]; then
          Nego=$(FormatLine "$Line")
      fi

      if [[ "$Line" = *ected* ]]; then
          Link=$(FormatLine "$Line")
          echo "   $Iface ${Spd:=-} ${Mode:=-}${Nego:=-}          ${Link:=-}"
      fi
    done  < $TmpFile
sleep .5
done
if [ -f $TmpFile ]; then
  rm $TmpFile
fi
echo;echo

