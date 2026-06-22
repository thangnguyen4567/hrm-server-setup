FROM mcr.microsoft.com/dotnet/nightly/aspnet:8.0     
# Cài trust store và curl để debug
# RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl \
#     && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy all files from service directory
COPY BackEnd/Services/VNR.Service.Shared.Api/ .

# Thêm root CA vào trust store (đặt cạnh Dockerfile hoặc dùng build-context path phù hợp)
# Giả sử bạn copy rootCA.crt vào ./docker/certs/rootCA.crt trong repo
# COPY /home/vnr/localCA/vnrlocal.com/rootCA.crt /usr/local/share/ca-certificates/rootCA.crt
# RUN update-ca-certificates

# Create directories for mounted volumes
RUN mkdir -p /app/Config /app/Resources /app/SQL /app/Logs

# Set environment variables
ENV ASPNETCORE_URLS=http://+:8080
ENV ASPNETCORE_ENVIRONMENT=Production

# Expose port
EXPOSE 8080

# Run the application
ENTRYPOINT ["dotnet", "VNR.Service.Shared.Api.dll"]

