#!/bin/bash

username="root"
password="REDACTED_CREDENTIAL"Huawei@123
port="22"
timeout=3

for ((i=6; i<=17; i++))
do
    cmd9="mount -a"
    host="172.10.13.$i"
    
# run by sshpass
    `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd9`
done

