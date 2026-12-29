#!/bin/bash

# params
host="172.10.13.4"
# type: main, jf, test
type="jf"
username="root"
password="REDACTED_CREDENTIAL"Huawei@123
port="22"
timeout=3

# kill command
cmd1="ps -aux | grep $type/scheduler_master | awk '{print \$2}' | xargs kill"

# run command
cmd2="nohup java -jar /mnt/ground_system/scheduler/$type/scheduler_master.jar --spring.profiles.active=$type --logback.loghome=/mnt/ground_system/scheduler/$type/master --logback.logprefix=master  --spring.jpa.hibernate.ddl-auto=update >/dev/null  2>&1 &"

# run by sshpass
`sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd1`
`sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd2`
