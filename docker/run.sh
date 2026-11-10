#!/bin/sh
DIR=$(pwd)

docker run -d --name kphis-pacs-agent -p 8888:8888 --restart=always \
    --network=paperless-net --ip 172.18.0.4 \
    -v ${DIR}/volume:/volume \
    --init kphis-pacs-agent
