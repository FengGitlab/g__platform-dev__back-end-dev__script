#!/bin/bash

username="root"
password="REDACTED_CREDENTIAL"Huawei@123
port="22"
timeout=3

for ((i=4; i<=44; i++))
do
    # cmd1="rpm -ivh /mnt/ground_system/autogen-libopts-5.18-5.el7.x86_64.rpm"
    # cmd2="rpm -ivh /mnt/ground_system/ntpdate-4.2.6p5-22.el7.centos.x86_64.rpm"
    # cmd3="rpm -ivh /mnt/ground_system/ntp-4.2.6p5-22.el7.centos.x86_64.rpm"


    cmd9="systemctl restart chronyd | systemctl enable chronyd"

    host="172.10.13.$i"
    
# run by sshpass
    `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd9`
done

