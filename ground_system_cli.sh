#!/bin/bash

# params
host_prefix="172.10.13."
# type: main, jf, test
type="jf"
username="root"
password="REDACTED_CREDENTIAL"Huawei@123
port="22"
timeout=3

#主节点ip
master_ip=4

#生产节点开始ip
from=6

#生产节点结束ip
to=17

function getMasterPID() {
  MASTER_PID_CMD="ps -ef |grep  scheduler_master| grep -v 'grep' | awk '{print \$2}'  "
  pid=$(sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@${host_prefix}${master_ip} "${MASTER_PID_CMD}")
  echo "$pid"
  return 0
}

function masterCli() {
  case $1 in
  start)
    echo -n "Starting scheduler_master ... "
    MASTER_PID=$(getMasterPID)
    if [ "$MASTER_PID" != "" ]; then
      echo "scheduler_master is running!"
      exit 0
    fi
    MASTER_START_CMD="nohup java -jar \
                              /mnt/ground_system/scheduler/$type/scheduler_master.jar \
                              --spring.profiles.active=$type \
                              --logback.loghome=/mnt/ground_system/scheduler/$type/master \
                              --logback.logprefix=master >/dev/null 2>&1 &"
    master_start_status=$(sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@${host_prefix}${master_ip} "$MASTER_START_CMD")
    if [ "$master_start_status" == "" ]; then
      sleep 5
      MASTER_PID=$(getMasterPID)
      if [ "$MASTER_PID" != "" ]; then
        echo "master started. Pid is $MASTER_PID"
      else
        echo "master start did not started"
        exit 1
      fi
    else
      echo "master start fail"
      exit 1
    fi
    ;;
  stop)
    echo -n "Stopping scheduler_master ... "
    MASTER_PID=$(getMasterPID)
    if [ ! "$MASTER_PID" != "" ]; then
      echo "scheduler_master is not  running!"
      exit 0
    else
      master_stop_cmd="ps -ef |grep  scheduler_master| grep -v 'grep' | awk '{print \$2}' | xargs kill"
      master_stop_status=$(sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@${host_prefix}${master_ip} "$master_stop_cmd")
      sleep 3
      MASTER_PID=$(getMasterPID)
      if [ "$MASTER_PID" != "" ]; then
        echo "master stop fail,exit pid is $MASTER_PID"
      else
        echo "master stopped"
      fi
    fi

     exit 0
    ;;
  restart)
    shift
    "$0" -m stop "${@}"
    sleep 3
    "$0" -m start "${@}"
    ;;
  status)
    MASTER_PID=$(getMasterPID)
    if [ "$MASTER_PID" != "" ]; then
      echo "scheduler_master is running! Pid is $MASTER_PID"
    else
      echo "scheduler_master is no start "
    fi
    exit 0
    ;;

  *)
    help
    ;;
  esac
}

function getServantPID() {
  local SERVANT_PID_CMD="pgrep -f scheduler_servant"
  pid=$(sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$1 ${SERVANT_PID_CMD})
  echo "$pid"
  return 0
}

