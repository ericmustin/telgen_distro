OCB_VERSION ?= v0.149.0
OCB         := $(shell go env GOPATH)/bin/builder
BINARY      := _build/telgen-otel-collector

.PHONY: help build docker-build docker-push

help:
	@echo "Targets:"
	@echo "  build              Build the collector binary via OCB"
	@echo "  docker-build TAG=  Build Docker image (requires TAG)"
	@echo "  docker-push  TAG=  Push Docker image (requires TAG, optional REGISTRY)"

build: $(BINARY)

$(BINARY): manifest.yaml
	@if [ ! -f "$(OCB)" ]; then \
		echo "Installing OCB $(OCB_VERSION)..."; \
		go install go.opentelemetry.io/collector/cmd/builder@$(OCB_VERSION); \
	fi
	$(OCB) --config manifest.yaml

build-linux: manifest.yaml
	@if [ ! -f "$(OCB)" ]; then \
		echo "Installing OCB $(OCB_VERSION)..."; \
		go install go.opentelemetry.io/collector/cmd/builder@$(OCB_VERSION); \
	fi
	GOOS=linux GOARCH=amd64 $(OCB) --config manifest.yaml

docker-build: build-linux
ifndef TAG
	$(error TAG is required: make docker-build TAG=v0.1.0)
endif
	@IMAGE_NAME=$${REGISTRY:+$$REGISTRY/}telgen-otel-collector:$(TAG); \
	docker build -t $$IMAGE_NAME .; \
	echo "Built $$IMAGE_NAME"

docker-push:
ifndef TAG
	$(error TAG is required: make docker-push TAG=v0.1.0)
endif
	@IMAGE_NAME=$${REGISTRY:+$$REGISTRY/}telgen-otel-collector:$(TAG); \
	docker push $$IMAGE_NAME

clean:
	rm -rf _build/
