APP_NAME        := docker-demo-app
VERSION         := 1.0.0

IMAGE           := $(APP_NAME):$(VERSION)
ARM64_IMAGE     := $(APP_NAME):$(VERSION)-arm64

ARCHIVE         := $(APP_NAME)-$(VERSION).tar
ARM64_ARCHIVE   := $(APP_NAME)-$(VERSION)-arm64.tar

BUILDER         := ota-builder

HOST_PORT       ?= 8181
CONTAINER_PORT  := 8080

.DEFAULT_GOAL := help

.PHONY: help build arm64 arm64-image run test clean

help:
	@echo "Available targets:"
	@echo "  make build         Build amd64 image"
	@echo "  make arm64         Build arm64 Docker image"
	@echo "  make arm64-image   Build and export arm64 image (.tar)"
	@echo "  make run           Run amd64 image"
	@echo "  make test          Run test script"
	@echo "  make clean         Remove images, container and tar files"

#
# amd64
#
build:
	docker build -t $(IMAGE) .

#
# arm64 image
#
arm64:
	docker buildx build \
		--builder $(BUILDER) \
		--platform linux/arm64 \
		--load \
		-t $(ARM64_IMAGE) \
		.

#
# Generate OTA image (.tar)
#
arm64-image: arm64
	docker save \
		-o $(ARM64_ARCHIVE) \
		$(ARM64_IMAGE)

run:
	docker run -d \
		--name $(APP_NAME) \
		-p $(HOST_PORT):$(CONTAINER_PORT) \
		$(IMAGE)

test:
	HOST_PORT=$(HOST_PORT) ./test_demo_app.sh

clean:
	-docker rm -f $(APP_NAME)
	-docker image rm $(IMAGE)
	-docker image rm $(ARM64_IMAGE)
	-rm -f $(ARCHIVE)
	-rm -f $(ARM64_ARCHIVE)
