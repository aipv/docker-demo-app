# Docker Demo App

A lightweight Python HTTP server packaged as a Docker container.

This project serves as the first application for the **Embedded Linux OTA Platform**. It demonstrates how to:

- Build a Docker image for x86_64 development
- Build an ARM64 Docker image for Raspberry Pi
- Export the image as a Docker archive (`.tar`)
- Deploy and run the image on an embedded Linux device

---

## Project Structure

```
docker-demo-app/
├── app.py
├── Dockerfile
├── Makefile
├── README.md
└── test_demo_app.sh
```

---

## Requirements

### Development Host

- Ubuntu 24.04 (or newer)
- Docker Engine
- Docker Buildx
- Make

### Raspberry Pi

- Raspberry Pi OS (64-bit)
- Docker Engine

---

# Build

## Build x86_64 Docker Image

```bash
make build
```

This creates the image

```
docker-demo-app:1.0.0
```

---

## Build ARM64 Docker Image

```bash
make arm64
```

This creates

```
docker-demo-app:1.0.0-arm64
```

---

## Build ARM64 Docker Image Archive

```bash
make arm64-image
```

This performs:

1. Build ARM64 image
2. Export image to a Docker archive

Generated file:

```
docker-demo-app-1.0.0-arm64.tar
```

This archive can be copied directly to a Raspberry Pi or distributed through an OTA system.

---

# Local Testing (x86_64)

Run the automated test:

```bash
make test
```

or

```bash
./test_demo_app.sh
```

The script will

- Build image
- Start container
- Verify HTTP endpoint
- Verify health endpoint
- Remove the container after testing

---

## Manual Test

Start container

```bash
docker run -d \
    --name docker-demo-app \
    -p 8181:8080 \
    docker-demo-app:1.0.0
```

Open

```
http://localhost:8181
```

Health endpoint

```
http://localhost:8181/health
```

Or

```bash
curl http://localhost:8181/health
```

---

# Raspberry Pi Deployment

Copy the image archive to Raspberry Pi.

Example

```bash
scp docker-demo-app-1.0.0-arm64.tar \
    pi@<raspberry-ip>:~
```

Login

```bash
ssh pi@<raspberry-ip>
```

Import the Docker image

```bash
docker load \
    -i docker-demo-app-1.0.0-arm64.tar
```

Verify

```bash
docker images
```

Expected image

```
docker-demo-app:1.0.0-arm64
```

---

## Run on Raspberry Pi

```bash
docker run -d \
    --name docker-demo-app \
    -p 8181:8080 \
    docker-demo-app:1.0.0-arm64
```

Verify

```bash
docker ps
```

---

## Test on Raspberry Pi

Local test

```bash
curl http://localhost:8181
```

Health endpoint

```bash
curl http://localhost:8181/health
```

From another computer

```
http://<raspberry-ip>:8181
```

Example

```
http://192.168.1.100:8181
```

---

## View Logs

```bash
docker logs docker-demo-app
```

Follow logs

```bash
docker logs -f docker-demo-app
```

---

## Stop Container

```bash
docker stop docker-demo-app
```

Remove container

```bash
docker rm docker-demo-app
```

Remove image

```bash
docker image rm docker-demo-app:1.0.0-arm64
```

---

# Makefile Targets

| Target | Description |
|---------|-------------|
| `make build` | Build x86_64 image |
| `make arm64` | Build ARM64 image |
| `make arm64-image` | Build ARM64 image and export `.tar` |
| `make test` | Run automated local test |
| `make clean` | Remove images, containers and exported archives |

---

# OTA Workflow

```
Source Code
      │
      ▼
 make arm64-image
      │
      ▼
docker-demo-app-1.0.0-arm64.tar
      │
      ▼
 Copy to Raspberry Pi
      │
      ▼
 docker load
      │
      ▼
 docker run
      │
      ▼
 Application Running
```

This workflow will later be integrated into the Embedded Linux OTA Platform, where the OTA Agent downloads the Docker image archive, loads it into Docker, and starts the updated application automatically.

---

# License

MIT License
