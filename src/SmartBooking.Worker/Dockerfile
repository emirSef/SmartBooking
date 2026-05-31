FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY ["SmartBooking.sln", "./"]
COPY ["src/SmartBooking.Core/SmartBooking.Core.csproj", "src/SmartBooking.Core/"]
COPY ["src/SmartBooking.Application/SmartBooking.Application.csproj", "src/SmartBooking.Application/"]
COPY ["src/SmartBooking.Infrastructure/SmartBooking.Infrastructure.csproj", "src/SmartBooking.Infrastructure/"]
COPY ["src/SmartBooking.Worker/SmartBooking.Worker.csproj", "src/SmartBooking.Worker/"]
RUN dotnet restore "src/SmartBooking.Worker/SmartBooking.Worker.csproj"
COPY . .
WORKDIR "/src/src/SmartBooking.Worker"
RUN dotnet build "SmartBooking.Worker.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "SmartBooking.Worker.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "SmartBooking.Worker.dll"]
