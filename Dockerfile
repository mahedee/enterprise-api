# Build and publish with the .NET 10 SDK.
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY ["src/EnterpriseApi/EnterpriseApi.csproj", "src/EnterpriseApi/"]
RUN dotnet restore "src/EnterpriseApi/EnterpriseApi.csproj"
COPY . .
RUN dotnet publish "src/EnterpriseApi/EnterpriseApi.csproj" -c Release -o /app/publish --no-restore

# Runtime-only image; run as the non-root app user provided by the .NET image.
FROM mcr.microsoft.com/dotnet/aspnet:11.0 AS final
WORKDIR /app
ENV ASPNETCORE_HTTP_PORTS=8080
EXPOSE 8080
COPY --from=build /app/publish .
USER $APP_UID
ENTRYPOINT ["dotnet", "EnterpriseApi.dll"]
