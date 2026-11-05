#!/bin/sh
DIR=$(pwd)

docker run -t -i --name kphis-pacs-agent -p 8888:8888 --restart=always \
    -v ${DIR}/volume:/volume \
    --init kphis-pacs-agent
