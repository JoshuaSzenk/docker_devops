FROM alpine:3.20

RUN apk add --no-cache bash git docker-cli

COPY build.sh /usr/local/bin/build.sh
RUN chmod +x /usr/local/bin/build.sh

ENTRYPOINT ["/usr/local/bin/build.sh"]
