FROM golang:1.27.3 AS builder

WORKDIR /app
COPY go.mod .
COPY app/ ./app/

RUN go test ./...
RUN CGO_ENABLED=0 GOOS=linux go build -o main ./app

FROM scratch

WORKDIR /app
COPY --from=builder /app/main .

EXPOSE 4444
CMD ["./main"]