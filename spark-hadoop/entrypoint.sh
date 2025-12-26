#!/bin/bash

SPARK_WORKLOAD=$1

echo "SPARK_WORKLOAD: $SPARK_WORKLOAD"

/etc/init.d/ssh start # Inicia o ssh

if [ "$SPARK_WORKLOAD" == "master" ];
then

  # formata o HDFS
  hdfs namenode -format

  # Inicializa os processos no master
  hdfs --daemon start namenode
  hdfs --daemon start secondarynamenode
  yarn --daemon start resourcemanager

  # Cria as pastas necessárias
  while ! hdfs dfs -mkdir -p /spark-logs;
  do
    echo "Falha ao criar a pasta /spark-logs no hdfs"
  done

  hdfs dfs -mkdir -p /warehouse

  notebook # inicia o jupiter notebook

elif [ "$SPARK_WORKLOAD" == "worker" ];
then

  # Inicializa processos no worker
  hdfs --daemon start datanode
  yarn --daemon start nodemanager

  tail -f /dev/null

elif [ "$SPARK_WORKLOAD" == "history" ];
then

  while ! hdfs dfs -test -d /spark-logs;
  do
    echo "spark-logs não existe ainda...criando"
    sleep 1;
  done
  echo "Exit loop"

  # Inicializa o history server
  start-history-server.sh
  start-thriftserver.sh  --driver-java-options "-Dderby.system.home=/tmp/derby"

  tail -f /dev/null
fi
