FROM nginx:alpine

# optional: curl for healthchecks inside container
RUN apk add --no-cache curl openssl

# health probe page + simple index
RUN mkdir -p /usr/share/nginx/html && \
    printf 'OK\n' > /usr/share/nginx/html/health && \
    printf '<h1>Placeholder up</h1>\n' > /usr/share/nginx/html/index.html

# self-signed cert (only used if you expose 443)
RUN mkdir -p /etc/nginx/certs && \
    openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
      -keyout /etc/nginx/certs/selfsigned.key \
      -out /etc/nginx/certs/selfsigned.crt \
      -subj "/CN=localhost"

# nginx config with 80, 8080, and 443
COPY placeholder.conf /etc/nginx/conf.d/placeholder.conf

# simple multi-port healthcheck (checks 80 and 8080)
HEALTHCHECK --interval=10s --timeout=2s --retries=3 CMD \
  sh -c 'curl -fsS http://127.0.0.1:80/health >/dev/null && curl -fsS http://127.0.0.1:8080/health >/dev/null || exit 1'