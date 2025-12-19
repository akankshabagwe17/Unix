####### CALCULATION #######
##Kernel tuning: shared memory

## Shared memory – no core file generation
##   Obtain the total memory from the system

   mem=$(free|grep Mem|awk '{print$2}')  

## Convert the value of $mem to bytes

   totmem=$(echo "$mem*1024"|bc)
 
## Get the Hugepagesize from /proc/meminfo

   huge=$(grep Hugepagesize /proc/meminfo|awk '{print $2}')       

## Calculate what 75% of the total memory on the system for SHMMAX

   max=$(echo "$totmem*75/100"|bc)       

## Divide the SHMMAX value by the Hugepagesize to get SHMALL

   all=$(echo "$max/$huge"|bc)       

## Set the SHMMAX value in the /etc/sysctl.conf file

   echo "kernel.shmmax = $max" 

## Set the SHMALL value in the /etc/sysctl.conf file

   echo "kernel.shmall = $all" 

