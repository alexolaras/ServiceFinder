FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS base
USER $APP_UID
WORKDIR /app
EXPOSE 8080
EXPOSE 8081

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
ARG BUILD_CONFIGURATION=Release
WORKDIR /src
COPY ["src/ServiceFinder.API/ServiceFinder.API.csproj", "src/ServiceFinder.API/"]
COPY ["src/ServiceFinder.Application/ServiceFinder.Application.csproj", "src/ServiceFinder.Application/"]
COPY ["src/ServiceFinder.Domain/ServiceFinder.Domain.csproj", "src/ServiceFinder.Domain/"]
COPY ["src/ServiceFinder.Infrastructure/ServiceFinder.Infrastructure.csproj", "src/ServiceFinder.Infrastructure/"]
RUN dotnet restore "src/ServiceFinder.API/ServiceFinder.API.csproj"
COPY . .
WORKDIR "/src/src/ServiceFinder.API"
RUN dotnet build "./ServiceFinder.API.csproj" -c $BUILD_CONFIGURATION -o /app/build

FROM build AS publish
ARG BUILD_CONFIGURATION=Release
RUN dotnet publish "./ServiceFinder.API.csproj" -c $BUILD_CONFIGURATION -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "ServiceFinder.API.dll"]
