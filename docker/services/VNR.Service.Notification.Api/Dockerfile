FROM mcr.microsoft.com/dotnet/nightly/aspnet:8.0     
WORKDIR /app

# Copy all files from service directory
COPY BackEnd/Services/VNR.Service.Notification.Api/ .

# Create directories for mounted volumes
RUN mkdir -p /app/Config /app/Resources /app/SQL /app/Logs

# Set environment variables
ENV ASPNETCORE_URLS=http://+:8080
ENV ASPNETCORE_ENVIRONMENT=Production

# Expose port
EXPOSE 8080

# Run the application
ENTRYPOINT ["dotnet", "VNR.Service.Notification.Api.dll"]

