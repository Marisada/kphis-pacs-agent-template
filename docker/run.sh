#!/bin/sh
DIR=$(pwd)

docker run -d --name kphis-pacs-agent -p 8888:8888 --restart=always \
    -v ${DIR}/volume:/volume \
    --init kphis-pacs-agent
