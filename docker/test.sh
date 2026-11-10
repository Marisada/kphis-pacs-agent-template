#!/bin/sh
DIR=$(pwd)

docker run -i -t -p 8888:8888 --rm \
    --network=paperless-net --ip 172.18.0.4 \
    -v ${DIR}/volume:/volume \
    --init kphis-pacs-agent
