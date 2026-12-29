#!/bin/bash

# params
from=21
to=44
# type: main, jf, test
type="main"
username="root"
password="REDACTED_CREDENTIAL"Huawei@123
port="22"
timeout=3

for ((i=$from; i<=$to; i++))
do
    # kill command
    cmd1="ps -aux | grep scheduler_servant | awk '{print \$2}' | xargs kill -15"

    # host
    host="172.10.13.$i"

    # run by sshpass
    `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd1`
done
