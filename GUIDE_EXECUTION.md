# Guide d'exécution - Lab4 Apache Kafka

Ce guide vous explique comment exécuter le projet étape par étape.

## Prérequis

1. **Maven** installé et configuré (vérifier avec `mvn --version`)
2. **Docker** en cours d'exécution
3. **Conteneurs Hadoop** démarrés (hadoop-master, hadoop-slave1, hadoop-slave2)

## Étape 1 : Générer les JARs

### Option A : Utiliser le script PowerShell (recommandé)

Ouvrez PowerShell dans le répertoire du projet et exécutez :

```powershell
.\build-all-jars.ps1
```

### Option B : Générer manuellement un JAR à la fois

Pour générer un seul JAR, modifiez le `pom.xml` :

1. Ouvrez `pom.xml`
2. Modifiez la ligne `<mainClass>` avec la classe souhaitée
3. Modifiez la ligne `<finalName>` avec le nom souhaité
4. Exécutez :
```powershell
mvn clean package
```

**Exemples de configurations :**

Pour EventProducer :
```xml
<mainClass>edu.supmti.kafka.EventProducer</mainClass>
<finalName>kafka-producer-app</finalName>
```

Pour EventConsumer :
```xml
<mainClass>edu.supmti.kafka.EventConsumer</mainClass>
<finalName>kafka-consumer-app</finalName>
```

## Étape 2 : Préparer l'environnement Docker

### 2.1 Démarrer les conteneurs

```powershell
docker start hadoop-master hadoop-slave1 hadoop-slave2
```

### 2.2 Accéder au conteneur master

```powershell
docker exec -it hadoop-master bash
```

### 2.3 Démarrer Hadoop et Kafka

Dans le conteneur, exécutez :

```bash
# Démarrer Hadoop
./start-hadoop.sh

# Démarrer Kafka et Zookeeper
./start-kafka-zookeeper.sh

# Vérifier que les services sont démarrés
jps
```

Vous devriez voir :
- NameNode
- ResourceManager
- QuorumPeerMain (Zookeeper)
- Kafka (Kafka broker)

## Étape 3 : Copier les JARs dans le conteneur

**Depuis votre machine Windows** (dans un nouveau terminal PowerShell) :

```powershell
# Créer le répertoire kafka dans le volume partagé (si nécessaire)
docker exec hadoop-master mkdir -p /shared_volume/kafka

# Copier les JARs
docker cp target/kafka-producer-app-jar-with-dependencies.jar hadoop-master:/shared_volume/kafka/
docker cp target/kafka-consumer-app-jar-with-dependencies.jar hadoop-master:/shared_volume/kafka/
docker cp target/kafka-wordcount-app-jar-with-dependencies.jar hadoop-master:/shared_volume/kafka/
docker cp target/kafka-wordproducer-app-jar-with-dependencies.jar hadoop-master:/shared_volume/kafka/
docker cp target/kafka-wordcount-consumer-app-jar-with-dependencies.jar hadoop-master:/shared_volume/kafka/
```

## Étape 4 : Exécuter les applications

### 4.1 Test basique : Producer et Consumer

**Terminal 1 - Dans le conteneur hadoop-master :**

```bash
# Créer un topic
kafka-topics.sh --create --bootstrap-server localhost:9092 \
  --replication-factor 1 --partitions 1 \
  --topic Hello-Kafka

# Vérifier que le topic est créé
kafka-topics.sh --list --bootstrap-server localhost:9092

# Lancer le producer
java -jar /shared_volume/kafka/kafka-producer-app-jar-with-dependencies.jar Hello-Kafka
```

**Terminal 2 - Dans le conteneur hadoop-master :**

```bash
# Lancer le consumer
java -jar /shared_volume/kafka/kafka-consumer-app-jar-with-dependencies.jar Hello-Kafka
```

Vous devriez voir les messages s'afficher dans le terminal du consumer.

### 4.2 Application WordCount avec Kafka Streams

**Terminal 1 - Créer les topics :**

```bash
kafka-topics.sh --create --bootstrap-server localhost:9092 \
  --replication-factor 1 --partitions 1 \
  --topic input-topic

kafka-topics.sh --create --bootstrap-server localhost:9092 \
  --replication-factor 1 --partitions 1 \
  --topic output-topic
```

**Terminal 2 - Lancer l'application WordCount :**

```bash
java -jar /shared_volume/kafka/kafka-wordcount-app-jar-with-dependencies.jar input-topic output-topic
```

**Terminal 3 - Envoyer des messages :**

```bash
kafka-console-producer.sh --bootstrap-server localhost:9092 --topic input-topic
```

Tapez quelques phrases, puis appuyez sur Entrée après chaque phrase.

**Terminal 4 - Lire les résultats :**

```bash
kafka-console-consumer.sh --bootstrap-server localhost:9092 \
  --topic output-topic --from-beginning \
  --property print.key=true
```

Vous verrez le comptage des mots s'afficher.

### 4.3 Application WordCount interactive (Partie 6)

**Terminal 1 - Créer le topic avec réplication :**

```bash
kafka-topics.sh --create --bootstrap-server localhost:9092 \
  --replication-factor 2 --partitions 1 \
  --topic WordCount-Topic
```

**Terminal 2 - Lancer le consumer :**

```bash
java -jar /shared_volume/kafka/kafka-wordcount-consumer-app-jar-with-dependencies.jar WordCount-Topic
```

**Terminal 3 - Lancer le producer interactif :**

```bash
java -jar /shared_volume/kafka/kafka-wordproducer-app-jar-with-dependencies.jar WordCount-Topic
```

Tapez du texte et appuyez sur Entrée. Le consumer affichera le comptage en temps réel.

Pour quitter le producer, tapez `exit`.

## Commandes utiles

### Lister les topics
```bash
kafka-topics.sh --list --bootstrap-server localhost:9092
```

### Décrire un topic
```bash
kafka-topics.sh --describe --topic Hello-Kafka --bootstrap-server localhost:9092
```

### Supprimer un topic
```bash
kafka-topics.sh --delete --topic Hello-Kafka --bootstrap-server localhost:9092
```

### Consulter les messages d'un topic (console)
```bash
kafka-console-consumer.sh --bootstrap-server localhost:9092 \
  --topic Hello-Kafka --from-beginning
```

## Dépannage

### Erreur : "Connection refused"
- Vérifiez que Kafka est démarré : `jps` doit afficher Kafka
- Vérifiez le port : `netstat -tuln | grep 9092`

### Erreur : "Topic does not exist"
- Créez le topic avant d'exécuter l'application
- Vérifiez le nom du topic (sensible à la casse)

### Erreur : "ClassNotFoundException"
- Vérifiez que le JAR contient toutes les dépendances (jar-with-dependencies)
- Régénérez le JAR avec `mvn clean package`

### Erreur : "No space left on device"
- Nettoyez les logs Kafka : `rm -rf /tmp/kafka-logs*`
- Redémarrez Kafka

## Notes importantes

- Les JARs doivent être dans `/shared_volume/kafka/` pour être accessibles
- Utilisez `Ctrl+C` pour arrêter les applications
- Le consumer lit les messages en continu, il ne s'arrête pas automatiquement
- Pour le WordProducer, tapez `exit` pour quitter proprement