function servantCli() {
  local host="${host_prefix}${2}"
  case $1 in
  start)
    SERVANT_START_CMD="nohup java -jar /mnt/ground_system/scheduler/$type/scheduler_servant.jar \
    --spring.profiles.active=$type \
    --logback.loghome=/mnt/ground_system/scheduler/$type/servant$2  \
    --logback.logprefix=servant.$2 >/dev/null 2>&1 &"
    servant_status=$(getServantPID "${host}")
    echo "$host scheduler_servant starting ... !"
    if [ "$servant_status" != "" ]; then
      echo "$host scheduler_servant  is running! pid is $servant_status"
    else
      servant_start_status=$(sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@$host $SERVANT_START_CMD)
      if [ "$servant_start_status" == "" ]; then
        sleep 3
        servant_status=$(getServantPID "${host}")
        if [ "$servant_status" != "" ]; then
          echo "$host scheduler_servant started . Pid is $servant_status "
        else
          echo "$host scheduler_servant did not start "
        fi
      else
        echo "$host scheduler_servant start fail "
        exit 1
      fi
    fi
    ;;
  stop)
    echo "Stopping $host  scheduler_servant ...  "
    servant_status=$(getServantPID "${host}")
    if [ ! "$servant_status" != "" ]; then
      echo "$host scheduler_servant  is not running!"
    else
      servant_stop_cmd="pgrep -f scheduler_servant | xargs kill -15"
      servant_stop_status=$(sshpass -p "$password" ssh -p $port -o StrictHostKeyChecking=no -o ConnectTimeout=$timeout $username@"$host" "$servant_stop_cmd")
      if [ "$servant_stop_status" == "" ]; then
        sleep 3
        if [ ! "$servant_status" != "" ]; then
          echo "$host scheduler_servant stop fail"
        else
          echo "$host scheduler_servant stopped"
        fi
      else
        echo "$host scheduler_servant stop fail"
        #        exit 1
      fi
    fi
    ;;
  restart)
    shift
    #    执行servant 停止命令
    "$0" -s stop "${@}"
    sleep 3
    #    执行servant启动命令
    "$0" -s start "${@}"
    ;;
  status)
    servant_status=$(getServantPID "${host}")
    if [ "$servant_status" != "" ]; then
      echo "$host scheduler_servant  is running! Pid is $servant_status"
    else
      echo "$host scheduler_servant is no start "
    fi
    ;;

  *)
    help
    ;;

  esac

}

function cliA() {
  case $1 in
  -m)
    echo "cli -m case"
    masterCli "$2"
    ;;
  -s)
    case $3 in
    all)
      for ((i = from; i <= to; i++)); do
        echo "servantCli $2  $i "
        servantCli "$2" "$i"
      done
      ;;
    *)
      #      处理多个servant ip，从第三个参数开始为生产节点ip
      total=$#
      array=($*)
      for ((i = 3; i <= total; i++)); do
        echo "servantCli  $2  ${array[$i - 1]} "
        servantCli "$2" "${array[$i - 1]}"
      done
      ;;

    esac
    ;;
  *)
    help
    ;;

  esac
}

function help() {
  echo "Usage: $0 {-t|mip|from|to|password|username|h} {-m |-s } {start|stop|restart|status} {servantips| all}" >&2
  echo "      -t 机器组，可以选为main、jf " >&2
  echo "      -mip 主节点ip最后一个数，如：4 " >&2
  echo "      -from 生产节点开始ip，如：6 " >&2
  echo "      -to 生产节点结束ip，如：17 " >&2
  echo "      -password 密码 " >&2
  echo "      -username 用户名 " >&2
  echo "      -m {start|stop|restart|status} 选择主节点操作 " >&2
  echo "      -s {start|stop|restart|status} {servant num| all} 选择生产节点操作 " >&2
  echo "      -s {start|stop|restart|status} all 选择所有生产节点进行操作" >&2
  echo "      -s {start|stop|restart|status} servantips 选择指定生产节点进行操作，如：-s start 6 7 8 " >&2
  echo "      -h 帮助信息 " >&2

}

function varCase() {
  case $1 in
  -t)
    type=$2
    shift 2
    varCase "$@"
    ;;
  -mip)
    master_ip=$2
    shift 2
    varCase "$@"
    ;;
  -from)
    from=$2
    shift 2
    varCase "$@"
    ;;
  -to)
    to=$2
    shift 2
    varCase "$@"
    ;;
  -password)
    password=$2
    shift 2
    varCase "$@"
    ;;
  -username)
    username=$2
    shift 2
    varCase "$@"
    ;;
  -m | -s)
    cliA "$@"
    ;;
  -h|*)
    help
    exit
    ;;
  esac

}

#通过主方法启动
varCase "$@"
