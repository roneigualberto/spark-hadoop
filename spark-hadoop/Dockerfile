FROM python:3.11-bullseye

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      sudo \
      curl \
      vim \
      unzip \
      openjdk-11-jdk \
      build-essential \
      software-properties-common \
      ssh && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Install Jupyter and other python deps
COPY requirements.txt .
RUN pip3 install -r requirements.txt

# Add scala kernel via spylon-kernel
#RUN python3 -m spylon_kernel install

# Optional env variables
ENV SPARK_HOME=${SPARK_HOME:-"/opt/spark"}
ENV HADOOP_HOME=${HADOOP_HOME:-"/opt/hadoop"}
# PYTHONPATH=$SPARK_HOME/python:$SPARK_HOME/python/lib/py4j-0.10.9.7-src.zip:$PYTHONPATH

RUN mkdir -p ${HADOOP_HOME} && mkdir -p ${SPARK_HOME}

WORKDIR ${SPARK_HOME}


ENV SPARK_VERSION=3.5.4
ENV HADOOP_VERSION=3.4.0



# Download spark
RUN curl https://archive.apache.org/dist/spark/spark-${SPARK_VERSION}/spark-${SPARK_VERSION}-bin-hadoop3.tgz -o spark-${SPARK_VERSION}-bin-hadoop3.tgz \
 && tar xvzf spark-${SPARK_VERSION}-bin-hadoop3.tgz --directory ${SPARK_HOME} --strip-components 1 \
 && rm -rf spark-${SPARK_VERSION}-bin-hadoop3.tgz



# Download hadoop
RUN curl https://dlcdn.apache.org/hadoop/common/hadoop-${HADOOP_VERSION}/hadoop-${HADOOP_VERSION}.tar.gz -o hadoop-${HADOOP_VERSION}.tar.gz \
 && tar xvzf hadoop-${HADOOP_VERSION}.tar.gz --directory ${HADOOP_HOME} --strip-components 1 \
 && rm -rf hadoop-${HADOOP_VERSION}.tar.gz

RUN mkdir -p /home/spark-hadoop/localwarehouse /home/spark-hadoop/notebooks /home/spark-hadoop/warehouse /home/spark-hadoop/spark-events /home/spark-hadoop

COPY notebooks/ /home/spark-hadoop/notebooks

COPY pyspark-notebook /bin/notebook
COPY pyspark-notebook /bin/pyspark-notebook

RUN chmod u+x /bin/notebook && \
    chmod u+x /bin/pyspark-notebook



#RUN mkdir -p /root/.ipython/profile_default/startup
#COPY ipython/startup/00-prettytables.py /root/.ipython/profile_default/startup
#COPY ipython/startup/README /root/.ipython/profile_default/startup

COPY spark-defaults.conf /opt/spark/conf
COPY hadoop/conf/*.* "$HADOOP_HOME/etc/hadoop/"

# Variáveis de ambiente
ENV PATH="${SPARK_HOME}/sbin:/opt/spark/bin:${PATH}"
ENV PATH="${HADOOP_HOME}/sbin:${HADOOP_HOME}/bin:${PATH}"
ENV SPARK_MASTER="spark://spark-master:7077"
ENV SPARK_MASTER_HOST spark-master
ENV SPARK_MASTER_PORT 7077
ENV PYSPARK_PYTHON python
ENV HADOOP_CONF_DIR="${HADOOP_HOME}/etc/hadoop"
ENV JAVA_HOME="/usr/lib/jvm/java-11-openjdk-amd64"

# Hadoop native library 
ENV LD_LIBRARY_PATH="$HADOOP_HOME/lib/native:${LD_LIBRARY_PATH}"


# Adiciona JAVA_HOME en haddop-env.sh
RUN echo "export JAVA_HOME=${JAVA_HOME}" >> "$HADOOP_HOME/etc/hadoop/hadoop-env.sh"


# Usuário do HDFS e Yarn
ENV HDFS_NAMENODE_USER="root"
ENV HDFS_DATANODE_USER="root"
ENV HDFS_SECONDARYNAMENODE_USER="root"
ENV YARN_RESOURCEMANAGER_USER="root"
ENV YARN_NODEMANAGER_USER="root"

# Permissão nos comandos do spark
RUN chmod u+x /opt/spark/sbin/* && \
    chmod u+x /opt/spark/bin/*

# SSH para autenticação sem senha no Hadoop
RUN ssh-keygen -t rsa -P '' -f ~/.ssh/id_rsa && \
  cat ~/.ssh/id_rsa.pub >> ~/.ssh/authorized_keys && \
  chmod 600 ~/.ssh/authorized_keys

# Copia o arquivo de configuração do SSH
COPY hadoop/ssh/ssh_config ~/.ssh/config

COPY entrypoint.sh .

# Ajusta o privilégio
RUN chmod +x entrypoint.sh

ENTRYPOINT ["./entrypoint.sh"]