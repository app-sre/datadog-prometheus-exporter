FROM registry.access.redhat.com/ubi9/go-toolset:9.9-1796287627@sha256:831fdebca4c476fd1346372cb956d3080f9b6f438100c49f88088791dd3f5b92 as builder
COPY LICENSE /licenses/LICENSE
WORKDIR /build
RUN git config --global --add safe.directory /build
COPY . .
RUN CGO_ENABLED=0 go build -o datadog-prometheus-exporter -a -installsuffix cgo main.go

FROM builder as test
RUN go test ./...

FROM registry.access.redhat.com/ubi9-minimal@sha256:597d58634e145d840c1508f8c4997e4b3e3a946447f50ab45324ebfcc4769e69
RUN microdnf update -y && microdnf install -y ca-certificates && rm -rf /var/cache/yum
COPY --from=builder /build/datadog-prometheus-exporter /
ENTRYPOINT ["/datadog-prometheus-exporter"]
CMD ["serve"]
