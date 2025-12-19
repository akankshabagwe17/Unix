#!/bin/bash


for i in `cat /sa/ansible/playbooks/patching/patch_hosts |grep -v all`
do
ssh $i /sa/prod/bin/linux_health_cons.sh post >> /var/www/html/linux_health.html
done

cat /sa/prod/bin/mailheader1 /var/www/html/linux_health.html |sendmail -t
> /var/www/html/linux_health.html
echo -e "Mail Sent... Please check Sections marked in Red.."

