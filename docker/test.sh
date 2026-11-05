#!/bin/sh
DIR=$(pwd)

docker run -i -t -p 8888:8888 --rm \
    -v ${DIR}/volume:/volume \
    --init kphis-pacs-agent
