#!/bin/bash

username="root"
password="REDACTED_CREDENTIAL"Huawei@123
port="22"
timeout=3

for ((i=4; i<=4; i++))
do
    # cmd1="rpm -ivh /mnt/ground_system/autogen-libopts-5.18-5.el7.x86_64.rpm"
    # cmd2="rpm -ivh /mnt/ground_system/ntpdate-4.2.6p5-22.el7.centos.x86_64.rpm"
    # cmd3="rpm -ivh /mnt/ground_system/ntp-4.2.6p5-22.el7.centos.x86_64.rpm"
    cmd4="rpm -ivh /mnt/ground_system/chrony-2.1.1-1.el7.centos.x86_64.rpm"

    cmd5="rm -f  /etc/chrony.conf"

    cmd6="cp  /mnt/ground_system/chrony.conf /etc/"

    cmd7="chmod 644 /etc/chrony.conf"
    cmd8="timedatectl set-ntp true"

    cmd9="systemctl restart chronyd | systemctl enable chronyd "

    host="172.10.13.$i"
    
# run by sshpass
    # `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd1`
    # `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd2`
    # `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd3`
    `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd4`
    `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd5`
    `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd6`
    `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd7`
    `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd8`
    `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd9`
done

