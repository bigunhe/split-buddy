# Split Buddy (last updated: Dec 31 2026)
 
An expense splitter for friends who travel together. It tracks who paid, who used what, and who owes whom.
 
**Status: in progress.** The database layer is done. The API is being built now, and there is no frontend yet.
 
## Why
 
On group trips, some payments always get missed, and the budget doesn't add up at the end. Notes and spreadsheets get harder to follow when people share different things.
 
Split Buddy is planned to work without accounts. You open a group with a secret link, and it should still be usable on a weak connection.
 
## What works today
 
- A PostgreSQL schema for groups, members, expenses, item shares, settle-ups and an activity feed
- Every expense must balance: the database rejects a transaction whose entries don't add up to zero
- Past records can't be edited or deleted: a mistake is corrected by adding a reversal
- The same transaction ID can't be saved twice, which will make retries safe
- Money is stored as whole cents, never as decimals
 
## In progress
 
- Creating a group, with invite and view-only links stored only as hashes (`feat/groups-api` branch)
 
## Planned
 
- [ ] REST API for groups, members and expenses
- [ ] Joining by link, with approval from a member
- [ ] Splitting equally, by shares or item by item
- [ ] Settle-ups confirmed by the person who was paid
- [ ] Frontend
- [ ] Support for weak connections
- [ ] CI and deployment
 
## Tech
 
Java 21, Spring Boot 4, PostgreSQL 17, Flyway, Docker Compose, Testcontainers
 
## Run it locally
 
You need Java 21 and Docker.
 
```bash
git clone https://github.com/bigunhe/split-buddy.git
cd split-buddy
cp .env.example .env        # then set your own password
docker compose up -d        # starts PostgreSQL
./mvnw spring-boot:run      # applies the migrations and starts the app
```
 
Check that it's running at `http://localhost:8080/actuator/health`. There are no other endpoints yet.
 
Run the test, which starts its own PostgreSQL container:
 
```bash
./mvnw test
```
 
## Project layout
 
| Path | What's there |
|---|---|
| `src/main/resources/db/migration` | Database schema and rules, as versioned SQL files |
| `src/main/java` | Spring Boot application |
| `DECISIONS.md` | Each design choice, with the reason and the trade-off |
 
