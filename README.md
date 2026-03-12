# CDC Kafka Sink to S3

> **Note:** This repository serves as personal documentation for my CDC Kafka Sink to S3 deployment setup.

This repository provides a complete CDC (Change Data Capture) pipeline that streams PostgreSQL changes to S3 via Kafka and Kafka Connect with Iceberg integration.

## Architecture

```
PostgreSQL → Kafka → Kafka Connect (Iceberg Sink) → S3
```

## Deployment Order

For CDC deployment, components must be deployed in the following order:

1. **PostgreSQL**
2. **Kafka**
3. **Kafka Connect**
4. **Connector Configs**

---

## Step 1: Deploy PostgreSQL

```bash
cd postgre
docker-compose up -d
```

This starts PostgreSQL with CDC enabled and initializes the database schema from `init.sql`.

---

## Step 2: Deploy Kafka

```bash
cd kafka
docker-compose up -d
```

This starts Kafka with KRaft.

---

## Step 3: Deploy Kafka Connect with Iceberg Plugins

### Configure AWS Credentials

Before deploying Kafka Connect, configure your AWS credentials for S3 authentication:

```bash
# Edit kafka_connect/.aws/config with your AWS credentials
vim kafka_connect/.aws/config
```

The config file format:

```ini
[default]
region = <region>
aws_access_key_id = <aws_access_key_id>
aws_secret_access_key = <aws_secret_access_key>
```

This file is mounted into the Kafka Connect container for Iceberg S3 integration.

### Build Iceberg Plugins

Before starting Kafka Connect, you need to build the Iceberg plugins:

> Source: [Stream Real-Time Data to AWS S3 Tables using Kafka Iceberg Sink Connector | Hands on Labs](https://medium.com/@shahsoumil519/stream-real-time-data-to-aws-s3-tables-using-kafka-iceberg-sink-connector-hands-on-labs-fe43f6869ba7)
```bash
docker run -it --name iceberg-build -v "$PWD":/workspace eclipse-temurin:17-jdk bash
apt-get update && apt-get install -y git unzip wget

wget https://services.gradle.org/distributions/gradle-8.5-bin.zip
unzip gradle-8.5-bin.zip -d /opt && export PATH=/opt/gradle-8.5/bin:$PATH

# Clone and build iceberg
cd /workspace && git clone https://github.com/apache/iceberg.git && cd iceberg
./gradlew -x test -x integrationTest clean build
```

After the build completes, extract `build.zip` file and copy all JARs in `lib` directory to `kafka_connect/plugins`:

```bash
unzip iceberg/kafka-connect/kafka-connect-runtime/build/distributions/iceberg-kafka-connect-runtime-SNAPSHOT.zip
cp -v iceberg-kafka-connect-runtime-SNAPSHOT/lib/*.jar kafka_connect/plugins/
```

### Start Kafka Connect

```bash
cd kafka_connect
docker-compose up -d
```

---

## Step 4: Deploy Connectors

Use the provided CLI tool `connect_cli.sh` to manage connectors.

### Deploy PostgreSQL CDC Source Connector

```bash
./kafka_connect/connect_cli.sh deploy kafka_connect/configs/postgre_connector.json
```

### Deploy Iceberg Sink Connector (S3)

```bash
./kafka_connect/connect_cli.sh deploy kafka_connect/configs/iceberg_sink_s3_table.json
```

---

## Connector CLI

The `connect_cli.sh` script provides the following commands:

| Command | Description |
|---------|-------------|
| `deploy <connector.json>` | Deploy or update a connector |
| `status <connector.json \| name>` | Show connector status |
| `delete <connector.json \| name>` | Delete a connector |
| `config <connector.json \| name>` | Show connector configuration |
| `restart <connector.json \| name>` | Restart connector and tasks |
| `pause <connector.json \| name>` | Pause connector |
| `resume <connector.json \| name>` | Resume connector |
| `list` | List all connectors |

### Environment Variables

- `CONNECT_URL` - Kafka Connect API URL (default: `http://localhost:8083`)

### Prerequisites

- `jq` must be installed:
  - Ubuntu: `sudo apt install jq`
  - MacOS: `brew install jq`

---

## Teardown

To stop all services:

```bash
cd kafka_connect && docker-compose down
cd ../kafka && docker-compose down
cd ../postgre && docker-compose down
```
