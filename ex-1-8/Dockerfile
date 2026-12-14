FROM ubuntu:18.04
WORKDIR /usr/src/app
COPY script.sh .
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*
CMD ["./script.sh"]
