FROM mcr.microsoft.com/dotnet/nightly/aspnet:8.0    
WORKDIR /app

# Copy all files from service directory
COPY BackEnd/Services/VNR.Hosting.WorkerHost/ .

# Create directories for mounted volumes
RUN mkdir -p /app/Config /app/Resources /app/SQL /app/Logs

# Set environment variables
# Worker services không cần HTTP endpoint nên không set ASPNETCORE_URLS
ENV ASPNETCORE_ENVIRONMENT=Production

# Worker service chạy như background service, không expose ports
# Container sẽ chạy liên tục để xử lý background jobs

# Run the application
# Sử dụng .exe nếu có, nếu không thì dùng .dll
ENTRYPOINT ["dotnet", "VNR.Hosting.WorkerHost.dll"]

