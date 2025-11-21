dockerfile
FROM alpine:latest

RUN apk add --no-cache wireguard-tools iptables

COPY start.sh /start.sh
RUN chmod +x /start.sh

CMD ["/start.sh"]