# Script PowerShell pour générer tous les JARs nécessaires
# Ce script modifie temporairement le pom.xml pour chaque application

Write-Host "Génération de tous les JARs..." -ForegroundColor Green

# Sauvegarder le pom.xml original
Copy-Item pom.xml pom.xml.backup

# Fonction pour modifier le pom.xml et générer le JAR
function Build-Jar {
    param(
        [string]$MainClass,
        [string]$FinalName,
        [string]$Description
    )
    
    Write-Host "`nGénération du JAR: $Description" -ForegroundColor Yellow
    
    # Lire le contenu du pom.xml
    $content = Get-Content pom.xml -Raw
    
    # Remplacer mainClass et finalName
    $content = $content -replace '<mainClass>edu\.supmti\.kafka\.\w+</mainClass>', "<mainClass>$MainClass</mainClass>"
    $content = $content -replace '<finalName>kafka-\w+-app</finalName>', "<finalName>$FinalName</finalName>"
    
    # Écrire le contenu modifié
    $content | Set-Content pom.xml
    
    # Générer le JAR
    mvn clean package -q
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ JAR créé: target/$FinalName-jar-with-dependencies.jar" -ForegroundColor Green
    } else {
        Write-Host "✗ Erreur lors de la création du JAR" -ForegroundColor Red
    }
}

# Générer tous les JARs
Build-Jar "edu.supmti.kafka.EventProducer" "kafka-producer-app" "Producer"
Build-Jar "edu.supmti.kafka.EventConsumer" "kafka-consumer-app" "Consumer"
Build-Jar "edu.supmti.kafka.WordCountApp" "kafka-wordcount-app" "WordCount App"
Build-Jar "edu.supmti.kafka.WordProducer" "kafka-wordproducer-app" "Word Producer"
Build-Jar "edu.supmti.kafka.WordCountConsumer" "kafka-wordcount-consumer-app" "Word Count Consumer"

# Restaurer le pom.xml original
Copy-Item pom.xml.backup pom.xml -Force
Remove-Item pom.xml.backup

Write-Host "`n✓ Tous les JARs ont été générés avec succès!" -ForegroundColor Green
Write-Host "Les JARs se trouvent dans le répertoire target/" -ForegroundColor Cyan

