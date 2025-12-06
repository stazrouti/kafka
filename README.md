# Lab4: Apache Kafka

Ce projet contient toutes les applications nécessaires pour le TP sur Apache Kafka.

## Structure du projet

```
kafka_lab/
├── pom.xml
├── src/
│   └── main/
│       └── java/
│                └── kafka/
│                       ├── EventProducer.java
│                       ├── EventConsumer.java
│                       ├── WordCountApp.java
│                       ├── WordProducer.java
│                       └── WordCountConsumer.java
```

## Classes disponibles

1. **EventProducer** : Producteur Kafka simple qui envoie 10 messages
2. **EventConsumer** : Consommateur Kafka qui lit les messages d'un topic
3. **WordCountApp** : Application Kafka Streams pour compter les mots
4. **WordProducer** : Producteur interactif qui lit du texte depuis le clavier
5. **WordCountConsumer** : Consommateur qui affiche le comptage des mots en temps réel

## Compilation et création des JARs

### Méthode 1 : Utiliser les scripts de build (recommandé)

#### Sur Windows (PowerShell) :
```powershell
.\build-all-jars.ps1
```

#### Sur Linux/Mac :
```bash
chmod +x build-all-jars.sh
./build-all-jars.sh
```

Ces scripts génèrent automatiquement tous les JARs nécessaires :
- `kafka-producer-app-jar-with-dependencies.jar`
- `kafka-consumer-app-jar-with-dependencies.jar`
- `kafka-wordcount-app-jar-with-dependencies.jar`
- `kafka-wordproducer-app-jar-with-dependencies.jar`
- `kafka-wordcount-consumer-app-jar-with-dependencies.jar`

### Méthode 2 : Créer les JARs un par un

Pour créer chaque JAR, vous devez modifier temporairement le `pom.xml` :

#### 1. JAR du Producer
Modifier dans `pom.xml` :
```xml
<mainClass>edu.supmti.kafka.EventProducer</mainClass>
<finalName>kafka-producer-app</finalName>
```
Puis exécuter :
```bash
mvn clean package
```
Le JAR sera créé dans `target/kafka-producer-app-jar-with-dependencies.jar`

#### 2. JAR du Consumer
Modifier dans `pom.xml` :
```xml
<mainClass>edu.supmti.kafka.EventConsumer</mainClass>
<finalName>kafka-consumer-app</finalName>
```
Puis exécuter :
```bash
mvn clean package
```
Le JAR sera créé dans `target/kafka-consumer-app-jar-with-dependencies.jar`

#### 3. JAR du WordCountApp
Modifier dans `pom.xml` :
```xml
<mainClass>edu.supmti.kafka.WordCountApp</mainClass>
<finalName>kafka-wordcount-app</finalName>
```
Puis exécuter :
```bash
mvn clean package
```
Le JAR sera créé dans `target/kafka-wordcount-app-jar-with-dependencies.jar`

### Méthode 2 : Utiliser des profils Maven (recommandé)

Vous pouvez utiliser des profils Maven pour créer tous les JARs en une seule fois. Ajoutez ceci dans `pom.xml` :

```xml
<profiles>
    <profile>
        <id>producer</id>
        <build>
            <plugins>
                <plugin>
                    <groupId>org.apache.maven.plugins</groupId>
                    <artifactId>maven-assembly-plugin</artifactId>
                    <configuration>
                        <finalName>kafka-producer-app</finalName>
                        <archive>
                            <manifest>
                                <mainClass>edu.supmti.kafka.EventProducer</mainClass>
                            </manifest>
                        </archive>
                    </configuration>
                </plugin>
            </plugins>
        </build>
    </profile>
    <!-- Répéter pour consumer et wordcount -->
</profiles>
```

## Utilisation

### 1. EventProducer et EventConsumer

1. Créer un topic :
```bash
kafka-topics.sh --create --bootstrap-server localhost:9092 \
  --replication-factor 1 --partitions 1 \
  --topic Hello-Kafka
```

2. Lancer le producer :
```bash
java -jar kafka-producer-app-jar-with-dependencies.jar Hello-Kafka
```

3. Lancer le consumer (dans un autre terminal) :
```bash
java -jar kafka-consumer-app-jar-with-dependencies.jar Hello-Kafka
```

### 2. WordCountApp (Kafka Streams)

1. Créer les topics :
```bash
kafka-topics.sh --create --bootstrap-server localhost:9092 \
  --replication-factor 1 --partitions 1 \
  --topic input-topic

kafka-topics.sh --create --bootstrap-server localhost:9092 \
  --replication-factor 1 --partitions 1 \
  --topic output-topic
```

2. Lancer l'application :
```bash
java -jar kafka-wordcount-app-jar-with-dependencies.jar input-topic output-topic
```

3. Envoyer des messages (dans un autre terminal) :
```bash
kafka-console-producer.sh --bootstrap-server localhost:9092 --topic input-topic
```

4. Lire les résultats (dans un autre terminal) :
```bash
kafka-console-consumer.sh --bootstrap-server localhost:9092 \
  --topic output-topic --from-beginning \
  --property print.key=true
```

### 3. WordProducer et WordCountConsumer (Partie 6)

1. Créer le topic :
```bash
kafka-topics.sh --create --bootstrap-server localhost:9092 \
  --replication-factor 2 --partitions 1 \
  --topic WordCount-Topic
```

2. Lancer le consumer :
```bash
java -jar kafka-wordcount-consumer-app-jar-with-dependencies.jar WordCount-Topic
```

3. Lancer le producer (dans un autre terminal) :
```bash
java -jar kafka-wordproducer-app-jar-with-dependencies.jar WordCount-Topic
```

## Notes importantes

- Assurez-vous que Kafka et Zookeeper sont démarrés avant d'exécuter les applications
- Les JARs doivent être copiés dans le conteneur Docker hadoop-master dans `/shared_volume/kafka/`
- Pour quitter le consumer, utilisez Ctrl+C
- Le WordProducer accepte "exit" pour quitter

