FROM golang:1.27.3-alpine3.24 AS build
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 go build -ldflags="-s -w" -o /out/qoder2api .

FROM alpine:3.24.3
RUN apk add --no-cache ca-certificates
WORKDIR /app
COPY --from=build /out/qoder2api /app/qoder2api
# 以非 root 运行；/data 是账号、secret、日志与设置目录
RUN mkdir -p /data && chown 10001:10001 /data
USER 10001:10001
# 3588 控制台 · 8963 国内版桥 · 8964 国际版桥
EXPOSE 3588 8963 8964
ENV HOME=/data
VOLUME ["/data"]
# 默认单进程双桥；只跑一侧时追加 --cn-port=0 或 --global-port=0
CMD ["/app/qoder2api", "--bind=0.0.0.0"]
