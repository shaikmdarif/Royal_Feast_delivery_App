# Royal Feast

![Java 21](https://img.shields.io/badge/Java-21-92351b) ![Tomcat 10.1](https://img.shields.io/badge/Tomcat-10.1-174761) ![MySQL](https://img.shields.io/badge/Database-MySQL-00695c)

Royal Feast is a Java food ordering app. Browse restaurants, filter menus by diet, apply a coupon and follow an order from checkout to delivery status.

**[Try the live demo](https://royalfeastdeliveryapp-production.up.railway.app/home)** · [Local setup](#local-setup) · [Contributing](CONTRIBUTING.md) · [Release notes](CHANGELOG.md)

Use fictional details. UPI, card and net banking payments are simulated. No money moves.

![Royal Feast home page](docs/home.jpg)

## Customer features

- Register, sign in and manage a profile. Passwords use PBKDF2-SHA256.
- Search dishes, filter vegetarian and non-vegetarian choices, and save favourites.
- Edit a cart, choose a delivery address and select cash on delivery or a simulated payment.
- View order history, track or cancel eligible orders, reorder, and review restaurants.

## How the app works

Jakarta Servlets handle requests and select JSP views. Data access objects use JDBC to read and write MySQL records.

| Path | Purpose |
| --- | --- |
| [Java](src/main/java/com/food) | Controllers, models, data access and connection utilities |
| [Web application](src/main/webapp) | JSP views, styles, JavaScript and images |
| [Database](database) | Schema and sample records |
| [Maven](pom.xml) and [Docker](Dockerfile) | Package the WAR and run it in Tomcat 10.1 |

## Local setup

Install Git, MySQL with its command-line client, JDK 21 and Maven 3.9. Use Tomcat 10.1 or the Docker option below.

```sh
git clone https://github.com/shaikmdarif/Royal_Feast_delivery_App.git
cd Royal_Feast_delivery_App
```

**Use a fresh local database.** The schema drops existing tables. Run each command separately and stop if database creation fails. Replace `local_user` with your local MySQL account.

```sh
mysql -u local_user -p -e 'CREATE DATABASE onlinefooddelivery'
mysql -u local_user -p onlinefooddelivery < database/schema.sql
mysql -u local_user -p onlinefooddelivery < database/seed.sql
```

In Bash, set the variables in the same terminal that starts Tomcat. Keep credentials out of Git.

```bash
export DB_URL='jdbc:mysql://localhost:3306/onlinefooddelivery'
export DB_USERNAME='local_user'
read -rsp 'Local database password: ' DB_PASSWORD
export DB_PASSWORD
mvn -B -ntp clean verify
```

Set `CATALINA_HOME` to your local Tomcat installation. On a fresh instance, deploy the WAR and start the server.

```sh
cp target/foodDeliveryApplication.war "$CATALINA_HOME/webapps/"
"$CATALINA_HOME/bin/catalina.sh" run
```

Open [the local home page](http://localhost:8080/foodDeliveryApplication/home).

### Docker option

With Docker Desktop and MySQL accessible from the container, reuse the credentials above. The image builds the WAR and deploys it at the root context.

```sh
docker build -t royal-feast .
docker run --rm -p 127.0.0.1:8080:8080 \
  -e DB_URL=jdbc:mysql://host.docker.internal:3306/onlinefooddelivery \
  -e DB_USERNAME -e DB_PASSWORD royal-feast
```

Open [the container home page](http://localhost:8080/home). If menus are empty, check the seed import and database connectivity.

## Roadmap and support

Planned dashboards cover administration, restaurant owners and delivery partners. See [contribution guidelines](CONTRIBUTING.md) for manual checks and [security reporting](SECURITY.md) for sensitive issues.

Maintained by [Shaik Mahammad Arif](https://github.com/shaikmdarif). A licence for the original code has not yet been selected. Third-party materials retain their own terms.
