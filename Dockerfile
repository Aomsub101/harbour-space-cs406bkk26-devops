FROM golang:1.27.3

WORKDIR /app
COPY go.mod .
COPY app/ ./app/

RUN go test ./...
RUN go build -o main .

EXPOSE 4444
CMD ["./main"]