\# 👑 Royal Feast — Food Delivery Application



Royal Feast is a Java Full Stack food delivery web application featuring a premium royal-themed user interface, secure customer authentication, restaurant browsing, food ordering and simulated online payments.



\## Features



\- Customer registration and authentication

\- PBKDF2-SHA256 password hashing

\- Restaurant and food menu browsing

\- Food search and category filtering

\- Vegetarian and non-vegetarian filtering

\- Shopping cart management

\- Checkout and delivery address management

\- Cash on Delivery

\- Simulated UPI, Card and Net Banking payments

\- Royal offers and discount coupons

\- Order history and order tracking

\- Order cancellation and reorder

\- Favourite restaurants and food items

\- Customer profile management

\- Ratings and reviews

\- Responsive UI with interactive mouse-follow animations



\## Technology Stack



| Layer | Technology |

|---|---|

| Frontend | HTML, CSS, JavaScript, JSP |

| Backend | Java, Jakarta Servlets |

| Architecture | MVC, DAO Design Pattern |

| Database | MySQL |

| Connectivity | JDBC |

| Application Server | Apache Tomcat 10.1 |

| Build Tool | Apache Maven |

| Containerization | Docker |

| Version Control | Git and GitHub |



\## Project Structure



\- `src/main/java` — Java backend source code

\- `src/main/webapp` — JSP pages and frontend assets

\- `database/schema.sql` — Database structure

\- `database/seed.sql` — Sample restaurant and food data

\- `pom.xml` — Maven build configuration

\- `Dockerfile` — Container deployment configuration



\## Database Configuration



Create a new MySQL database named `onlinefooddelivery`.



Import `database/schema.sql` followed by `database/seed.sql` into the new database.



Configure the following environment variables:



\- DB\_URL

\- DB\_USERNAME

\- DB\_PASSWORD



Never commit actual database credentials.



\## Build Application



&#x20;   mvn clean package



The generated WAR file is available at:



&#x20;   target/foodDeliveryApplication.war



\## Docker Deployment



&#x20;   docker build -t royal-feast .



Configure the database environment variables when starting the container.



\## Payment Disclaimer



All online payments are simulated for educational and demonstration purposes. No real money is transferred and no banking credentials are collected.



\## Project Roadmap



\- Version 1.0 — Customer-side application

\- Version 2.0 — Admin Dashboard and management modules

\- Version 3.0 — Restaurant owner dashboard

\- Version 4.0 — Delivery partner module



\## Developer



\*\*Shaik Mahammad Arif\*\*



Java Full Stack Developer



GitHub: https://github.com/shaikmdarif



\---



\*Exceptional Taste. Extraordinary Experience.\*

