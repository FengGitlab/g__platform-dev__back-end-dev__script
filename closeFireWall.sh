#!/bin/bash

username="root"
password="REDACTED_CREDENTIAL"Huawei@123
port="22"
timeout=3

for ((i=21; i<=44; i++))
do
    cmd1="systemctl stop firewalld & systemctl disable firewalld"
    host="172.10.13.$i"
    `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd1`
done

