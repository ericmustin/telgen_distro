FROM alpine:3.21 AS certs
RUN apk --update add ca-certificates

FROM scratch

ARG USER_UID=10001
USER ${USER_UID}

COPY --from=certs /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --chmod=755 _build/telgen-otel-collector /telgen-otel-collector
COPY config.yaml /etc/telgen-otel-collector/config.yaml

ENTRYPOINT ["/telgen-otel-collector"]
CMD ["--config", "/etc/telgen-otel-collector/config.yaml"]

EXPOSE 4317 4318 8888
