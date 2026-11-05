#!/bin/bash

set -e

function cleaning {
    rm -rf docker/volume
    rm -f docker/kphis-pacs-agent.tar
}

# for color echo
GOLD='\033[0;93m'
NC='\033[0m' # No Color

# clear
cleaning
rm -f docker/kphis-pacs-agent.tar.gz

# copy associated files
echo -e "\\n${GOLD}Copy associated files..${NC}"

echo -e "copy volume/config to docker directory"
mkdir -p docker/volume/config && cp -r volume/config docker/volume/ >/dev/null
mkdir -p docker/volume/logs
mkdir -p docker/volume/images

# docker build
echo -e "\\n${GOLD}Build docker image..${NC}"
docker build -t kphis-pacs-agent .

# docker save
echo -e "\\n${GOLD}Save docker image..${NC}"
docker save kphis-pacs-agent > docker/kphis-pacs-agent.tar

# create tar ball
echo -e "\\n${GOLD}Create tar ball..${NC}"
tar -czf kphis-pacs-agent.tar.gz docker
mv kphis-pacs-agent.tar.gz docker/

# clear
cleaning

if [ -e "docker/kphis-pacs-agent.tar.gz" ]; then
    echo -e "\\n${GOLD}docker/kphis-pacs-agent.tar.gz${NC} created."
fi

duration=$SECONDS
echo "$((duration / 60)) minutes and $((duration % 60)) seconds elapsed."
