# Release notes

## 1.0.0 — Customer application

This describes the version in pom.xml. It does not indicate a published GitHub release.

- Register, sign in and manage a customer profile.
- Find restaurants, filter menus and save favourites.
- Apply coupons, manage a cart and choose cash on delivery or a simulated payment.
- Track orders, cancel eligible orders, reorder and leave reviews.

### Known limits

Online payments are demonstrations. Admin, restaurant owner and delivery partner dashboards are planned.

## Preparing a release

Verify the Maven version, run the checks in [CONTRIBUTING.md](CONTRIBUTING.md), build the Docker image and test it against an isolated database. Record any schema changes before tagging the tested commit.
