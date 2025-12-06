#!/bin/bash
# Script bash pour générer tous les JARs nécessaires
# Ce script modifie temporairement le pom.xml pour chaque application

echo "Génération de tous les JARs..."

# Sauvegarder le pom.xml original
cp pom.xml pom.xml.backup

# Fonction pour modifier le pom.xml et générer le JAR
build_jar() {
    local main_class=$1
    local final_name=$2
    local description=$3
    
    echo ""
    echo "Génération du JAR: $description"
    
    # Modifier le pom.xml avec sed
    sed -i.tmp "s|<mainClass>edu\.supmti\.kafka\.\w\+</mainClass>|<mainClass>$main_class</mainClass>|g" pom.xml
    sed -i.tmp "s|<finalName>kafka-\w\+-app</finalName>|<finalName>$final_name</finalName>|g" pom.xml
    rm -f pom.xml.tmp
    
    # Générer le JAR
    mvn clean package -q
    
    if [ $? -eq 0 ]; then
        echo "✓ JAR créé: target/${final_name}-jar-with-dependencies.jar"
    else
        echo "✗ Erreur lors de la création du JAR"
    fi
}

# Générer tous les JARs
build_jar "edu.supmti.kafka.EventProducer" "kafka-producer-app" "Producer"
build_jar "edu.supmti.kafka.EventConsumer" "kafka-consumer-app" "Consumer"
build_jar "edu.supmti.kafka.WordCountApp" "kafka-wordcount-app" "WordCount App"
build_jar "edu.supmti.kafka.WordProducer" "kafka-wordproducer-app" "Word Producer"
build_jar "edu.supmti.kafka.WordCountConsumer" "kafka-wordcount-consumer-app" "Word Count Consumer"

# Restaurer le pom.xml original
cp pom.xml.backup pom.xml
rm -f pom.xml.backup

echo ""
echo "✓ Tous les JARs ont été générés avec succès!"
echo "Les JARs se trouvent dans le répertoire target/"

