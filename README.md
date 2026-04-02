# telgen-otel-collector

An extension of the [Elastic Distribution of the OpenTelemetry Collector (EDOT)](https://www.elastic.co/docs/reference/edot-collector) that adds the [BindPlane Telemetry Generator Receiver](https://github.com/observiq/bindplane-otel-contrib/tree/main/receiver/telemetrygeneratorreceiver).

Useful for generating synthetic telemetry to validate pipelines and Elastic observability configurations without needing a live application.

## Prerequisites

- [Go](https://go.dev/dl/) 1.22+
- [Docker](https://docs.docker.com/get-docker/)

## Build

```bash
# Build the collector binary
make build

# Build the Docker image
make docker-build TAG=v0.1.0
```

## Run

```bash
# Run locally
./_build/telgen-otel-collector --config config.yaml

# Run via Docker
docker run --rm \
  -v $(pwd)/config.yaml:/etc/telgen-otel-collector/config.yaml \
  telgen-otel-collector:v0.1.0
```

The default `config.yaml` generates synthetic logs and metrics and prints them to stdout via the `debug` exporter.

## Send to Elastic serverless (managed OTLP)

Elastic Cloud serverless exposes a managed OTLP (mOTLP) endpoint. To forward generated telemetry there, replace the `exporters` and `service` blocks in `config.yaml`:

```yaml
exporters:
  otlphttp:
    endpoint: "${env:ELASTIC_OTLP_ENDPOINT}"
    headers:
      Authorization: "ApiKey ${env:ELASTIC_API_KEY}"

service:
  pipelines:
    logs:
      receivers: [telemetrygeneratorreceiver]
      exporters: [otlphttp]
    metrics:
      receivers: [telemetrygeneratorreceiver]
      exporters: [otlphttp]
```

Then run with the environment variables set:

```bash
export ELASTIC_OTLP_ENDPOINT=https://<your-project>.ingest.<region>.<provider>.cloud.es.io
export ELASTIC_API_KEY=<your-api-key>

docker run --rm \
  -e ELASTIC_OTLP_ENDPOINT \
  -e ELASTIC_API_KEY \
  -v $(pwd)/config.yaml:/etc/telgen-otel-collector/config.yaml \
  telgen-otel-collector:v0.1.0
```

Your `ELASTIC_OTLP_ENDPOINT` and `ELASTIC_API_KEY` can be found in your Elastic Cloud serverless project under **Add data → OpenTelemetry**. See the [Elastic serverless quickstart](https://www.elastic.co/docs/solutions/observability/get-started/opentelemetry/quickstart) for details.

## Telemetry generator reference

The receiver supports `logs`, `metrics`, `host_metrics`, and `otlp` (replay) generator types. See the [receiver README](https://github.com/observiq/bindplane-otel-contrib/tree/main/receiver/telemetrygeneratorreceiver) for the full configuration reference.

## How it's built

Components are assembled using the [OpenTelemetry Collector Builder (OCB)](https://opentelemetry.io/docs/collector/extend/ocb/). `manifest.yaml` lists all components; OCB generates Go source, resolves dependencies, and compiles the binary.

## References

- [Elastic EDOT Collector](https://www.elastic.co/docs/reference/edot-collector)
- [elastic/opentelemetry-collector-components](https://github.com/elastic/opentelemetry-collector-components)
- [observiq/bindplane-otel-contrib](https://github.com/observiq/bindplane-otel-contrib)
- [OpenTelemetry Collector Builder](https://opentelemetry.io/docs/collector/extend/ocb/)
