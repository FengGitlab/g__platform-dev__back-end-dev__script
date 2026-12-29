#!/bin/bash

# params
from=16
to=17
# type: main, jf, test
type="test"
username="root"
password="REDACTED_CREDENTIAL"Huawei@123
port=22
timeout=3

for ((i=$from; i<=$to; i++))
do
    # kill command
    cmd1="ps -aux | grep $type/scheduler_servant | awk '{print \$2}' | xargs kill -15"

    # run command
    # cmd2="nohup java -jar /mnt/ground_system/scheduler/$type/scheduler_servant.jar --spring.profiles.active=$type  --logback.loghome=/mnt/ground_system/scheduler/$type/servant$i  --logback.logprefix=servant.$i >/dev/null 2>&1 & "

    # host
    host="172.10.13.$i"

    # run by sshpass
    `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd1`


    # `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd2`
done

    sleep 5

for ((i=$from; i<=$to; i++))
do
    # kill command
    # cmd1="ps -aux | grep $type/scheduler_servant | awk '{print \$2}' | xargs kill -15"

    # run command
    cmd2="nohup java -jar /mnt/ground_system/scheduler/$type/scheduler_servant.jar --spring.profiles.active=$type  --logback.loghome=/mnt/ground_system/scheduler/$type/servant$i  --logback.logprefix=servant.$i >/dev/null 2>&1 & "

    # host
    host="172.10.13.$i"

    # run by sshpass
    # `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd1`



    `sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd2`
done
