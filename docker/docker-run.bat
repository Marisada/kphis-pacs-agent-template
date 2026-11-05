@echo off
set project_path=%cd%

docker run -t -i --name kphis-pacs-agent -p 8888:8888 --restart=always ^
-v %project_path%/volume:/volume ^
--init kphis-pacs-agent
