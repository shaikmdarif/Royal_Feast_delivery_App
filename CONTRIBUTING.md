# Contributing to Royal Feast

Start with the [local setup](README.md#local-setup). Use fictional accounts and a disposable database. Licensing is pending. Please discuss substantial contributions with the maintainer before submitting code.

## Propose a change

1. Search existing issues and describe the user problem. For security concerns follow [SECURITY.md](SECURITY.md).
2. Create a branch from main. Keep the change focused on one issue.
3. Run `mvn -B -ntp clean verify` with JDK 21. The workflow checks packaging. It does not exercise a live database or browser.
4. Test the affected journey below and record the result. Include screenshots for visible changes, with personal details removed.
5. Open a pull request against main. Explain how you checked the change and call out any schema changes.

## Manual checks

| Journey | Expected result |
| --- | --- |
| Open /home and browse a restaurant | The menu shows items from the local seed data. |
| Add an item and change its quantity | The cart total reflects the quantity. |
| Check out using simulated payment | A single order appears in order history. |
| Sign out and revisit the profile page | Private account details are inaccessible. |

Keep passwords, database exports, IDE files and build output out of commits.
