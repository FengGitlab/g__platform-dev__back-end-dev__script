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
cmd1="ps -aux | $type/grep scheduler_master | awk '{print \$2}' | xargs kill"

# run by sshpass
`sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $cmd1`
