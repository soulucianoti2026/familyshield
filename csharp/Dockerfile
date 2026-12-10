# Etapa 1: compila a API. Etapa 2: imagem final só com o necessário para rodar.
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY FamilyShield/FamilyShield.csproj FamilyShield/
RUN dotnet restore FamilyShield/FamilyShield.csproj
COPY FamilyShield/ FamilyShield/
RUN dotnet publish FamilyShield/FamilyShield.csproj -c Release -o /app --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
COPY --from=build /app .
# A imagem aspnet escuta na porta 8080 por padrão (usuário sem privilégios).
EXPOSE 8080
ENTRYPOINT ["dotnet", "FamilyShield.dll"]
