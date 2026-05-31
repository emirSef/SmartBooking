FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY ["SmartBooking.sln", "./"]
COPY ["src/SmartBooking.Core/SmartBooking.Core.csproj", "src/SmartBooking.Core/"]
COPY ["src/SmartBooking.Application/SmartBooking.Application.csproj", "src/SmartBooking.Application/"]
COPY ["src/SmartBooking.Infrastructure/SmartBooking.Infrastructure.csproj", "src/SmartBooking.Infrastructure/"]
COPY ["src/SmartBooking.API/SmartBooking.API.csproj", "src/SmartBooking.API/"]
RUN dotnet restore "src/SmartBooking.API/SmartBooking.API.csproj"
COPY . .
WORKDIR "/src/src/SmartBooking.API"
RUN dotnet build "SmartBooking.API.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "SmartBooking.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "SmartBooking.API.dll"]
