FROM registry.access.redhat.com/ubi9/go-toolset:9.9-1797545153@sha256:52315e9945ed5fb419d5f6325303373c4141277634a2791082fe4af52b437293 as builder
COPY LICENSE /licenses/LICENSE
WORKDIR /build
RUN git config --global --add safe.directory /build
COPY . .
RUN CGO_ENABLED=0 go build -o datadog-prometheus-exporter -a -installsuffix cgo main.go

FROM builder as test
RUN go test ./...

FROM registry.access.redhat.com/ubi9-minimal@sha256:47b58c9be571650bbf7007cd1a8249889cf72c0bfc2b01e62256284911d9d986
RUN microdnf update -y && microdnf install -y ca-certificates && rm -rf /var/cache/yum
COPY --from=builder /build/datadog-prometheus-exporter /
ENTRYPOINT ["/datadog-prometheus-exporter"]
CMD ["serve"]
