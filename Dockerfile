FROM python:3.12-alpine

WORKDIR /app
COPY app.py /app/app.py

RUN addgroup -S app && adduser -S app -G app
USER app

ENV PORT=8080
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/health || exit 1

CMD ["python", "/app/app.py"]
