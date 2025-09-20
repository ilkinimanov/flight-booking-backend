# Base runtime
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 8080

# Build stage
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

COPY src/Flight.API/Flight.API.csproj ./Flight.API/
COPY src/Flight.Domain/Flight.Domain.csproj ./Flight.Domain/
COPY src/Flight.Infrastructure/Flight.Infrastructure.csproj ./Flight.Infrastructure/
COPY flight-backend.sln .

# Restore dependencies
RUN dotnet restore flight-backend.sln

# Copy everything else
COPY . .

# Build the app
WORKDIR /src/Flight.API
RUN dotnet build -c Release -o /app/build

# Publish stage
FROM build AS publish
RUN dotnet publish -c Release -o /app/publish

# Development stage
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS dev
WORKDIR /src/Flight.API
COPY . .
CMD ["dotnet", "watch", "run"]

# Production stage
FROM base AS prod
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "Flight.API.dll"]
