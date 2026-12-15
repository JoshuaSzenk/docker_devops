# Container Info Demo

A minimal Python container application that prints basic runtime and environment information on startup.

## Run with Docker

docker pull joshuaszenk/container-info
docker run --rm joshuaszenk/container-info

Optional environment variable:

docker run --rm -e APP_NAME="Custom Name" joshuaszenk/container-info
