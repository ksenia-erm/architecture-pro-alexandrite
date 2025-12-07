FROM golang:1.23 AS builder

WORKDIR /app

COPY go.mod go.sum* ./
RUN go mod download

COPY . .
RUN go mod tidy
RUN CGO_ENABLED=0 GOOS=linux go build -o /service-a .

FROM debian:bookworm-slim
WORKDIR /root/
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/*

COPY --from=builder /service-a .

EXPOSE 8080

CMD ["./service-a"]

