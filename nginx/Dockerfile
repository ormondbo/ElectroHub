FROM nginx:1.31.10-alpine

EXPOSE 80 443

HEALTHCHECK --interval=30s \
    --timeout=5s \
    --start-period=10s \
    --retries=3 \
    CMD wget --no-check-certificate -q --spider https://127.0.0.1/ || exit 1

CMD ["nginx", "-g", "daemon off;"]