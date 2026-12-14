#/usr/bin/make -f

.PHONY: all build run test test-image lint

all: lint test build test-image

build:
	docker build -t contentful-labs/coredns-nodecache .

run: build
	docker run --cap-add=NET_ADMIN --cap-add=NET_RAW --privileged -P contentful-labs/coredns-nodecache

test: build test-image
	docker run -t -v $$PWD:/go/src/github.com/contentful-labs/coredns-nodecache \
	-w /go/src/github.com/contentful-labs/coredns-nodecache/ golang:1.27.1-bookworm go test -v -mod=vendor ./...

# Assert the runtime image ships a working iptables binary (go-iptables shells out to it).
test-image: build
	docker run --rm --entrypoint iptables contentful-labs/coredns-nodecache --version
	docker run --rm --cap-add=NET_ADMIN --entrypoint iptables contentful-labs/coredns-nodecache -t raw -S

lint:
	docker run -t -v $$PWD:/go/src/github.com/contentful-labs/coredns-nodecache \
	-w /go/src/github.com/contentful-labs/coredns-nodecache/ golangci/golangci-lint:v2.16.0 golangci-lint run
