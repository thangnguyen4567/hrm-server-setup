FROM nginx:alpine

# Install netcat and bind-tools (for nslookup) for service health checks
RUN apk add --no-cache netcat-openbsd bind-tools openssl

# Copy nginx configuration
COPY docker/Frontend/default.conf /etc/nginx/conf.d/default.conf

# Expose ports
EXPOSE 80 443


