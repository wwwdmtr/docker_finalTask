FROM golang:1.22-alpine AS builder

WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /bin/tracker .

FROM alpine:3.20

WORKDIR /app

RUN addgroup -S app && adduser -S app -G app

COPY --from=builder --chown=app:app /bin/tracker /app/tracker
COPY --chown=app:app tracker.db /app/tracker.db
RUN chown app:app /app

USER app

CMD ["/app/tracker"]
