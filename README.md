# Docker Demo App

A simple Python HTTP server running inside a Docker container. This project is intended as a demonstration application for the **Embedded Linux OTA Platform**.

The application provides:

* A web page at `/`
* A health check endpoint at `/health`
* Docker `HEALTHCHECK` support
* Configurable application name and version through environment variables

---

## Project Structure

```text
docker-demo-app/
├── app.py
├── Dockerfile
└── README.md
```

---

## HTTP Endpoints

### Home Page

```
GET /
```

Example:

```
http://localhost:8080/
```

Displays a simple HTML page showing the application name and version.

---

### Health Check

```
GET /health
```

Example:

```
http://localhost:8080/health
```

Response:

```json
{
    "status": "ok",
    "app": "OTA Platform Demo",
    "version": "1.0.0",
    "time": "2026-07-19T12:00:00Z"
}
```

---

## Build Docker Image

```bash
docker build -t docker-demo-app:1.0.0 .
```

Verify:

```bash
docker image ls
```

---

## Run Container

```bash
docker run -d \
    --name docker-demo-app \
    -p 8080:8080 \
    -e APP_NAME="OTA Platform Demo" \
    -e APP_VERSION="1.0.0" \
    docker-demo-app:1.0.0
```

Check the container:

```bash
docker ps
```

---

## Test

Home page:

```bash
curl http://localhost:8080/
```

Health endpoint:

```bash
curl http://localhost:8080/health
```

---

## View Logs

```bash
docker logs docker-demo-app
```

Follow logs:

```bash
docker logs -f docker-demo-app
```

---

## Check Container Health

```bash
docker inspect docker-demo-app \
    --format='{{.State.Health.Status}}'
```

Expected output:

```
healthy
```

---

## Stop and Remove

Stop the container:

```bash
docker stop docker-demo-app
```

Remove the container:

```bash
docker rm docker-demo-app
```

Remove the image:

```bash
docker image rm docker-demo-app:1.0.0
```

---

## Export Docker Image

Generate a Docker image archive for deployment:

```bash
docker save \
    -o docker-demo-app-1.0.0.tar \
    docker-demo-app:1.0.0
```

---

## Import Docker Image

On another machine or an embedded device:

```bash
docker load \
    -i docker-demo-app-1.0.0.tar
```

Verify:

```bash
docker image ls
```

---

## Deployment on Embedded Linux OTA Platform

This project is designed to work with the **embedded_linux_ota_platform** project.

Typical deployment flow:

```text
GitHub
    │
    ├── Dockerfile
    ├── app.py
    │
    ▼
docker build
    │
docker save
    │
docker-demo-app-1.0.0.tar
    │
Yocto Recipe
    │
RootFS
    │
Embedded Device
    │
docker load
    │
docker run
```

In future versions, the Docker image can be distributed independently through the OTA application update mechanism without rebuilding the entire RootFS.

---

## License

MIT
