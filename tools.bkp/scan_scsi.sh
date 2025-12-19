#!/usr/bin/ksh
################################################################################
# Script to manually scan newly presented LUN
# 
# Created on August 10, 2009 by Jewsco
#
# Updates: 
#          Dec 1,  2010 - Remove the issue_lip, not recommended by Redhat
#          May 11, 2011 - Added back the LIP reset as an option, -h for option
#          Dec 19, 2011 - Added VMWare/RHEV support 
#
###############################################################################
DmiDecode=/usr/sbin/dmidecode
DmiQuery=system-product-name
Usage() {
  echo 
  echo "Usage is: $0 [-f]"
  echo
  echo "Where -f means force scan or issue a LIP reset. This method is not "
  echo "recommended or must be done while the I/O is in paused. This will cause"
  echo "delays due to I/O timeouts, and devices may be removed unexpectedly."
  echo 
}

if [[ "$1" = -h ]]; then 
    Usage
    exit
fi
Force=$1

Vendor=$($DmiDecode -s $DmiQuery | awk '{print $1}')

if [[ "$Vendor" = *VMware* ]]; then

   if [ -f /sys/class/scsi_host/host0/scan ]; then

      echo "Scanning virtual disks..please wait.."
      echo "- - -" > /sys/class/scsi_host/host0/scan
      sleep 5
      echo "Done scanning virtual disks.."
      exit

   else

      echo "VM Controller not found.."
      echo "Exiting."
      exit
   fi

fi

if [[ "$Vendor" = *RHEV* ]]; then

   if [ -f /sys/class/scsi_host/host0/scan ]; then

      echo "Scanning virtual disks..please wait.."
      echo "- - -" > /sys/class/scsi_host/host0/scan
      sleep 5
      echo "Done scanning virtual disks.."
      exit

   else

      echo "VM Controller not found.."
      echo "Exiting."
      exit
   fi

fi


FcHosts=$(ls /sys/class/fc_host 2> /dev/null)

if [ $? -eq 0 ]; then

  for FcHost in $FcHosts; do

   echo "Scanning devices on $FcHost....";sleep 1
   
   if [[ "$Force" = *-f* ]]; then

    	if [ ! -e /sys/class/fc_host/$FcHost/issue_lip ]; then
      	    echo
     	    echo "Device:[/sys/class/fc_host/$FcHost/issue_lip] could not be found." 
     	    echo "Exiting.."
            exit 1
        fi
        echo "1" > /sys/class/fc_host/$FcHost/issue_lip

   else

        if [ ! -e /sys/class/scsi_host/$FcHost/scan ]; then
            echo 
            echo "Device:[/sys/class/scsi_host/$FcHost/scan] could not be found."
            echo "Exiting.."
            exit 1
        fi
        echo "- - -" > /sys/class/scsi_host/$FcHost/scan

   fi

  done

else
  echo "/sys/class/fc_host not found.."
  echo "Exiting.."
  exit

fi
