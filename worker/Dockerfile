# Етап 1: збірка (великий образ із SDK)
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /source
COPY Worker.csproj .
RUN dotnet restore
COPY . .
RUN dotnet publish -c Release -o /app --no-restore

# Етап 2: запуск (маленький образ тільки з runtime)
FROM mcr.microsoft.com/dotnet/runtime:10.0
RUN apt-get update \
 && apt-get upgrade -y --no-install-recommends \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=build /app .
USER 1654
CMD ["dotnet", "Worker.dll"]