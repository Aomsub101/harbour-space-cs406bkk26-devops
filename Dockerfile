# HEALTH CHECK
FROM golang:1.27.3

WORKDIR /app
COPY go.mod .
COPY app/ ./app/

RUN go test ./...
RUN go build -o main ./app

EXPOSE 4444
HEALTHCHECK --interval=10s --timeout=2s CMD curl -f http://localhost:4444/ || exit 1
CMD ["./main"]

# MULTI-STAGE BUILD
# FROM golang:1.27.3 AS builder

# WORKDIR /app
# COPY go.mod .
# COPY app/ ./app/

# RUN go test ./...
# RUN CGO_ENABLED=0 GOOS=linux go build -o main ./app

# FROM scratch

# WORKDIR /app
# COPY --from=builder /app/main .

# EXPOSE 4444
# CMD ["./main"]