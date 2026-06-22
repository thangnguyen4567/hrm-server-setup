FROM mcr.microsoft.com/dotnet/nightly/aspnet:8.0     
ARG USERNAME=vnr
ARG USER_UID=1000
ARG USER_GID=$USER_UID
ENV ASPNETCORE_URLS=http://+:8080
RUN groupadd --gid $USER_GID $USERNAME && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME
RUN ln -f -s /usr/share/zoneinfo/Etc/GMT-7 /etc/localtime
WORKDIR /app
RUN chown -R $USERNAME:$USERNAME /app/
COPY --chown=$USER_UID:$USER_GID BackEnd/Services/MISA.AMIS.Processes.Api/ .
USER $USERNAME
ENTRYPOINT ["dotnet", "MISA.AMIS.Processes.API.dll"]


# FROM mcr.microsoft.com/dotnet/nightly/aspnet:8.0     # WORKDIR /app

# # Copy all files from service directory
# COPY BackEnd/Services/MISA.AMIS.Processes.Api/ .

# # Create directories for mounted volumes
# RUN mkdir -p /app/Log

# # Set environment variables
# ENV ASPNETCORE_URLS=http://+:8080
# ENV ASPNETCORE_ENVIRONMENT=Production

# # Expose port
# EXPOSE 8080

# # Run the application
# ENTRYPOINT ["dotnet", "MISA.AMIS.Processes.API.dll"]
