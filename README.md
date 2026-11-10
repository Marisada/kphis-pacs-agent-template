# Template for KPHIS PACs Agent
- Contains model, handler, router and minimal web APIs
- No database, no DICOM or Image/Thumbnail files storage

## Config
- `app-listener-port` : API port, e.g. `8888`
- `log-console` : log level for terminal display, e.g. `"debug,hyper=warn"`
- `log-file` : log level for log file, e.g. `"info,hyper=warn"`
- `app-keep-log-day` : amount of days to keep log files, e.g. `90`

## API
1. List of study (object_uid), may has multiple image in one study
    - GET `/xn/{xn}`
    - return `application/json;charset=utf-8`
2. Single thumbnail image
    - GET `/thumbnail?file_path={file_path}&study_uid={study_uid}&series_uid={series_uid}&object_uid={object_uid}`
    - return `image/jpeg`
3. Single full image
    - GET `/image?file_path={file_path}&study_uid={study_uid}&series_uid={series_uid}&object_uid={object_uid}`
    - return `image/jpeg`

## How To
1. Copy `/volume/config/template.toml` to `/volume/config/debug.toml`
2. Edit `/volume/config/debug.toml`
3. Run with
    ```bat
    cargo run
    ```
4. Build .exe file for production
    ```bat
    cargo build --release
    ```

5. Deploy
    1. Copy file `kphis-pacs-agent-xxxx.exe` from `\target\release\kphis-pacs-agent-xxxx.exe` to deploy site
    2. Copy `/volume/config/template.toml` to `/volume/config/debug.toml`
    3. Edit `/volume/config/debug.toml`
    4. Run `kphis-pacs-agent-xxxx.exe`

## How to Docker
Read /docker/docker.txt for more information
```bash
./docker-build.sh
```

### docker network
```sh
docker network create --subnet=172.18.0.0/24 paperless-net
```
- kphis-rs: `172.18.0.2`
    ```sh
    docker run -d --name kphis -p 80:80 --restart=always \
        --network=paperless-net --ip 172.18.0.2 \
        -v kphis/volume:/volume \
        --init kphis public
    ```
- pacs-agent: `172.18.0.4`
    ```sh
    docker run -d --name kphis-pacs-agent -p 8888:8888 --restart=always \
        --network=paperless-net --ip 172.18.0.4 \
        -v kphis/volume:/volume \
        --init kphis-pacs-agent public
    ```
