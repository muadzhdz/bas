FROM golang:1.27-alpine AS builder

WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/api-bas .

FROM alpine:3.21

RUN apk add --no-cache tzdata ca-certificates \
    && adduser -D -H -u 10001 appuser

WORKDIR /app
COPY --from=builder /out/api-bas /app/api-bas

USER appuser
EXPOSE 8085

CMD ["/app/api-bas"]
