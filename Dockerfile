FROM alpine:3.24 AS builder
RUN apk add gcc make musl-dev findutils
COPY rd_bit_proxy /src
WORKDIR /src
RUN make clean && make ALL && strip -p rd_bit_proxy

FROM alpine:3.24
RUN apk update
RUN apk upgrade

RUN rm -rf /run /tmp
RUN ln -s /dev/shm /run
RUN ln -s /dev/shm /tmp
RUN mkdir /usr/local/etc

COPY --from=builder /src/rd_bit_proxy /usr/local/bin/rd_bit_proxy
RUN apk add nodejs

RUN addgroup -g 850 -S hsd
RUN adduser -u 850 -S -G hsd hsd

COPY hsd-8.0.0/hsd /usr/local/hsd/

COPY inittab /etc/inittab
COPY root_cron /var/spool/cron/crontabs/root
COPY bin /usr/local/bin/

RUN rm -f /var/cache/apk/*

COPY build.txt /usr/local/etc/build.txt
CMD [ "/sbin/init" ]
