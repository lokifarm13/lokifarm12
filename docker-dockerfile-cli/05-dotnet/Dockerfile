FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY MyApp.csproj ./
RUN dotnet restore MyApp.csproj
COPY Program.cs ./
RUN dotnet publish MyApp.csproj -c Release --no-restore -o /publish

FROM mcr.microsoft.com/dotnet/aspnet:8.0
WORKDIR /app
COPY --from=build /publish/ ./
EXPOSE 80
ENTRYPOINT ["dotnet", "MyApp.dll"]
