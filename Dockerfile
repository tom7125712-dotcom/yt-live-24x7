FROM alpine:3.20

RUN apk add --no-cache bash ffmpeg tini

WORKDIR /app

COPY assets ./assets
COPY scripts ./scripts

RUN chmod +x /app/scripts/*.sh

ENTRYPOINT ["/sbin/tini", "--"]
CMD ["/app/scripts/stream.sh"]
