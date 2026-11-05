#!/bin/bash

set -e

echo "Update files.."
tar -xzf kphis-pacs-agent.tar.gz -C .
chown -R dockeruser:dockergrp docker
rm -f kphis-pacs-agent/kphis-pacs-agent.tar
mv docker/kphis-pacs-agent.tar kphis-pacs-agent/

cd kphis-pacs-agent
echo -n "Stop docker container.. "
docker stop kphis-pacs-agent
echo -n "Remove docker container.. "
docker rm kphis-pacs-agent
echo -n "Remove docker image.. "
docker image rm kphis-pacs-agent
docker load -i kphis-pacs-agent.tar
echo -n "Run.. "
./run.sh

cd ..

echo
echo "Please check with 'docker logs kphis-pacs-agent'"
echo "If OK, please remove 'docker' folder and 'kphis-pacs-agent.tar.gz'"