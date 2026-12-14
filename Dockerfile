FROM golang:1.27.1 AS builder

RUN apt update && apt install -y iptables

RUN git clone --single-branch --branch v1.15.0 https://github.com/coredns/coredns.git /coredns

WORKDIR /coredns
RUN go get -u go.opentelemetry.io/otel@v1.47.0 && \
    go get -u github.com/klauspost/compress@v1.20.2 && \
    go get -u golang.org/x/net@v0.64.0 && \
    go mod tidy && \
    make gen && \
    make
RUN mkdir -p plugin/nodecache
RUN echo 'nodecache:nodecache' >> /coredns/plugin.cfg

COPY *.go /coredns/plugin/nodecache/
RUN make
RUN chmod 0755 /coredns/coredns

FROM alpine:3.24.2

RUN apk update && apk upgrade --no-cache && apk add --no-cache iptables

COPY --from=builder /coredns/coredns /
COPY Corefile /

EXPOSE 5300

ENTRYPOINT ["/coredns"]
